import 'dart:io';

import 'package:luna_tavern/widgets/chat/word_range_dialog.dart';
import 'package:luna_tavern/widgets/profile/preset_editor.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/core/rust_bridge.dart';
import 'package:luna_tavern/core/storage/local_repository.dart';
import 'package:luna_tavern/models/models.dart';
import 'package:luna_tavern/state/app_state.dart';
import 'package:luna_tavern/widgets/profile/preset_prompt_order.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Widget regression tests for the preset prompt orchestration page:
/// jump-to-block on a large preset, cancelling block creation, block editing
/// and search / enabled-only filtering.

/// Preset with [count] editable blocks in prompt_order; every block is
/// referenced by the order. Names are zero-padded so a query matches exactly
/// one block. [extraPrompts] are blocks left outside the order.
ChatCompletionPreset _preset(
  int count, {
  Set<int> disabled = const {},
  List<PromptItem> extraPrompts = const [],
}) {
  final prompts = <PromptItem>[
    ...List.generate(
      count,
      (i) => PromptItem(
        identifier: 'blk_$i',
        name: '块 ${i.toString().padLeft(3, '0')}',
        role: 'system',
        content: '内容 ${i.toString().padLeft(3, '0')}',
      ),
    ),
    ...extraPrompts,
  ];
  final order = List.generate(
    count,
    (i) =>
        PromptOrderEntry(identifier: 'blk_$i', enabled: !disabled.contains(i)),
  );
  return ChatCompletionPreset(
    id: 'preset_test',
    name: '测试预设',
    prompts: prompts,
    promptOrder: order,
    createdAt: 1700000000000,
    updatedAt: 1700000000000,
  );
}

