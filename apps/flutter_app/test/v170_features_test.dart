import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/state/app_state.dart';
import 'package:luna_tavern/widgets/chat/chat_drawers.dart';
import 'package:luna_tavern/widgets/profile/connection_profiles_screen.dart';
import 'package:luna_tavern/widgets/profile/world_info_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingLlmProvider implements GenerationProvider {
  final List<
    ({String profileId, List<ChatMessageInput> messages, bool streamed})
  >
  calls = [];
  String nextCompleteReply = '默认摘要回复';
  String nextStreamReply = '默认正文回复';

  @override
  Stream<StreamChunk> streamChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    calls.add((
      profileId: profile.id,
      messages: List.of(messages),
      streamed: true,
    ));
    yield StreamChunk(contentDelta: nextStreamReply, done: true);
  }

  @override
  Future<String> completeChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async {
    calls.add((
      profileId: profile.id,
      messages: List.of(messages),
      streamed: false,
    ));
    return nextCompleteReply;
  }

  @override
  Future<List<String>> listModels(ConnectionProfile profile) async => [
    profile.model,
  ];

  @override
  Future<ConnectionTestResult> testConnection(
    ConnectionProfile profile,
  ) async => const ConnectionTestResult(ok: true, message: 'OK', latencyMs: 12);

  @override
  Future<ImageGenResult> generateImage(
    ConnectionProfile profile, {
    required String prompt,
    String aspectRatio = '3:4',
    String? saveDirectory,
  }) async {
    throw UnimplementedError();
  }
}

