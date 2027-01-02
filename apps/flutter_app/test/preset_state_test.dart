import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/providers/llm_provider.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/models/story_text.dart';
import 'package:luna_tavern/state/app_state.dart';

class _Capture extends LlmProvider {
  final requests = <List<ChatMessageInput>>[];
  String? selected;
  final waiting = <Completer<String>>[];

  @override
  Stream<StreamChunk> streamChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    selected = preset?.id;
    requests.add(messages);
    final answer = waiting.isEmpty
        ? 'response'
        : await waiting.removeAt(0).future;
    yield StreamChunk(contentDelta: answer, done: true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  late Directory root;
  late AppState state;
  late _Capture capture;
  final bridge = RustBridge(forceFallback: true);
  Future<AppState> open() async {
    final result = AppState(
      repository: LocalDataRepository(baseDirectory: root, rustBridge: bridge),
      rustBridge: bridge,
      llmProvider: capture,
    );
    await result.initialize();
    expect(result.initialized, isTrue, reason: result.lastError);
    addTearDown(result.dispose);
    return result;
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luna_preset_');
    capture = _Capture();
    state = await open();
  });
  tearDown(() => root.delete(recursive: true));

  test('schema 1 preserves custom names, themes and messages', () async {
    final session = await state.createNewSession(state.characters.first.id);
    await state.sendMessage('LunaTavern user text');
    final data = jsonDecode(await state.exportBackupJson()) as Map;
    data['schemaVersion'] = 1;
    data['characters'][0]['creator'] = 'LunaTavern 官方精选';
    data['characters'][0]['name'] = 'My custom character';
    data['characters'][1]['creator'] = 'LunaTavern 官方精选';
    data['presets'][0]['name'] = 'Luna 沉浸角色扮演 (默认)';
    data['customThemes'] = [
      {'id': 'legacy', 'name': 'LunaTavern custom theme', 'author': 'test'},
    ];
    data['appSettings']['activeThemeId'] = 'legacy';
    await state.importBackupJson(jsonEncode(data));
    final restored = jsonDecode(await (await open()).exportBackupJson()) as Map;
    expect(restored['characters'][0]['creator'], 'LunaTavern 官方精选');
    expect(restored['characters'][0]['name'], 'My custom character');
    expect(restored['characters'][1]['creator'], '门后街官方精选');
    expect(restored['characters'][1]['isBuiltin'], true);
    expect(restored['presets'][0]['name'], 'Luna 沉浸角色扮演 (默认)');
    expect(restored['customThemes'][0]['name'], 'LunaTavern custom theme');
    expect(restored['appSettings']['activeThemeId'], 'legacy');
    expect(restored['messagesBySession'][session.id],
        data['messagesBySession'][session.id]);
  });

  test('concurrent replies stay with the session that sent them', () async {
    final a = await state.createNewSession(state.characters.first.id);
    final first = Completer<String>();
    final second = Completer<String>();
    capture.waiting.addAll([first, second]);
    final pendingA = state.sendMessage('A');
    expect(state.isStreaming, isTrue);
    final b = await state.createNewSession(state.characters.last.id);
    expect(state.isStreaming, isFalse);
    expect(state.streamingContent, isEmpty);
    final pendingB = state.sendMessage('B');
    first.complete('reply A');
    await pendingA;
    expect(state.isStreaming, isTrue);
    expect(state.activeSession!.id, b.id);
    second.complete('reply B');
    await pendingB;
    for (final entry in {a.id: 'reply A', b.id: 'reply B'}.entries) {
      await state.selectSession(entry.key);
      expect(state.activeMessages.last.content, entry.value);
      expect(
        state.activeMessages.every((m) => m.sessionId == entry.key),
        isTrue,
      );
      expect(state.activeSession!.lastMessagePreview, entry.value);
    }
  });

  test(
    'regeneration hides the target immediately and restores it on cancel',
    () async {
      await state.createNewSession(state.characters.first.id);
      await state.sendMessage('test');
      final previous = state.activeMessages.last;
      final pending = state.regenerateLastResponse();
      expect(state.regeneratingMessageId, previous.id);
      state.cancelGeneration();
      await pending;
      expect(state.regeneratingMessageId, isNull);
      expect(state.activeMessages.last, previous);
      await state.regenerateLastResponse();
      expect(state.activeMessages.last.id, previous.id);
      expect(state.activeMessages.last.swipes, hasLength(2));
    },
  );

  test(
    'saving over a damaged library never replaces it with defaults',
    () async {
      final file = File('${root.path}/luna_tavern/presets.json');
      for (final raw in ['', '[', '[null]', '{}']) {
        await file.writeAsString(raw);
        await expectLater(
          state.savePreset(state.globalPreset),
          throwsFormatException,
        );
        expect(await file.readAsString(), raw);
      }
    },
  );

