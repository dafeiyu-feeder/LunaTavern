import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';
import 'preset_editor.dart';
import 'plugin_center_screen.dart';
import 'preset_preview.dart';

Future<void> _edit(
  BuildContext context,
  ChatCompletionPreset preset, {
  bool isNew = false,
  bool fromChat = false,
  String draftText = '',
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => PresetEditorScreen(
        preset: preset,
        isNew: isNew,
        fromChat: fromChat,
        draftText: draftText,
      ),
    ),
  );
}

/// The first row follows future changes to the default, even when the same
/// preset is also available as an explicit selection below it.
Future<void> showChatPresets(
  BuildContext context, {
  required String draftText,
}) async {
  final state = context.read<AppState>();
  final current = state.activePreset;
  final pinned = state.activeSession?.presetId == current.id;
  final presets = state.presets;
  final action = await showModalBottomSheet<({String? id, String action})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: state.activeTheme.bgSurface,
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * .72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('聊天预设'),
              subtitle: Text(
                current.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: '预览提示词',
                    icon: const Icon(Icons.visibility_outlined),
                    onPressed: () =>
                        Navigator.pop(sheet, (id: null, action: 'preview')),
                  ),
                  IconButton(
                    tooltip: '编辑预设',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        Navigator.pop(sheet, (id: null, action: 'edit')),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Consumer<AppState>(
              builder: (context, app, _) {
                final session = app.activeSession;
                final enabled = app.pluginManager.isEnabled(
                  'luna.reply-inspiration',
                );
                if (!enabled) {
                  return ListTile(
                    title: const Text('行动选项 · 回复灵感插件已关闭'),
                    subtitle: const Text('前往插件中心开启'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PluginCenterScreen(),
                      ),
                    ),
                  );
                }
                return SwitchListTile(
                  title: const Text('行动选项 · 当前聊天'),
                  subtitle: const Text('点击「获取建议」才会额外请求一次模型'),
                  value: session?.actionsEnabled ?? false,
                  onChanged: session == null || app.isStreaming
                      ? null
                      : (value) async {
                          try {
                            await app.setActionOptions(session.id, value);
                          } catch (_) {
                            if (context.mounted) {
                              showLunaSnack(context, '行动选项保存失败', isError: true);
                            }
                          }
                        },
                );
              },
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: presets.length + 1,
                itemBuilder: (_, index) {
                  final preset = index == 0 ? null : presets[index - 1];
                  final selected = preset == null
                      ? !pinned
                      : pinned && preset.id == current.id;
                  return ListTile(
                    selected: selected,
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    title: Text(preset?.name ?? '跟随全局默认'),
                    subtitle: preset == null
                        ? Text(state.globalPreset.name)
                        : null,
                    onTap: () => Navigator.pop(sheet, (
                      id: preset?.id,
                      action: 'select',
                    )),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  switch (action.action) {
    case 'edit':
      await _edit(context, current, fromChat: true, draftText: draftText);
    case 'preview':
      await showPresetPreview(
        context,
        current,
        draftText: draftText,
        allowJump: false,
      );
    case 'select':
      try {
        await state.setSessionPreset(action.id);
        if (context.mounted) {
          showLunaSnack(context, '聊天预设：${state.activePreset.name}');
        }
      } on FileSystemException {
        if (context.mounted) showLunaSnack(context, '无法保存聊天预设', isError: true);
      }
  }
}

enum _Action { activate, copy, export, delete }

class PresetsScreen extends StatelessWidget {
  const PresetsScreen({super.key});

  ChatCompletionPreset _copy(ChatCompletionPreset source, String name) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return source.copyWith(
      id: 'preset_${const Uuid().v4()}',
      name: name,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> _import(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (result == null) return;
      final file = result.files.single;
      final bytes =
          file.bytes ??
          (file.path == null ? null : await File(file.path!).readAsBytes());
      if (bytes == null || bytes.isEmpty) throw const FormatException();
      if (!context.mounted) return;
      final preset = await context.read<AppState>().importPresetJson(
        utf8.decode(bytes),
        name: file.name.replaceFirst(
          RegExp(r'\.json$', caseSensitive: false),
          '',
        ),
      );
      if (context.mounted) showLunaSnack(context, '已导入「${preset.name}」');
    } on FormatException {
      if (context.mounted) {
        showLunaSnack(context, '请选择有效的对话预设 JSON 文件', isError: true);
      }
    } on Exception {
      if (context.mounted) showLunaSnack(context, '导入预设失败', isError: true);
    }
  }

  Future<void> _delete(
    BuildContext context,
    ChatCompletionPreset preset,
  ) async {
    final state = context.read<AppState>();
    final isDefault = preset.id == state.globalPreset.id;
    final count = state.presetUsageCount(preset.id);
    String? replacement;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('删除预设？'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('「${preset.name}」将永久删除。'),
              if (count > 0) Text('$count 个聊天将跟随全局默认。'),
              if (isDefault)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '新的默认预设'),
                  items: [
                    for (final item in state.presets)
                      if (item.id != preset.id)
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            item.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                  ],
                  onChanged: (id) => update(() => replacement = id),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: isDefault && replacement == null
                  ? null
                  : () => Navigator.pop(dialog, true),
              child: const Text('删除'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await state.deletePreset(preset.id, replacementId: replacement);
    }
  }

  Future<void> _perform(
    BuildContext context,
    _Action action,
    ChatCompletionPreset preset,
  ) async {
    final state = context.read<AppState>();
    try {
      switch (action) {
        case _Action.activate:
          await state.setActivePreset(preset.id);
        case _Action.copy:
          await state.savePreset(_copy(preset, '${preset.name} (副本)'));
        case _Action.export:
          await shareTextAsFile(
            filename: '${preset.name}.json',
            content: state.exportPresetJson(preset),
            mimeType: 'application/json',
          );
        case _Action.delete:
          await _delete(context, preset);
      }
    } on Exception {
      if (context.mounted) showLunaSnack(context, '预设操作失败', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final presets = state.presets;
    final defaultId = state.globalPreset.id;
    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: const Text('对话预设'),
        actions: [
          IconButton(
            tooltip: '导入酒馆预设 JSON',
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => _import(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('新建预设'),
        onPressed: () =>
            _edit(context, _copy(defaultChatPreset, '新预设'), isNew: true),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        itemCount: presets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final preset = presets[index];
          final active = preset.id == defaultId;
          final enabled = preset.promptOrder.where((o) => o.enabled).length;
          return LunaGlassCard(
            themePack: theme,
            borderColor: active ? theme.accent : null,
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        preset.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    PopupMenuButton<_Action>(
                      tooltip: '预设操作',
                      onSelected: (action) => _perform(context, action, preset),
                      itemBuilder: (_) => [
                        if (!active)
                          const PopupMenuItem(
                            value: _Action.activate,
                            child: Text('设为全局默认'),
                          ),
                        const PopupMenuItem(
                          value: _Action.copy,
                          child: Text('复制'),
                        ),
                        const PopupMenuItem(
                          value: _Action.export,
                          child: Text('导出 JSON'),
                        ),
                        if (presets.length > 1)
                          const PopupMenuItem(
                            value: _Action.delete,
                            child: Text('删除'),
                          ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '已启用 $enabled / ${preset.promptOrder.length} 块 · 正则 ${preset.regexScripts.length} 条 · 上下文 ${preset.maxContext}',
                  style: TextStyle(color: theme.textSecondary, fontSize: 13),
                ),
                Row(
                  children: [
                    if (active)
                      Flexible(
                        child: LunaBadge(
                          label: '全局默认',
                          color: theme.accent,
                          icon: Icons.check,
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          showPresetPreview(context, preset, allowJump: false),
                      child: const Text('预览'),
                    ),
                    TextButton(
                      onPressed: () => _edit(context, preset),
                      child: const Text('编辑'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
