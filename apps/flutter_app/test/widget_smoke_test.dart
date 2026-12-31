import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/providers/llm_provider.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/widgets/chat/message_bubble.dart';
import 'package:luna_tavern/screens/chat_screen.dart';
import 'package:luna_tavern/screens/home_shell.dart';
import 'package:luna_tavern/state/app_state.dart';
import 'package:luna_tavern/theme/luna_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _Suggestions extends LlmProvider {
  @override
  Future<String> completeChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async => '建议甲\n建议乙\n建议丙';
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('LunaTavern Widget Smoke Tests', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('luna_widget_smoke_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets(
      '360px large text: edit length and insert without replacing selection',
      (tester) async {
        tester.view.physicalSize = const Size(720, 1440);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final bridge = RustBridge(forceFallback: true);
        late AppState state;
        Future<void> settle() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 450));
          await tester.pump();
        }

        await tester.runAsync(() async {
          state = AppState(
            repository: LocalDataRepository(
              baseDirectory: tempDir,
              rustBridge: bridge,
            ),
            rustBridge: bridge,
            llmProvider: _Suggestions(),
          );
          await state.initialize();
          await state.saveProfile(
            state.activeProfile!.copyWith(apiKey: 'test-only'),
          );
          final chat = await state.createNewSession(state.characters.first.id);
          await state.setActionOptions(chat.id, true);
          await state.setSessionPreset(
            state.presets.singleWhere((p) => p.isHfeilong).id,
          );
        });
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: state,
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: ChatScreen(characterId: state.activeCharacter!.id),
            ),
          ),
        );
        for (
          var i = 0;
          i < 100 && find.byType(MessageBubble).evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        await settle();
        expect(find.byType(MessageBubble), findsOneWidget);
        await tester.tap(find.text('篇幅 · 中'));
        await settle();
        await tester.ensureVisible(find.text('自定义'));
        await tester.tap(find.text('自定义'));
        await settle();
        await tester.enterText(find.byType(TextFormField).first, '350');
        await tester.enterText(find.byType(TextFormField).last, '450');
        await settle();
        expect(find.textContaining('400 字'), findsOneWidget);
        await tester.tap(find.text('取消'));
        await settle();
        expect(state.activeSession!.wordRange, isNull);
        final controller = tester
            .widget<TextField>(find.byType(TextField).last)
            .controller!;
        controller.value = const TextEditingValue(
          text: '前后',
          selection: TextSelection(baseOffset: 0, extentOffset: 1),
        );
        await tester.ensureVisible(find.text('获取建议'));
        await tester.tap(find.text('获取建议'));
        await settle();
        await tester.tap(find.text('建议甲').first);
        await settle();
        await tester.tap(find.text('在光标处插入'));
        await settle();
        expect(controller.text, '前建议甲后');
        expect(state.activeMessages, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('opens a long chat at the newest bubble on a small screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final bridge = RustBridge(forceFallback: true);
      final repo = await tester.runAsync(
        () async =>
            LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge),
      );
      final state = AppState(repository: repo!, rustBridge: bridge);
      late ChatSession chat;
      await tester.runAsync(() async {
        await state.initialize();
        chat = await state.createNewSession(state.characters.first.id);
        await repo.saveMessages(
          chat.id,
          List.generate(
            1000,
            (i) => ChatMessage(
              id: 'm$i',
              sessionId: chat.id,
              role: 'user',
              content: 'message $i',
              timestamp: i,
            ),
          ),
        );
      });
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: MaterialApp(
            home: ChatScreen(characterId: chat.characterId, sessionId: chat.id),
          ),
        ),
      );
      for (var i = 0; i < 100 && state.activeMessages.length != 1000; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pump();
      final bubbles = tester.widgetList<MessageBubble>(
        find.byType(MessageBubble),
      );
      expect(bubbles.first.message!.id, 'm999');
      expect(bubbles.length, lessThan(30));
      expect(find.text('说点什么……'), findsOneWidget);
    });

    testWidgets(
      'boots HomeShell, renders seed characters, toggles MaoBox mode, switches 4 tabs, and opens ChatScreen without exceptions',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final bridge = RustBridge(forceFallback: true);
        final repo = await tester.runAsync(
          () async =>
              LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge),
        );
        final appState = AppState(repository: repo!, rustBridge: bridge);

        await tester.runAsync(() async {
          await appState.initialize();
        });
        expect(appState.initialized, isTrue);

        final errors = <String>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          errors.add(details.toString());
        };

        Future<void> flushIo(bool Function() ready) async {
          for (var i = 0; i < 20 && !ready(); i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 15)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
          await tester.pump(const Duration(milliseconds: 250));
        }

        try {
          await tester.pumpWidget(
            ChangeNotifierProvider<AppState>.value(
              value: appState,
              child: MaterialApp(
                theme: LunaTheme.buildTheme(appState.activeTheme),
                home: const HomeShell(),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));

          // 1. Discover screen renders brand header and curated Chinese seed characters
          expect(find.text('LunaTavern'), findsWidgets);
          expect(find.text('林汐 (Zero-7)'), findsWidgets);

          // 2. Toggle MaoBox full-screen swipe mode (`沉浸刷`) and back (`瀑布流`)
          await tester.tap(find.text('沉浸刷').first);
          await flushIo(() => find.byType(PageView).evaluate().isNotEmpty);
          expect(appState.discoverViewMode, 'maobox');
          expect(find.byType(PageView), findsOneWidget);
          expect(find.text('沉浸漫游'), findsOneWidget);
          expect(find.text('林汐 (Zero-7)'), findsWidgets);

          await tester.tap(find.text('瀑布流').first);
          await flushIo(() => find.byType(PageView).evaluate().isEmpty);
          expect(appState.discoverViewMode, 'xingye');

          // 3. Switch across all 4 tabs: 消息 -> 创建 -> 我的 -> 发现
          await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.byIcon(Icons.person_outline_rounded));
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.byIcon(Icons.explore_outlined));
          await tester.pump(const Duration(milliseconds: 300));

          // 4. Open ChatScreen by tapping seed character `林汐 (Zero-7)`
          await tester.tap(find.text('林汐 (Zero-7)').first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          await flushIo(
            () =>
                appState.activeSession != null &&
                appState.activeMessages.isNotEmpty,
          );
        } finally {
          FlutterError.onError = prevOnError;
        }

        expect(
          errors,
          isEmpty,
          reason:
              'Uncaught Flutter widget/layout errors (${errors.length}):\n${errors.join('\n===\n')}',
        );
        expect(find.byType(ChatScreen), findsOneWidget);
        expect(find.text('林汐 (Zero-7)'), findsWidgets);
        expect(appState.activeSession, isNotNull);
        expect(appState.activeMessages, isNotEmpty);
      },
    );
  });
}