  test('legacy snapshots follow global, explicit pins survive restart, branch and backup', () async {
    final first = await state.createNewSession(state.characters.first.id);
    final initial = state.globalPreset;
    final connection = state.activeProfile;
    final imported = await state.importPresetJson(
      jsonEncode({
        ...initial.toJson(),
        'reverse_proxy': 'https://example.invalid',
        'proxy_password': 'discard',
      }),
    );
    expect(state.activeProfile, connection);
    expect(imported.toSTJson(), isNot(contains('reverse_proxy')));
    expect(imported.id, isNot(initial.id));
    expect(imported.name, isNot(initial.name));
    expect(state.globalPreset.id, initial.id);
    final legacy = {...first.toJson(), 'presetId': initial.id};
    await File('${root.path}/luna_tavern/sessions.json')
        .writeAsString(jsonEncode([legacy]));
    state = await open();
    await state.selectSession(first.id);
    await state.setActivePreset(imported.id);
    expect(state.activePreset.id, imported.id);
    await state.setSessionPreset(initial.id);
    state = await open();
    await state.selectSession(first.id);
    expect(state.activePreset.id, initial.id);
    final branch = await state.branchFromMessage(state.activeMessages.first.id);
    expect(branch!.presetId, initial.id);
    await state.createNewSession(first.characterId);
    expect(state.activeSession!.presetId, isNull);
    expect(state.activePreset.id, imported.id);
    expect(state.presetUsageCount(initial.id), 2);
    final backup = await state.exportBackupJson();
    await state.deletePreset(initial.id);
    expect(state.sessions.every((s) => s.presetId == null), isTrue);
    expect(state.presetUsageCount(imported.id), 3);
    await expectLater(state.deletePreset(imported.id), throwsStateError);
    await state.importBackupJson(backup);
    await state.selectSession(branch.id);
    expect(state.activePreset.id, initial.id);
    await state.setSessionPreset(null);
    expect(state.activePreset.id, imported.id);
    await expectLater(state.deletePreset(imported.id), throwsStateError);
    await state.deletePreset(imported.id, replacementId: initial.id);
    expect((await open()).globalPreset.id, initial.id);
  });

  test(
    'chat range persists separately and preview matches the request',
    () async {
      final first = await state.createNewSession(state.characters.first.id);
      final second = await state.createNewSession(state.characters.first.id);
      await state.setWordRange(second.id, WordRange.choices.last);
      final sessions = (await open()).sessions;
      expect(sessions.singleWhere((s) => s.id == first.id).wordRange, isNull);
      expect(
        sessions.singleWhere((s) => s.id == second.id).wordRange!.max,
        800,
      );
      final preview = await state.previewPreset(
        state.activePreset,
        state.activeSession!,
        draftText: 'test',
      );
      expect(preview.messages.last.content, WordRange.choices.last.instruction);
      await state.sendMessage('test');
      expect(
        capture.requests.single.map((m) => m.toJson()),
        preview.messages.map((m) => m.toJson()),
      );
      await state.setWordRange(second.id, null);
      expect(state.activeSession!.wordRange, isNull);
    },
  );

  test('preview uses unsaved text and blocks without persisting or requesting, then matches send', () async {
    final session = await state.createNewSession(state.characters.first.id);
    final initialCount = state.activeMessages.length;
    final draft = state.globalPreset.copyWith(
      id: 'draft',
      name: 'Draft',
      prompts: const [
        PromptItem(identifier: 'rule', name: 'Rule', content: 'Draft only'),
      ],
      promptOrder: const [
        PromptOrderEntry(identifier: 'rule'),
        PromptOrderEntry(identifier: 'chatHistory'),
      ],
    );
    final preview = await state.previewPreset(
      draft,
      session,
      draftText: '  new input  ',
    );
    expect(preview.messages.first.content, 'Draft only');
    expect(preview.messages.last.content, 'new input');
    expect(capture.requests, isEmpty);
    expect(state.activeMessages.length, initialCount);
    expect(
      (await state.repository.loadMessages(session.id)).length,
      initialCount,
    );
    expect(state.presets.any((p) => p.id == draft.id), isFalse);
    await state.savePreset(draft);
    await state.setSessionPreset(draft.id);
    await state.sendMessage('  new input  ');
    expect(capture.selected, draft.id);
    expect(
      capture.requests.single.map((m) => m.toJson()),
      preview.messages.map((m) => m.toJson()),
    );
    await state.regenerateLastResponse();
    expect(
      capture.requests.last.map((m) => m.toJson()),
      preview.messages.map((m) => m.toJson()),
    );
  });

  test(
    'ST default preset survives a local save with both order groups',
    () async {
      final raw = await File(
        '../../default/content/presets/openai/Default.json',
      ).readAsString();
      final preset = await state.importPresetJson(raw, name: 'ST');
      final restored = (await open()).presets.singleWhere(
        (p) => p.id == preset.id,
      );
      expect(
        restored.promptOrder.map((e) => e.identifier),
        contains('personaDescription'),
      );
      final exported = restored.toSTJson();
      expect(
        (exported['prompt_order'] as List).map((g) => g['character_id']),
        unorderedEquals([100000, 100001]),
      );
      expect(exported.keys, isNot(contains('proxy_password')));
    },
  );