String? _hostNativeLibraryPath() {
  final candidates = [
    '../../crates/target/release/libluna_core.dylib',
    '../../crates/target/debug/libluna_core.dylib',
    '../../crates/target/release/libluna_core.so',
    '../../crates/target/debug/libluna_core.so',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }
  return null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LunaTavern v1.7.0 Core Features', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('luna_v170_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('auxiliary profile routes summary/bond/suggestions and falls back cleanly', () async {
      final bridge = RustBridge(forceFallback: true);
      final provider = _RecordingLlmProvider();
      final state = AppState(
        repository: LocalDataRepository(
          baseDirectory: tempDir,
          rustBridge: bridge,
        ),
        rustBridge: bridge,
        llmProvider: provider,
      );
      await state.initialize();

      final now = DateTime.now().millisecondsSinceEpoch;
      final primary = ConnectionProfile(
        id: 'prof_primary',
        name: '主力旗舰模型',
        provider: ProviderType.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'sk-primary',
        model: 'claude-sonnet-4',
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );
      final aux = ConnectionProfile(
        id: 'prof_aux',
        name: '轻量省钱副模型',
        provider: ProviderType.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'sk-aux',
        model: 'gemini-2.5-flash',
        createdAt: now,
        updatedAt: now,
      );
      await state.saveProfile(primary);
      await state.saveProfile(aux);
      await state.setActiveProfile(primary.id);
      await state.setAuxiliaryProfile(aux.id);

      expect(state.isUsingAuxiliaryProfile, isTrue);
      expect(state.effectiveAuxiliaryProfile?.id, aux.id);

      final char = state.characters.first;
      final session = await state.createNewSession(char.id);
      await state.setActionOptions(session.id, true);

      // 1. Primary chat message uses primary profile.
      await state.sendMessage('今晚风真大。');
      expect(provider.calls.last.profileId, primary.id);
      expect(provider.calls.last.streamed, isTrue);

      // 2. Story summary uses auxiliary profile.
      provider.nextCompleteReply = '两人在寒风中确认了约定。';
      final summary = await state.summarizeActiveChatToMemory();
      expect(summary, isNotNull);
      expect(summary!.isGlobal, isTrue);
      expect(provider.calls.last.profileId, aux.id);

      // 3. Event bond distillation uses auxiliary profile.
      provider.nextCompleteReply = '标题：寒风之约\n摘要：两人立下重逢约定。\n关键词：寒风，约定';
      final bond = await state.distillEventBond(state.activeMessages);
      expect(bond?.title, '寒风之约');
      expect(provider.calls.last.profileId, aux.id);

      // 4. Reply suggestions use auxiliary profile.
      provider.nextCompleteReply = '（递过外套）“别着凉了。”\n（望向远方）“我们走吧。”\n“你在想什么？”';
      final suggestions = await state.generateReplySuggestions();
      expect(suggestions.length, 3);
      expect(provider.calls.last.profileId, aux.id);

      // 5. Fallback to primary when auxiliary profile has no API key or is deleted.
      await state.saveProfile(aux.copyWith(apiKey: ''));
      expect(state.isUsingAuxiliaryProfile, isFalse);
      expect(state.effectiveAuxiliaryProfile?.id, primary.id);

      await state.deleteProfile(aux.id);
      expect(state.auxiliaryProfileId, isNull);
    });

    test('directed reroll injects one-shot directive without polluting history or next turn', () async {
      final bridge = RustBridge(forceFallback: true);
      final provider = _RecordingLlmProvider();
      final state = AppState(
        repository: LocalDataRepository(
          baseDirectory: tempDir,
          rustBridge: bridge,
        ),
        rustBridge: bridge,
        llmProvider: provider,
      );
      await state.initialize();

      final now = DateTime.now().millisecondsSinceEpoch;
      final profile = ConnectionProfile(
        id: 'prof_main',
        name: 'Main',
        provider: ProviderType.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'sk-main',
        model: 'deepseek-chat',
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );
      await state.saveProfile(profile);
      await state.setActiveProfile(profile.id);

      final char = state.characters.first;
      await state.createNewSession(char.id);
      provider.nextStreamReply = '第一版普通回复。';
      await state.sendMessage('你好。');
      expect(state.activeMessages.last.swipes.length, 1);

      // Directed reroll appends swipe #2 and injects `luna:reroll_directive`.
      provider.nextStreamReply = '（垂眸未语）“……有事？”';
      await state.regenerateLastResponse(directive: '语气冷淡克制，别替{{user}}做动作');
      final directedCall = provider.calls.last;
      expect(directedCall.messages.last.identifier, 'luna:reroll_directive');
      expect(directedCall.messages.last.content, contains('语气冷淡克制'));
      expect(
        directedCall.messages.last.content,
        contains(state.activePersona.name),
      );
      expect(state.activeMessages.last.swipes.length, 2);
      expect(state.activeMessages.last.activeContent, '（垂眸未语）“……有事？”');

      // Subsequent normal reroll must NOT contain the previous one-shot directive.
      provider.nextStreamReply = '第三版普通重说。';
      await state.regenerateLastResponse();
      final normalCall = provider.calls.last;
      expect(
        normalCall.messages.where(
          (m) => m.identifier == 'luna:reroll_directive',
        ),
        isEmpty,
      );
      expect(state.activeMessages.last.swipes.length, 3);
    });

    test('branch memory isolation and Chat Break soft reset preserve global memories cleanly', () async {
      final bridge = RustBridge(forceFallback: true);
      final provider = _RecordingLlmProvider();
      final state = AppState(
        repository: LocalDataRepository(
          baseDirectory: tempDir,
          rustBridge: bridge,
        ),
        rustBridge: bridge,
        llmProvider: provider,
      );
      await state.initialize();

      final now = DateTime.now().millisecondsSinceEpoch;
      final mainProf = ConnectionProfile(
        id: 'p_main',
        name: 'Main',
        provider: ProviderType.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'sk-main',
        model: 'main-model',
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );
      final auxProf = ConnectionProfile(
        id: 'p_aux',
        name: 'Aux',
        provider: ProviderType.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'sk-aux',
        model: 'aux-mini',
        createdAt: now,
        updatedAt: now,
      );
      await state.saveProfile(mainProf);
      await state.saveProfile(auxProf);
      await state.setActiveProfile(mainProf.id);
      await state.setAuxiliaryProfile(auxProf.id);

      final char = state.characters.first;
      final s1 = await state.createNewSession(char.id);
      await state.setWordRange(s1.id, WordRange.choices.first);
      await state.setBracketStyle(s1.id, 'low');
      provider.nextStreamReply = '旧篇章里的复读台词。';
      await state.sendMessage('旧篇章里的第一句话。');

      // Add one global memory and one session-scoped memory in s1.
      await state.addEventBond(
        characterId: char.id,
        title: '全局信物',
        content: '双方交换过银色怀表。',
        isGlobal: true,
      );
      final scoped = await state.addEventBond(
        characterId: char.id,
        title: '旧线秘密',
        content: '仅在旧线触发的密道机关。',
        isGlobal: false,
      );
      expect(scoped.sessionId, s1.id);

      // 1. Clean branch (`inheritSessionMemories: false`) sees global memory only, NOT s1's scoped memory.
      final cleanBranch = await state.branchFromMessage(
        state.activeMessages.last.id,
        title: '干净支线',
        switchToNew: false,
        inheritSessionMemories: false,
      );
      expect(cleanBranch, isNotNull);
      final cleanMems = state.memoriesForSession(char.id, cleanBranch!.id);
      expect(cleanMems.map((m) => m.title), contains('全局信物'));
      expect(cleanMems.map((m) => m.title), isNot(contains('旧线秘密')));

      // 2. Inherited branch (`inheritSessionMemories: true`) gets an isolated copy of s1's scoped memory.
      final inheritedBranch = await state.branchFromMessage(
        state.activeMessages.last.id,
        title: '继承支线',
        switchToNew: false,
        inheritSessionMemories: true,
      );
      expect(inheritedBranch, isNotNull);
      final inheritedMems = state.memoriesForSession(
        char.id,
        inheritedBranch!.id,
      );
      expect(inheritedMems.map((m) => m.title), containsAll(['全局信物', '旧线秘密']));

      // 3. Soft Reset (Chat Break) summarizes s1 via auxiliary profile into global memory and clears short-term chat.
      provider.nextCompleteReply = '上篇终章：两人在暴风雪前约定重聚。';
      final reset = await state.softResetToNewChapter(
        characterId: char.id,
        summarizeBeforeReset: true,
        customOpening: '（晨光初照，雪已停歇）“昨夜的事，还记得吗？”',
        title: '第二章 · 雪后初晴',
      );
      expect(reset, isNotNull);
      expect(provider.calls.last.profileId, auxProf.id);
      expect(reset!.summaryMemory, isNotNull);
      expect(reset.summaryMemory!.isGlobal, isTrue);
      expect(reset.session.title, '第二章 · 雪后初晴');
      expect(reset.session.bracketStyle, 'low');
      expect(reset.session.wordRange, WordRange.choices.first);
      expect(state.activeSession!.id, reset.session.id);
      // Old noisy dialogue is cleared from active messages, while old session remains archived.
      expect(state.activeMessages.length, 1);
      expect(state.activeMessages.single.activeContent, contains('晨光初照'));
      expect(
        state.sessionsForCharacter(char.id).any((s) => s.id == s1.id),
        isTrue,
      );

      // Prompt preview of the new chapter automatically injects both global memories (including Chat Break summary),
      // and excludes s1's scoped memory and old noisy turns.
      final built = await state.previewPreset(
        state.activePreset,
        reset.session,
      );
      final combinedPrompt = built.messages.map((m) => m.content).join('\n');
      expect(combinedPrompt, contains('两人在暴风雪前约定重聚'));
      expect(combinedPrompt, contains('双方交换过银色怀表'));
      expect(combinedPrompt, isNot(contains('旧篇章里的复读台词')));
      expect(combinedPrompt, isNot(contains('仅在旧线触发的密道机关')));
    });

    test('WorldInfo sticky/cooldown/delay and prefixCacheFriendly match across Dart fallback and Rust FFI', () {
      final bridges = <RustBridge>[
        RustBridge(forceFallback: true),
        if (_hostNativeLibraryPath() != null)
          RustBridge(explicitLibraryPath: _hostNativeLibraryPath()),
      ];
      final now = DateTime.now().millisecondsSinceEpoch;
      final char = LunaCharacter(
        id: 'c_lore',
        name: '林汐',
        description: '剑修少女',
        createdAt: now,
        updatedAt: now,
      );
      final book = WorldInfoBook(
        id: 'wb_timed',
        name: '时序测试书',
        scanDepth: 1,
        tokenBudget: 2000,
        recursiveScanning: true,
        createdAt: now,
        updatedAt: now,
        entries: [
          const WorldInfoEntry(
            id: 'static_const',
            keys: [],
            content: 'STATIC_CONST_RULE',
            constant: true,
            position: WorldInfoPosition.beforeChar,
            order: 10,
          ),
          const WorldInfoEntry(
            id: 'delayed_const',
            keys: [],
            content: 'DELAYED_REVEAL',
            constant: true,
            delay: 3,
            position: WorldInfoPosition.afterChar,
            order: 20,
          ),
          const WorldInfoEntry(
            id: 'sticky_cool',
            keys: ['龙晶'],
            content: 'DRAGON_CRYSTAL_LORE',
            constant: false,
            sticky: 2,
            cooldown: 2,
            position: WorldInfoPosition.afterChar,
            order: 30,
          ),
        ],
      );

      List<ChatMessage> makeMsgs(List<String> texts) => [
        for (var i = 0; i < texts.length; i++)
          ChatMessage(
            id: 'm$i',
            sessionId: 's1',
            role: i.isEven ? 'user' : 'assistant',
            content: texts[i],
            swipes: [texts[i]],
            timestamp: now + i,
          ),
      ];

      for (final bridge in bridges) {
        final label = bridge.isRustLoaded ? 'Rust FFI' : 'Dart Fallback';

        // Turn 1: dragon triggers sticky_cool; delayed_const blocked by delay=3.
        final p1 = bridge.buildPrompt(
          character: char,
          messages: makeMsgs(['发现一块龙晶']),
          worldBooks: [book],
          prefixCacheFriendly: true,
        );
        expect(p1.activatedWorldInfo.activated.map((e) => e.id).toList(), [
          'static_const',
          'sticky_cool',
        ], reason: label);
        // Prefix-cache friendly: constant stays in worldInfoBefore; dynamic moves to wi:dynamic_tail.
        expect(
          p1.messages.any(
            (m) =>
                m.identifier == 'worldInfoBefore' &&
                m.content.contains('STATIC_CONST_RULE'),
          ),
          isTrue,
          reason: label,
        );
        expect(
          p1.messages.any(
            (m) =>
                m.identifier == 'worldInfoAfter' &&
                m.content.contains('DRAGON_CRYSTAL_LORE'),
          ),
          isFalse,
          reason: label,
        );
        expect(
          p1.messages.any(
            (m) =>
                m.identifier == 'wi:dynamic_tail' &&
                m.content.contains('DRAGON_CRYSTAL_LORE'),
          ),
          isTrue,
          reason: label,
        );

        // Turn 2: no keyword, sticky=2 keeps sticky_cool alive.
        final p2 = bridge.buildPrompt(
          character: char,
          messages: makeMsgs(['发现一块龙晶', '四周很安静']),
          worldBooks: [book],
          prefixCacheFriendly: true,
        );
        expect(p2.activatedWorldInfo.activated.map((e) => e.id).toList(), [
          'static_const',
          'sticky_cool',
        ], reason: label);

        // Turn 3: keyword repeats, but sticky_cool is in cooldown [2,4); delayed_const unlocks at len=3.
        final p3 = bridge.buildPrompt(
          character: char,
          messages: makeMsgs(['发现一块龙晶', '四周很安静', '又提到龙晶']),
          worldBooks: [book],
          prefixCacheFriendly: true,
        );
        expect(p3.activatedWorldInfo.activated.map((e) => e.id).toList(), [
          'static_const',
          'delayed_const',
        ], reason: label);

        // Turn 5: cooldown expired (elapsed=4 >= 2+2), sticky_cool triggers again.
        final p5 = bridge.buildPrompt(
          character: char,
          messages: makeMsgs([
            '发现一块龙晶',
            '四周很安静',
            '又提到龙晶',
            '还在冷却龙晶',
            '冷却结束再提龙晶',
          ]),
          worldBooks: [book],
          prefixCacheFriendly: true,
        );
        expect(p5.activatedWorldInfo.activated.map((e) => e.id).toList(), [
          'static_const',
          'delayed_const',
          'sticky_cool',
        ], reason: label);
      }
    });

    testWidgets(
      'ConnectionProfilesScreen binds auxiliary profile and WorldInfoScreen toggles prefix cache',
      (tester) async {
        tester.view.physicalSize = const Size(780, 1688);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final bridge = RustBridge(forceFallback: true);
        late AppState state;
        await tester.runAsync(() async {
          state = AppState(
            repository: LocalDataRepository(
              baseDirectory: tempDir,
              rustBridge: bridge,
            ),
            rustBridge: bridge,
          );
          await state.initialize();
          final now = DateTime.now().millisecondsSinceEpoch;
          await state.saveProfile(
            ConnectionProfile(
              id: 'p_aux_ui',
              name: 'Flash 省钱槽',
              provider: ProviderType.gemini,
              baseUrl: 'https://generativelanguage.googleapis.com',
              apiKey: 'AIza-test',
              model: 'gemini-2.5-flash',
              createdAt: now,
              updatedAt: now,
            ),
          );
        });

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: state,
            child: const MaterialApp(home: ConnectionProfilesScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('轻量副模型（辅助任务省钱槽）'), findsOneWidget);
        await tester.tap(find.text('设为副模型').first);
        for (var i = 0; i < 20 && find.text('取消副模型').evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(state.auxiliaryProfileId, isNotNull);
        expect(find.text('恢复跟随主模型'), findsOneWidget);
        expect(find.text('取消副模型'), findsOneWidget);

        // Verify WorldInfoScreen prefix-cache friendly switch toggles state.
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: state,
            child: const MaterialApp(home: WorldInfoScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('前缀缓存友好模式（省输入费）'), findsOneWidget);
        expect(state.worldInfoPrefixCacheFriendly, isTrue);
        await tester.tap(find.text('前缀缓存友好模式（省输入费）'));
        for (var i = 0; i < 20 && state.worldInfoPrefixCacheFriendly; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(state.worldInfoPrefixCacheFriendly, isFalse);

        // Verify Directed Reroll dialog quick chip populates directive and returns it.
        String? returnedDirective;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async {
                    returnedDirective = await showDirectedRerollDialog(
                      context: ctx,
                      characterName: '林汐',
                    );
                  },
                  child: const Text('打开定向重说'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('打开定向重说'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('语气更冷淡克制一些'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('按要求重说'));
        await tester.pumpAndSettle();
        expect(returnedDirective, '语气更冷淡克制一些');
        expect(tester.takeException(), isNull);
      },
    );
  });
}
