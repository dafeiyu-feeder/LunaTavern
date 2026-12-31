import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/models/models.dart';

/// Pure-Dart fallback preset orchestration tests: prompt_order enablement
/// and ordering, roles, forbidOverrides, in-chat depth injection,
/// chat-history gating, token trimming, and per-message source identifiers.

LunaCharacter _character() => LunaCharacter(
      id: 'char-test',
      name: '沈清河',
      description: '测试角色描述',
      personality: '温和沉稳',
      scenario: '测试场景',
      systemPrompt: '角色自带主提示词',
      postHistoryInstructions: '角色自带越狱提示词',
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
    );

List<ChatMessage> _history(int n) => List.generate(
      n,
      (i) => ChatMessage(
        id: 'm$i',
        sessionId: 's-test',
        role: i % 2 == 0 ? 'user' : 'assistant',
        content: '历史消息 $i 内容',
        timestamp: 1700000000000 + i,
      ),
    );

ChatCompletionPreset _presetWithHistoryDisabled() => defaultChatPreset.copyWith(
      promptOrder: defaultChatPreset.promptOrder
          .map((e) => e.identifier == 'chatHistory' ? e.copyWith(enabled: false) : e)
          .toList(),
    );

ChatCompletionPreset _presetWithoutHistory() => defaultChatPreset.copyWith(
      promptOrder:
          defaultChatPreset.promptOrder.where((e) => e.identifier != 'chatHistory').toList(),
    );