void main() {
  late Directory tempDir;
  late AppState appState;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('preset_editor_test_');
    final bridge = RustBridge(forceFallback: true);
    final repo = LocalDataRepository(
      baseDirectory: tempDir,
      rustBridge: bridge,
    );
    appState = AppState(repository: repo, rustBridge: bridge);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets(
    'small screen custom range validates and warns without blocking',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(
          home: WordRangeDialog(initial: null, maxTokens: 1500),
        ),
      );
      await tester.tap(find.text('自定义'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '1200');
      await tester.enterText(find.byType(TextFormField).last, '900');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextFormField).last, '1800');
      await tester.pump();
      expect(find.text('当前输出上限可能写不完'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('script switch edits draft and marks unsupported extensions', (
    tester,
  ) async {
    final preset = _preset(1).copyWith(
      extraFields: {
        'extensions': {
          'tavern_helper': {},
          'regex_scripts': [
            {
              'scriptName': '示例',
              'markdownOnly': true,
              'findRegex': 'a',
              'replaceString': '<style>text</style>',
            },
          ],
        },
      },
    );
    ChatCompletionPreset? edited;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PresetScripts(draft: preset, onChanged: (v) => edited = v),
        ),
      ),
    );
    expect(find.textContaining('酒馆助手'), findsOneWidget);
    expect(find.textContaining('HTML'), findsOneWidget);
    await tester.tap(find.text('示例'));
    await tester.pump();
    expect(edited!.regexScripts.single.disabled, isTrue);
    expect(preset.regexScripts.single.disabled, isFalse);
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    required ChatCompletionPreset draft,
    required ValueChanged<ChatCompletionPreset> onChanged,
    GlobalKey<PresetPromptOrderPageState>? key,
  }) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: MaterialApp(
          home: Scaffold(
            body: PresetPromptOrderPage(
              key: key,
              draft: draft,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('jumps deterministically to a far block of a large preset', (
    WidgetTester tester,
  ) async {
    const count = 120;
    final key = GlobalKey<PresetPromptOrderPageState>();
    await pumpPage(tester, draft: _preset(count), onChanged: (_) {}, key: key);

    // Sanity: the far row is off-screen in the default 800x600 viewport.
    expect(find.text('块 119'), findsNothing);

    key.currentState!.focusPrompt('blk_119');
    // Allow the jump and the temporary highlight to finish.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 4));

    final row = find.text('块 119');
    expect(row, findsOneWidget);
    final rect = tester.getRect(row);
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(600));
  });

  testWidgets(
    'dragging down reorders the enabled and disabled entries together',
    (tester) async {
      ChatCompletionPreset? captured;
      await pumpPage(
        tester,
        draft: _preset(120, disabled: {1}),
        onChanged: (v) => captured = v,
      );
      final start = tester.getCenter(find.text('块 000'));
      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 600));
      final distance = tester.getCenter(find.text('块 002')) - start;
      for (var step = 1; step <= 12; step++) {
        await gesture.moveTo(start + distance * (step / 12));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(milliseconds: 400));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(captured!.promptOrder.first.identifier, 'blk_1');
      expect(captured!.promptOrder.first.enabled, isFalse);
      expect(captured!.promptOrder.take(3).map((e) => e.identifier), [
        'blk_1',
        'blk_2',
        'blk_0',
      ]);
    },
  );

  testWidgets('cancelling block creation inserts nothing', (
    WidgetTester tester,
  ) async {
    ChatCompletionPreset? captured;
    await pumpPage(tester, draft: _preset(6), onChanged: (v) => captured = v);

    await tester.tap(find.text('新增块'));
    await tester.pumpAndSettle();
    expect(find.text('新增提示词块'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(find.text('新增提示词块'), findsNothing);
    expect(find.text('自定义提示词'), findsNothing);
    expect(captured, isNull, reason: '取消后不应写入草稿');
  });

  testWidgets('edits a block through the dialog and reports the draft', (
    WidgetTester tester,
  ) async {
    ChatCompletionPreset? captured;
    await pumpPage(tester, draft: _preset(6), onChanged: (v) => captured = v);

    await tester.tap(find.text('块 002'));
    await tester.pumpAndSettle();
    expect(find.text('编辑提示词块'), findsOneWidget);

    // First TextField inside the dialog is the name field.
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.first, '改名块');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('编辑提示词块'), findsNothing);
    expect(captured, isNotNull);
    final edited = captured!.prompts.firstWhere((p) => p.identifier == 'blk_2');
    expect(edited.name, '改名块');
    // Other blocks and the order are untouched.
    expect(captured!.prompts.length, 6);
    expect(captured!.promptOrder.length, 6);
  });

  testWidgets(
    'search and enabled-only filters narrow the list and disable dragging',
    (WidgetTester tester) async {
      final draft = _preset(
        8,
        disabled: const {3},
        extraPrompts: const [
          PromptItem(identifier: 'loose', name: '游离块', role: 'system'),
        ],
      );
      ChatCompletionPreset? captured;
      await pumpPage(tester, draft: draft, onChanged: (v) => captured = v);

      final searchField = find.widgetWithText(TextField, '搜索名称 / 正文 / 标识');

      // Search by identifier without matching the query in the text field.
      await tester.enterText(searchField, 'blk_3');
      await tester.pumpAndSettle();

      expect(find.text('块 003'), findsOneWidget);
      expect(find.text('块 004'), findsNothing);
      expect(find.text('筛选中：拖拽排序已禁用'), findsOneWidget);
      expect(find.text('未编排块 (0)'), findsOneWidget);
      expect(find.text('暂无未编排块'), findsOneWidget);

      // Enabled-only keeps the search result and hides the unordered tray.
      await tester.tap(find.text('仅启用'));
      await tester.pumpAndSettle();

      expect(find.textContaining('未编排块'), findsNothing);
      expect(find.text('暂无未编排块'), findsNothing);

      // Clearing the query with enabled-only still on hides the disabled block.
      await tester.enterText(searchField, '');
      await tester.pumpAndSettle();

      expect(find.text('筛选中：拖拽排序已禁用'), findsOneWidget);
      expect(find.text('块 003'), findsNothing);
      expect(find.text('块 004'), findsOneWidget);
      expect(find.textContaining('未编排块'), findsNothing);

      // Turning the filter off restores the full reorderable list and tray.
      await tester.tap(find.text('仅启用'));
      await tester.pumpAndSettle();

      expect(find.text('筛选中：拖拽排序已禁用'), findsNothing);
      expect(find.text('块 003'), findsOneWidget);
      await tester.drag(
        find.byType(ReorderableListView),
        const Offset(0, -550),
      );
      await tester.pumpAndSettle();
      expect(find.text('未编排块 (1)'), findsOneWidget);
      expect(find.text('游离块'), findsOneWidget);
      expect(captured, isNull);
    },
  );
}
