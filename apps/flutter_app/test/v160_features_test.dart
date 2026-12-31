import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/models/reading.dart';
import 'package:luna_tavern/screens/chat_screen.dart';
import 'package:luna_tavern/state/app_state.dart';
import 'package:luna_tavern/widgets/chat/avg_stage_view.dart';
import 'package:luna_tavern/widgets/chat/stream_text_buffer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LunaTavern v1.6.0 Core Features', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('luna_v160_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('custom overlay injects non-destructively without touching V2 card export', () async {
      final bridge = RustBridge(forceFallback: true);
      final state = AppState(
        repository: LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge),
        rustBridge: bridge,
      );
      await state.initialize();

      final char = state.characters.first;
      final originalCardJson = char.toCardV2Json().toString();
      final session = await state.createNewSession(char.id);

      await state.saveCharacterOverlay(
        char.id,
        text: '{{char}}其实偷偷藏着一枚旧怀表，只对{{user}}提起过。',
        enabled: true,
      );

      final built = await state.previewPreset(state.activePreset, session);
      final overlayMsg = built.messages
          .where((m) => m.identifier == 'luna:custom_overlay')
          .single;
      expect(overlayMsg.content, contains('${char.name}其实偷偷藏着一枚旧怀表'));
      expect(overlayMsg.content, contains(state.activePersona.name));

      // Original V2 character card stays completely clean.
      expect(state.characters.first.toCardV2Json().toString(), originalCardJson);

      // Disabling keeps text saved but stops prompt injection.
      await state.saveCharacterOverlay(
        char.id,
        text: state.overlayForCharacter(char.id).text,
        enabled: false,
      );
      final disabledBuilt = await state.previewPreset(state.activePreset, session);
      expect(
        disabledBuilt.messages.where((m) => m.identifier == 'luna:custom_overlay'),
        isEmpty,
      );
      expect(state.overlayForCharacter(char.id).text, isNotEmpty);
    });

    test('bracket style, parallel save slots, narration, edit badge, and event bond -> world info', () async {
      final bridge = RustBridge(forceFallback: true);
      final state = AppState(
        repository: LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge),
        rustBridge: bridge,
      );
      await state.initialize();

      final char = state.characters.first;
      final session = await state.createNewSession(char.id);
      await state.setWordRange(session.id, WordRange.choices.first);
      await state.setBracketStyle(session.id, 'high');

      final built = await state.previewPreset(
        state.activePreset,
        state.activeSession!,
      );
      expect(
        built.messages.any(
          (m) =>
              m.identifier == 'luna:bracket_style' &&
              m.content.contains('增加细腻的'),
        ),
        isTrue,
      );

      // `/旁白` narration inserts a system narration beat.
      await state.sendNarration('三天后的雨夜，港口灯塔熄灭了最后一盏灯。', triggerReply: false);
      expect(state.activeMessages.last.isNarration, isTrue);

      // Editing marks the message as edited.
      final lastId = state.activeMessages.last.id;
      await state.editMessage(lastId, '三天后的暴风雨夜，港口灯塔彻底熄灭。');
      expect(state.activeMessages.last.isEdited, isTrue);

      // Snapshot current session as a parallel save slot without switching away.
      final snapshot = await state.saveCurrentAsSlot(
        title: '灯塔熄灭前存档',
        note: '准备试探真相线',
        switchToNew: false,
      );
      expect(snapshot, isNotNull);
      expect(snapshot!.title, '灯塔熄灭前存档');
      expect(snapshot.slotNote, '准备试探真相线');
      expect(snapshot.bracketStyle, 'high');
      expect(snapshot.wordRange, WordRange.choices.first);
      expect(snapshot.messageCount, state.activeMessages.length);
      expect(state.activeSession!.id, session.id);

      // Event bond saves to memory and promotes into a character-bound World Info book.
      final bond = await state.addEventBond(
        characterId: char.id,
        title: '灯塔雨夜之约',
        content: '两人在熄灭的港口灯塔下交换了旧怀表作为信物。',
        keywords: const ['灯塔', '怀表'],
        alsoSaveToWorldInfo: true,
      );
      expect(bond.tags, contains('事件羁绊'));
      final updatedChar = state.characters.firstWhere((c) => c.id == char.id);
      final bondBookId = 'wb_bonds_${char.id}';
      expect(updatedChar.worldBookIds, contains(bondBookId));
      final bondBook = state.worldBooks.firstWhere((b) => b.id == bondBookId);
      expect(bondBook.entries.single.comment, '灯塔雨夜之约');
      expect(bondBook.entries.single.keys, ['灯塔', '怀表']);
    });

    testWidgets('ChatScreen switches IM <-> AVG cleanly and renders narration + edited badge', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final bridge = RustBridge(forceFallback: true);
      late AppState state;
      await tester.runAsync(() async {
        state = AppState(
          repository: LocalDataRepository(baseDirectory: tempDir, rustBridge: bridge),
          rustBridge: bridge,
        );
        await state.initialize();
        await state.createNewSession(state.characters.first.id);
        await state.sendNarration('钟楼敲响了午夜十二下。', triggerReply: false);
        await state.editMessage(state.activeMessages.first.id, '（她抬眼看向你）“改写后的开场白。”');
      });

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: MaterialApp(
            home: ChatScreen(
              characterId: state.activeCharacter!.id,
              sessionId: state.activeSession!.id,
            ),
          ),
        ),
      );
      for (var i = 0; i < 40 && find.text('钟楼敲响了午夜十二下。').evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('钟楼敲响了午夜十二下。'), findsOneWidget);
      expect(find.text('已被改写'), findsOneWidget);

      // Switch to AVG visual novel mode via top bar button.
      await tester.tap(find.byTooltip('切换 AVG 剧场态'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.byType(AvgStageView), findsOneWidget);
      expect(find.text('切回列表'), findsOneWidget);

      // Return to IM list.
      await tester.tap(find.text('切回列表'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.byType(AvgStageView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SmoothStreamText reveals text smoothly and flushes on demand', (tester) async {
      final key = GlobalKey<SmoothStreamTextState>();
      const sample = '夜风吹过长廊，灯火微微摇曳，远处传来熟悉的脚步声。';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmoothStreamText(
              sample,
              const Reading(),
              true,
              key: key,
              live: true,
              enabled: true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      key.currentState!.flush();
      await tester.pump();
      expect(find.textContaining('熟悉的脚步声'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