void main() {
  final bridge = RustBridge(forceFallback: true);

  test(
    'session range survives JSON, resets independently and adds fallback',
    () {
      final session = ChatSession.fromJson({
        'id': 'a',
        'extra': {'keep': true},
      });
      final restored = ChatSession.fromJson(
        session.withWordRange(const WordRange(123, 200)).toJson(),
      );
      expect(restored.wordRange!.target, 162);
      expect(session.wordRange, isNull);
      expect(restored.withWordRange(null).extra, {'keep': true});
      final result = bridge.buildPrompt(
        character: _character(),
        messages: _history(2),
        wordRange: restored.wordRange,
      );
      expect(result.messages.last.content, restored.wordRange!.instruction);
    },
  );

  test('embedded scope, order and unknown script fields survive a toggle', () {
    final preset = defaultChatPreset.copyWith(
      extraFields: {
        'extensions': {
          'regex_scripts': [
            {
              'findRegex': '(?<=a)b',
              'replaceString': '!',
              'markdownOnly': true,
              'promptOnly': true,
              'unknown': 12,
            },
            {
              'findRegex': '!',
              'replaceString': '<span>!</span>',
              'markdownOnly': true,
            },
          ],
        },
      },
    );
    expect(preset.regexScripts.last.unsupportedDisplay, isTrue);
    expect(
      preset
          .toggleScript(0, false)
          .toSTJson()['extensions']['regex_scripts'][0],
      containsPair('unknown', 12),
    );
    final output = bridge.buildPrompt(
      character: _character(),
      preset: preset,
      messages: _history(2),
      regexScripts: const [
        RegexScript(
          id: 'g',
          scriptName: 'global',
          findRegex: '历史消息 1 内容',
          replaceString: 'ab',
        ),
      ],
    );
    expect(output.messages.map((m) => m.content), contains('a!'));
    expect(
      bridge.applyRegex(
        text: 'ab',
        scripts: [preset.regexScripts.first],
        isDisplay: true,
      ),
      'a!',
    );
  });

  final path = Platform.environment['HEMINI_PRESET'];
  if (path != null) {
    test('local Hemini round trip and native vs fallback', () {
      final raw = jsonDecode(File(path).readAsStringSync());
      final preset = ChatCompletionPreset.fromJson(raw);
      expect(preset.regexScripts.length, 34);
      expect(preset.toSTJson()['extensions'], equals(raw['extensions']));
      final native = RustBridge(
        explicitLibraryPath: File(
          '../../crates/target/release/libluna_core.dylib',
        ).absolute.path,
      );
      expect(native.isRustLoaded, isTrue);
      const sample =
          '<think>隐藏</think>正文<mind>隐藏</mind><options><option>隐藏</option></options>';
      for (final s in preset.regexScripts) {
        final script = s.copyWith(disabled: false);
        String run(RustBridge b) => b.applyRegex(
          text: sample,
          scripts: [script],
          placement: script.placement.first,
          isDisplay: script.markdownOnly,
          isPrompt: script.promptOnly,
          depth: script.minDepth ?? 0,
        );
        expect(run(native), run(bridge), reason: s.scriptName);
      }
      for (final b in [bridge, native]) {
        final history = _history(3);
        history[1] = history[1].copyWith(content: sample);
        final output = b.buildPrompt(
          character: _character(),
          preset: preset,
          messages: history,
          wordRange: WordRange.choices.first,
        );
        expect(output.messages.any((m) => m.content.trim() == '正文'), isTrue);
        expect(
          output.messages.any(
            (m) =>
                m.content.startsWith('本次正文目标约 900 字') &&
                m.content.contains('<length_target>'),
          ),
          isTrue,
        );
      }
    });
  }

  test('buildPrompt records source identifiers and keeps history between main and jailbreak', () {
    final result = bridge.buildPrompt(character: _character(), messages: _history(4));

    final ids = result.messages.map((m) => m.identifier).toList();
    expect(ids.where((id) => id == 'chatHistory').length, 4);
    expect(ids, containsAll(['main', 'jailbreak', 'charDescription']));
    expect(ids.indexOf('main'), lessThan(ids.lastIndexOf('chatHistory')));
    expect(ids.lastIndexOf('chatHistory'), lessThan(ids.indexOf('jailbreak')));
    expect(result.trimmedHistoryCount, 0);
  });

  test('disabled chatHistory omits history entirely', () {
    final result = bridge.buildPrompt(
      character: _character(),
      messages: _history(4),
      preset: _presetWithHistoryDisabled(),
    );

    expect(result.messages.where((m) => m.identifier == 'chatHistory'), isEmpty);
    expect(result.messages.any((m) => m.content.contains('历史消息')), isFalse);
    expect(result.trimmedHistoryCount, 4);
  });

  test('removed chatHistory omits history entirely', () {
    final result = bridge.buildPrompt(
      character: _character(),
      messages: _history(4),
      preset: _presetWithoutHistory(),
    );

    expect(result.messages.where((m) => m.identifier == 'chatHistory'), isEmpty);
    expect(result.messages.any((m) => m.content.contains('历史消息')), isFalse);
    expect(result.trimmedHistoryCount, 4);
  });

  test('main and jailbreak honor preset roles and forbidOverrides', () {
    final preset = ChatCompletionPreset(
      id: 'p-roles',
      name: '角色测试',
      prompts: const [
        PromptItem(
          identifier: 'main',
          name: 'Main',
          role: 'user',
          content: '预设主提示',
          forbidOverrides: true,
        ),
        PromptItem(identifier: 'chatHistory', name: 'Chat History', marker: true),
        PromptItem(identifier: 'jailbreak', name: 'JB', role: 'assistant', content: '预设越狱'),
      ],
      promptOrder: const [
        PromptOrderEntry(identifier: 'main'),
        PromptOrderEntry(identifier: 'chatHistory'),
        PromptOrderEntry(identifier: 'jailbreak'),
      ],
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
    );

    final result = bridge.buildPrompt(character: _character(), messages: _history(2), preset: preset);

    final mainMsg = result.messages.firstWhere((m) => m.identifier == 'main');
    // forbidOverrides wins over the character's systemPrompt.
    expect(mainMsg.role, 'user');
    expect(mainMsg.content, '预设主提示');

    final jailbreakMsg = result.messages.firstWhere((m) => m.identifier == 'jailbreak');
    // Without forbidOverrides the character's post-history instructions win.
    expect(jailbreakMsg.role, 'assistant');
    expect(jailbreakMsg.content, '角色自带越狱提示词');
  });

  test('in-chat preset prompt injects into history at its depth', () {
    final preset = ChatCompletionPreset(
      id: 'p-depth',
      name: '深度测试',
      prompts: const [
        PromptItem(identifier: 'main', name: 'Main', content: '主提示'),
        PromptItem(
          identifier: 'depthNote',
          name: 'Depth Note',
          content: '深度注入内容',
          injectionPosition: 1,
          injectionDepth: 2,
        ),
        PromptItem(identifier: 'chatHistory', name: 'Chat History', marker: true),
      ],
      promptOrder: const [
        PromptOrderEntry(identifier: 'main'),
        PromptOrderEntry(identifier: 'depthNote'),
        PromptOrderEntry(identifier: 'chatHistory'),
      ],
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
    );

    final result = bridge.buildPrompt(character: _character(), messages: _history(4), preset: preset);

    final ids = result.messages.map((m) => m.identifier).toList();
    final noteIdx = ids.indexOf('depthNote');
    expect(noteIdx, greaterThanOrEqualTo(0));
    // Depth 2 leaves two history messages after the injected block.
    expect(ids.skip(noteIdx + 1).where((id) => id == 'chatHistory').length, 2);
    expect(
      result.messages.firstWhere((m) => m.identifier == 'depthNote').content,
      '深度注入内容',
    );
  });

  test('token budget trims the oldest history and keeps the newest', () {
    final preset = defaultChatPreset.copyWith(maxContext: 560, maxTokens: 500);

    final result = bridge.buildPrompt(character: _character(), messages: _history(100), preset: preset);

    expect(result.trimmedHistoryCount, greaterThan(0));
    expect(result.trimmedHistoryCount, lessThan(100));

    final historyContents =
        result.messages.where((m) => m.identifier == 'chatHistory').map((m) => m.content).toList();
    expect(historyContents.contains('历史消息 99 内容'), isTrue);
    expect(historyContents.contains('历史消息 0 内容'), isFalse);
  });

  test('world info blocks carry worldInfo identifiers and wi: depth prefix', () {
    final book = WorldInfoBook(
      id: 'wb-test',
      name: '测试世界书',
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
      entries: [
        WorldInfoEntry(
          id: 'wi-before',
          keys: const ['关键词'],
          content: '前置设定内容',
          constant: true,
          position: WorldInfoPosition.beforeChar,
        ),
        WorldInfoEntry(
          id: 'wi-after',
          keys: const ['关键词'],
          content: '后置设定内容',
          constant: true,
          position: WorldInfoPosition.afterChar,
        ),
        WorldInfoEntry(
          id: 'wi-depth',
          keys: const ['关键词'],
          content: '深度设定内容',
          constant: true,
          position: WorldInfoPosition.atDepth,
          depth: 1,
        ),
      ],
    );

    final result = bridge.buildPrompt(
      character: _character(),
      messages: _history(4),
      worldBooks: [book],
    );

    final ids = result.messages.map((m) => m.identifier).toList();
    expect(ids, contains('worldInfoBefore'));
    expect(ids, contains('worldInfoAfter'));

    // The at-depth entry is injected into the history with the `wi:` prefix,
    // one message above the bottom at depth 1.
    final depthIdx = ids.indexOf('wi:wi-depth');
    expect(depthIdx, greaterThanOrEqualTo(0));
    expect(ids.skip(depthIdx + 1).where((id) => id == 'chatHistory').length, 1);
  });

  test('importPresetJson parses SillyTavern exports and preserves prompt fields', () {
    final stJson = jsonEncode({
      'name': 'ST 预设',
      'prompts': [
        {
          'identifier': 'main',
          'name': 'Main',
          'role': 'user',
          'content': '主提示',
          'forbid_overrides': true,
          'injection_position': 1,
          'injection_depth': 2,
        },
        {'identifier': 'chatHistory', 'name': 'Chat History', 'marker': true},
      ],
      'prompt_order': [
        {
          'character_id': 100001,
          'order': [
            {'identifier': 'main', 'enabled': true},
            {'identifier': 'chatHistory', 'enabled': false},
          ],
        }
      ],
    });

    final preset = bridge.importPresetJson(stJson, name: '导入名');

    expect(preset.name, '导入名');
    expect(preset.prompts.length, 2);
    expect(preset.prompts.first.role, 'user');
    expect(preset.prompts.first.forbidOverrides, true);
    expect(preset.prompts.first.injectionPosition, 1);
    expect(preset.prompts.first.injectionDepth, 2);
    expect(preset.promptOrder.length, 2);
    expect(preset.promptOrder.last.enabled, isFalse);
  });

  test('importPresetJson rejects non-preset JSON', () {
    expect(() => bridge.importPresetJson('[1, 2, 3]'), throwsFormatException);
    expect(() => bridge.importPresetJson('42'), throwsFormatException);
    expect(() => bridge.importPresetJson('{"temperature": 0.9}'), throwsFormatException);
  });

  test('ChatMessageInput.toJson never sends the identifier to the model', () {
    const msg = ChatMessageInput(role: 'system', content: '内容', identifier: 'main');
    expect(msg.toJson(), {'role': 'system', 'content': '内容'});
  });
}