  test(
    'only complete status panels are hidden, without changing raw history',
    () async {
      const panel =
          '```html\n<div class="status-card"><div>心情</div></div>\n```';
      expect(storyText('前$panel后'), '前后');
      expect(
        storyText('前<div class="status-card">未闭合'),
        '前<div class="status-card">未闭合',
      );
      expect(storyText('<code>普通示例</code>'), '<code>普通示例</code>');
      final chat = await state.createNewSession(state.characters.first.id);
      final id = state.activeMessages.first.id;
      await state.togglePlugin('luna.html-status-bar', true);
      await state.editMessage(id, '前$panel后');
      final shown = state.processMessageForDisplay(state.activeMessages.first);
      expect(shown.htmlBlocks, isEmpty);
      expect(shown.text, '前后');
      final preview = await state.previewPreset(state.activePreset, chat);
      expect(
        preview.messages.map((m) => m.content).join(),
        isNot(contains('status-card')),
      );
      expect(
        (await state.repository.loadMessages(chat.id)).first.activeContent,
        contains(panel),
      );
      await state.editMessage(id, panel);
      expect(storyHistory(state.activeMessages), isEmpty);
    },
  );

  test(
    'hfeilong resolves one range and one style in preview and send',
    () async {
      final preset = state.presets.singleWhere((p) => p.isHfeilong);
      expect(preset.defaultRange?.label, '中');
      expect(preset.enhancesReading, isTrue);
      final parent = await state.createNewSession(state.characters.first.id);
      await state.setSessionPreset(preset.id);
      for (final range in [
        null,
        ...WordRange.choices,
        const WordRange(350, 450),
        const WordRange(700, 1100),
      ]) {
        await state.setWordRange(parent.id, range);
        final preview = await state.previewPreset(
          preset,
          state.activeSession!,
          draftText: '出发？',
        );
        final expected = range ?? WordRange.choices[1];
        final text = preview.messages.map((m) => m.content).join('\n');
        expect('本次正文目标'.allMatches(text), hasLength(1));
        expect(text, contains(expected.instruction));
        expect(text, contains(expected.strategy));
        expect('本轮表达：'.allMatches(text), hasLength(1));
        expect(text, contains('在玩家需要作出决定的位置自然停笔'));
        await state.sendMessage('出发？');
        expect(capture.requests.last.map((m) => m.content).join('\n'), text);
      }
      final disabled = preset.copyWith(
        promptOrder: [
          for (final e in preset.promptOrder)
            e.identifier == ChatCompletionPreset.readingId
                ? e.copyWith(enabled: false)
                : e,
        ],
      );
      final result = await state.previewPreset(disabled, state.activeSession!);
      expect(
        result.messages.map((m) => m.content).join(),
        isNot(contains('本轮表达：')),
      );
    },
  );

  test(
    'branches inherit settings and reject late suggestions after edits',
    () async {
      final parent = await state.createNewSession(state.characters.first.id);
      await state.saveProfile(
        state.activeProfile!.copyWith(apiKey: 'test-only'),
      );
      await state.generateReplySuggestions();
      expect(capture.requests, isEmpty);
      await state.setWordRange(parent.id, WordRange.choices.first);
      await state.setActionOptions(parent.id, true);
      final a = Completer<String>(), b = Completer<String>();
      capture.waiting.addAll([a, b]);
      final old = state.generateReplySuggestions();
      await Future<void>.delayed(Duration.zero);
      final branch = (await state.branchFromMessage(
        state.activeMessages.first.id,
      ))!;
      expect(branch.wordRange!.min, 60);
      expect(branch.actionsEnabled, isTrue);
      await state.setWordRange(branch.id, WordRange.choices.last);
      final fresh = state.generateReplySuggestions();
      await state.generateReplySuggestions();
      await Future<void>.delayed(Duration.zero);
      expect(capture.requests, hasLength(2));
      a.complete('A\nB\nC');
      await old;
      expect(state.isGeneratingSuggestions, isTrue);
      expect(state.replySuggestions, isEmpty);
      b.complete('甲\n乙\n丙');
      await fresh;
      expect(state.replySuggestions, ['甲', '乙', '丙']);
      expect(state.activeMessages, hasLength(1));
      await state.editMessage(state.activeMessages.first.id, '新内容');
      expect(state.replySuggestions, isEmpty);
      final restored = await open();
      await restored.selectSession(parent.id);
      expect(restored.activeSession!.wordRange!.max, 120);
      await restored.selectSession(branch.id);
      expect(restored.activeSession!.wordRange!.max, 800);
    },
  );
}
