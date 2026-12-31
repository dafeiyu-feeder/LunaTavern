import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/data/seed_characters.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/plugins/plugins.dart';
import 'package:luna_tavern/state/app_state.dart';

class _MockGenerationProvider implements GenerationProvider {
  String nextReply = '「月色甚好，{{user}} 可愿共饮一杯？」';
  String nextReasoning = '角色此刻内心微澜，保持克制。';

  _MockGenerationProvider();

  @override
  Stream<StreamChunk> streamChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    if (nextReasoning.isNotEmpty) {
      yield StreamChunk(reasoningDelta: nextReasoning);
    }
    yield StreamChunk(contentDelta: nextReply);
    yield const StreamChunk(done: true);
  }

  @override
  Future<String> completeChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async {
    return '第一条建议\n第二条建议\n第三条建议';
  }

  @override
  Future<List<String>> listModels(ConnectionProfile profile) async => ['mock-model-v1'];

  @override
  Future<ConnectionTestResult> testConnection(ConnectionProfile profile) async =>
      const ConnectionTestResult(ok: true, message: 'OK', latencyMs: 12, models: ['mock-model-v1']);

  @override
  Future<ImageGenResult> generateImage(
    ConnectionProfile profile, {
    required String prompt,
    String aspectRatio = '3:4',
    String? saveDirectory,
  }) async {
    return const ImageGenResult(remoteUrl: 'https://example.com/mock.png');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  group('Models & Seed Data', () {
    test('3 curated Chinese seed characters and 3 matching World Info books are intact', () {
      expect(kSeedCharacters.length, 3);
      expect(kSeedWorldBooks.length, 3);

      final names = kSeedCharacters.map((c) => c.name).toList();
      expect(names, containsAll(['林汐 (Zero-7)', '塞拉菲娜', '苏小暖']));

      final bookIds = kSeedWorldBooks.map((b) => b.id).toSet();
      for (final char in kSeedCharacters) {
        expect(char.avatar, startsWith('assets/characters/char_'));
        expect(char.avatar, endsWith('.jpg'));
        expect(char.worldBookIds, isNotEmpty);
        for (final wbId in char.worldBookIds) {
          expect(bookIds.contains(wbId), isTrue);
        }
        expect(File(char.avatar).existsSync(), isTrue, reason: 'Asset ${char.avatar} should exist');
      }
    });

    test('LunaCharacter V2 JSON roundtrip preserves fields and characterBook', () {
      final original = kSeedCharacters.first;
      final v2Json = original.toCardV2Json();
      expect(v2Json['spec'], 'chara_card_v2');
      final parsed = LunaCharacter.fromJson(v2Json);
      expect(parsed.name, original.name);
      expect(parsed.firstMes, original.firstMes);
      expect(parsed.alternateGreetings.length, original.alternateGreetings.length);
      expect(parsed.characterBook?.entries.length, original.characterBook?.entries.length);
    });

    test('ChatCompletionPreset imports SillyTavern prompt_order structure', () {
      final stJson = defaultChatPreset.toSTJson();
      final imported = ChatCompletionPreset.fromJson(stJson);
      expect(imported.name, defaultChatPreset.name);
      expect(imported.prompts.length, defaultChatPreset.prompts.length);
      expect(imported.promptOrder.length, defaultChatPreset.promptOrder.length);
      expect(imported.temperature, closeTo(0.85, 0.001));
    });
  });

  group('RustBridge (Pure-Dart Fallback)', () {
    final bridge = RustBridge(forceFallback: true);

    test('V2 PNG chara chunk export and parse roundtrip', () {
      final char = kSeedCharacters.first;
      final pngBytes = bridge.exportCharacterPngBytes(char);
      expect(pngBytes.length, greaterThan(64));

      final reparsed = bridge.parseCharacterPngBytes(pngBytes);
      expect(reparsed.name, char.name);
      expect(reparsed.personality, char.personality);
      expect(reparsed.alternateGreetings.length, char.alternateGreetings.length);
    });

    test('World Info activation supports constant, keyword, selectiveLogic, and recursion', () {
      final book = WorldInfoBook(
        id: 'wb_test',
        name: 'Test Lore',
        recursiveScanning: true,
        entries: const [
          WorldInfoEntry(
            id: 'e_const',
            keys: [],
            content: '常驻世界设定',
            constant: true,
            order: 100,
            position: WorldInfoPosition.beforeChar,
          ),
          WorldInfoEntry(
            id: 'e_trigger',
            keys: ['霜华'],
            content: '霜华剑会引动太微秘术。',
            order: 90,
            position: WorldInfoPosition.afterChar,
          ),
          WorldInfoEntry(
            id: 'e_recursive',
            keys: ['太微秘术'],
            content: '太微秘术乃上古传承。',
            order: 80,
            position: WorldInfoPosition.afterChar,
          ),
          WorldInfoEntry(
            id: 'e_selective',
            keys: ['血月'],
            secondaryKeys: ['契约'],
            selective: true,
            selectiveLogic: 0, // AND_ANY
            content: '血月与契约同时触发。',
            order: 70,
            position: WorldInfoPosition.afterChar,
          ),
        ],
        createdAt: 1,
        updatedAt: 1,
      );

      final result = bridge.activateWorldInfo(
        books: [book],
        messages: const [
          ChatMessageInput(role: 'user', content: '他拔出了霜华剑，望向血月。'),
        ],
      );

      final ids = result.activated.map((e) => e.id).toSet();
      expect(ids, contains('e_const'));
      expect(ids, contains('e_trigger'));
      expect(ids, contains('e_recursive'));
      expect(ids, isNot(contains('e_selective'))); // secondary key '契约' absent
    });

    test('Macros substitute standard tags, comments, random, roll, and custom keys', () {
      final out = bridge.applyMacros(
        '你好 {{user}}，我是 {{char}}。{{// hidden}}{{custom_tag}} {{random:甲,乙}} {{roll:1d6}}',
        {
          'user': '阿明',
          'char': '沈清河',
          'custom': {'custom_tag': '[星辉]'},
        },
      );
      expect(out, contains('你好 阿明，我是 沈清河。'));
      expect(out, isNot(contains('hidden')));
      expect(out, contains('[星辉]'));
    });

    test('Regex engine applies capture groups and trimStrings', () {
      final out = bridge.applyRegex(
        text: '[OOC: remove me] Hello *world*!',
        scripts: const [
          RegexScript(
            id: 'r1',
            scriptName: 'Strip OOC',
            findRegex: r'/\[OOC:[^\]]*\]\s*/g',
            replaceString: '',
            placement: [2],
          ),
        ],
        placement: 2,
        isDisplay: true,
      );
      expect(out, 'Hello *world*!');
    });

    test('Reasoning and HTML status extraction work cleanly', () {
      final r = bridge.extractReasoning('<think>深度分析剧情</think>\n正文回复内容');
      expect(r.reasoning, '深度分析剧情');
      expect(r.content, '正文回复内容');
      expect(r.closed, isTrue);

      final unclosed = bridge.extractReasoning('<think>正在思考中...');
      expect(unclosed.reasoning, '正在思考中...');
      expect(unclosed.closed, isFalse);

      final htmlRes = bridge.extractHtmlStatus(
        '```html\n<div class="status-card">测试</div>\n```',
      );
      expect(htmlRes.htmlBlocks.length, 1);
      expect(htmlRes.htmlBlocks.first, contains('status-card'));
      expect(htmlRes.cleanContent, isNot(contains('```html')));
    });
  });

  group('PluginManager & Built-in Plugins', () {
    test('registers 5 built-in plugins, UI slots, and declarative external JSON plugin', () async {
      final bridge = RustBridge(forceFallback: true);
      final pm = PluginManager();
      for (final p in createBuiltinPlugins(rustBridge: bridge)) {
        await pm.register(p);
      }

      expect(pm.listPlugins().length, 5);
      expect(pm.getSlots(PluginSlotName.chatDrawer).any((s) => s.actionId == 'open_story_memory'), isTrue);
      expect(pm.getSlots(PluginSlotName.chatToolbar).any((s) => s.actionId == 'generate_reply_inspiration'), isTrue);

      final extPkg = ExternalPluginPackage.fromJson({
        'id': 'ext.demo.pack',
        'name': 'Demo Community Pack',
        'macros': {'luna_motto': '明月照酒馆'},
        'quickPrompts': [
          {'title': '推进剧情', 'prompt': '请自然推进下一幕剧情。'},
        ],
        'themes': [
          {
            'id': 'theme_demo_neon',
            'name': '赛博青蓝',
            'base': 'dark',
            'tokens': {'accent': '#22D3EE'},
          }
        ],
      });
      await pm.registerExternalPackage(extPkg);
      expect(pm.resolveCustomMacros({})['luna_motto'], '明月照酒馆');
      expect(pm.pluginThemes.any((t) => t.id == 'theme_demo_neon'), isTrue);
      expect(pm.getSlots(PluginSlotName.chatToolbar).any((s) => s.title == '推进剧情'), isTrue);
    });
  });

  group('LocalDataRepository & AppState End-to-End', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('luna_tavern_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('auto-seeds, creates chat, streams message, swipes, branches, and backs up', () async {
      final bridge = RustBridge(forceFallback: true);
      final repo = LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge);
      final mockLlm = _MockGenerationProvider();
      final state = AppState(repository: repo, rustBridge: bridge, llmProvider: mockLlm);

      await state.initialize();
      expect(state.initialized, isTrue, reason: state.lastError);
      expect(state.characters.length, 3);
      expect(state.worldBooks.length, 3);
      expect(state.presets.length, 2);
      expect(state.personas.length, 1);
      expect(state.profiles.length, 2);
      expect(state.plugins.length, 5);

      // Open character chat & verify a plain-text greeting
      final session = await state.openCharacterChat('char_linxi');
      expect(state.activeMessages.length, 1);
      final processedGreeting = state.processMessageForDisplay(state.activeMessages.first);
      expect(processedGreeting.htmlBlocks, isEmpty);

      // Send a user message -> streams mock response with reasoning
      await state.sendMessage('师尊，寒竹峰今晚风雪好大。');
      expect(state.activeMessages.length, 3);
      final aiMsg = state.activeMessages.last;
      expect(aiMsg.role, 'assistant');
      expect(aiMsg.activeReasoning, contains('内心微澜'));

      // Regenerate creates swipe #2
      mockLlm.nextReply = '「既怕冷，便离火炉近些。」';
      await state.regenerateLastResponse();
      expect(state.activeMessages.last.swipes.length, 2);
      expect(state.activeMessages.last.swipeId, 1);

      // Swipe back to #1
      await state.swipeMessage(state.activeMessages.last.id, -1);
      expect(state.activeMessages.last.swipeId, 0);

      // Branch from message #2
      final branched = await state.branchFromMessage(state.activeMessages[1].id, title: '雪夜支线');
      expect(branched, isNotNull);
      expect(state.activeMessages.length, 2);
      expect(state.sessionsForCharacter('char_linxi').length, 2);

      // Export chat JSONL & TXT
      final jsonl = await state.exportActiveChatJsonl();
      expect(jsonl, contains('林汐'));
      final txt = await state.exportActiveChatTxt();
      expect(txt, contains('雪夜支线'));

      // Export & re-import full backup into a fresh temp directory
      final backupJson = await state.exportBackupJson();
      final decodedBackup = jsonDecode(backupJson) as Map<String, dynamic>;
      expect(decodedBackup['schemaVersion'], 1);

      final restoreDir = await Directory.systemTemp.createTemp('luna_tavern_restore_');
      try {
        final repo2 = LocalDataRepository(baseDirectory: restoreDir, rustBridge: bridge);
        final state2 = AppState(repository: repo2, rustBridge: bridge, llmProvider: mockLlm);
        await state2.initialize();
        await state2.importBackupJson(backupJson);
        expect(state2.sessions.any((s) => s.id == session.id), isTrue);
        expect(state2.sessions.any((s) => s.title == '雪夜支线'), isTrue);
      } finally {
        await restoreDir.delete(recursive: true);
      }
    });
  });

  group('RustBridge Live Native FFI (libluna_core.so)', () {
    test('loads real libluna_core.so and executes all FFI pipelines end-to-end', () {
      final hostSoPath = '../../crates/target/release/libluna_core.${Platform.isMacOS ? 'dylib' : 'so'}';
      if (!File(hostSoPath).existsSync()) {
        return; // Skip gracefully if host .so is absent
      }
      final nativeBridge = RustBridge(explicitLibraryPath: File(hostSoPath).absolute.path);
      expect(nativeBridge.isRustLoaded, isTrue);
      expect(nativeBridge.engineVersion, contains('Rust Core'));

      // 1. V2 PNG roundtrip via Rust FFI
      final char = kSeedCharacters.first;
      final png = nativeBridge.exportCharacterPngBytes(char);
      final parsed = nativeBridge.parseCharacterPngBytes(png);
      expect(parsed.name, char.name);

      // 2. Macros via Rust FFI
      final mac = nativeBridge.applyMacros('{{char}} 与 {{user}}', {'char': '沈清河', 'user': '旅人'});
      expect(mac, '沈清河 与 旅人');

      // 3. World Info activation via Rust FFI
      final wi = nativeBridge.activateWorldInfo(
        books: [kSeedWorldBooks.first],
        messages: const [ChatMessageInput(role: 'user', content: '义体过载')],
      );
      expect(wi.activated.length, greaterThanOrEqualTo(2));

      // 4. Reasoning & HTML status extraction via Rust FFI
      final reasoning = nativeBridge.extractReasoning('<think>推演剑意</think>出剑。');
      expect(reasoning.reasoning, '推演剑意');
      expect(reasoning.content, '出剑。');

      final html = nativeBridge.extractHtmlStatus(
        '```html\n<div class="status-card">测试</div>\n```',
      );
      expect(html.htmlBlocks.length, 1);

      // 5. Full prompt build via Rust FFI
      final built = nativeBridge.buildPrompt(
        character: char,
        persona: kDefaultPersona,
        preset: defaultChatPreset,
        messages: [
          ChatMessage(
            id: 'm1',
            sessionId: 's1',
            role: 'user',
            content: '请问霜华剑在哪里？',
            timestamp: 1,
          ),
        ],
        worldBooks: [kSeedWorldBooks.first],
      );
      expect(built.messages.first.identifier, 'main');
      expect(built.messages.where((m) => m.identifier == 'chatHistory').single.content, '请问霜华剑在哪里？');
      expect(built.estimatedTokens, greaterThan(0));
    });
  });
}

