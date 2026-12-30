import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import 'luna_glass_ui.dart';

/// Whether forbid_overrides may be edited for this prompt identifier.
/// Only the built-in main and jailbreak prompts can forbid card overrides.
bool isOverridablePrompt(String identifier) =>
    identifier == 'main' || identifier == 'jailbreak';

/// Edits a non-marker prompt block and returns the updated item.
/// The result is built with copyWith so unknown/extra fields survive.
Future<PromptItem?> showPromptItemEditorDialog(
  BuildContext context, {
  required PromptItem item,
  required ThemePack themePack,
  bool isNew = false,
}) async {
  var name = item.name;
  var content = item.content;
  var depth = (item.injectionDepth ?? 4).toString();
  var role = item.role;
  var position = item.injectionPosition == 1 ? 1 : 0;
  var forbidOverrides = item.forbidOverrides ?? false;
  final canForbid = isOverridablePrompt(item.identifier);

  return showDialog<PromptItem>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: themePack.bgSurface,
            title: Text(
              isNew ? '新增提示词块' : '编辑提示词块',
              style: TextStyle(
                color: themePack.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: name,
                    onChanged: (value) => name = value,
                    style: TextStyle(
                      color: themePack.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: lunaInputDecoration(themePack, labelText: '名称'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    dropdownColor: themePack.bgSurface,
                    style: TextStyle(
                      color: themePack.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: lunaInputDecoration(
                      themePack,
                      labelText: '角色',
                      dense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'system', child: Text('system')),
                      DropdownMenuItem(value: 'user', child: Text('user')),
                      DropdownMenuItem(
                        value: 'assistant',
                        child: Text('assistant'),
                      ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => role = v ?? 'system'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    initialValue: position,
                    dropdownColor: themePack.bgSurface,
                    style: TextStyle(
                      color: themePack.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: lunaInputDecoration(
                      themePack,
                      labelText: '位置',
                      dense: true,
                      helperText: '相对：按编排顺序；聊天中：按深度',
                    ),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('相对')),
                      DropdownMenuItem(value: 1, child: Text('聊天中')),
                    ],
                    onChanged: (v) => setDialogState(() => position = v ?? 0),
                  ),
                  if (position == 1) ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const ValueKey('depth'),
                      initialValue: depth,
                      onChanged: (value) => depth = value,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        color: themePack.textPrimary,
                        fontSize: 13,
                      ),
                      decoration: lunaInputDecoration(
                        themePack,
                        labelText: '深度',
                        dense: true,
                        helperText: '0 为最后一条消息之后，1 为其之前',
                      ),
                    ),
                  ],
                  if (canForbid) ...[
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '禁止覆盖',
                        style: TextStyle(
                          color: themePack.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '即使选择覆盖，此提示词也不能被角色卡覆盖。',
                        style: TextStyle(
                          color: themePack.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      value: forbidOverrides,
                      activeThumbColor: themePack.accent,
                      onChanged: (v) =>
                          setDialogState(() => forbidOverrides = v),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const ValueKey('content'),
                    initialValue: content,
                    onChanged: (value) => content = value,
                    maxLines: 8,
                    minLines: 4,
                    style: TextStyle(
                      color: themePack.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: lunaInputDecoration(
                      themePack,
                      labelText: '提示词内容',
                      helperText: '要发送的提示词，支持 {{char}} / {{user}} 宏',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  '取消',
                  style: TextStyle(color: themePack.textSecondary),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themePack.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.of(ctx).pop(
                    item.copyWith(
                      name: name.trim().isEmpty ? item.name : name.trim(),
                      role: role,
                      content: content,
                      injectionPosition: position,
                      injectionDepth: position == 1
                          ? (int.tryParse(depth.trim()) ?? 4).clamp(
                              0,
                              2147483647,
                            )
                          : item.injectionDepth,
                      forbidOverrides: canForbid
                          ? forbidOverrides
                          : item.forbidOverrides,
                    ),
                  );
                },
                child: const Text('保存'),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Read-only info for a built-in marker prompt.
Future<void> showMarkerInfoDialog(
  BuildContext context, {
  required PromptItem item,
  required ThemePack themePack,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: themePack.bgSurface,
      title: Text(
        item.name,
        style: TextStyle(
          color: themePack.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(themePack, '标识', item.identifier),
          const SizedBox(height: 6),
          _infoRow(themePack, '角色', item.role),
          if (item.injectionPosition == 1) ...[
            const SizedBox(height: 6),
            _infoRow(themePack, '位置', '聊天中 @ 深度 ${item.injectionDepth ?? 4}'),
          ],
          const SizedBox(height: 12),
          Text(
            '此提示词的内容从系统数据生成，无法在此编辑。',
            style: TextStyle(color: themePack.textSecondary, fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('关闭', style: TextStyle(color: themePack.textPrimary)),
        ),
      ],
    ),
  );
}

Widget _infoRow(ThemePack themePack, String label, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 48,
        child: Text(
          label,
          style: TextStyle(color: themePack.textSecondary, fontSize: 12),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: themePack.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

/// Asks for a 1-based ordinal and returns the 0-based index, or null.
Future<int?> showJumpToOrdinalDialog(
  BuildContext context, {
  required ThemePack themePack,
  required int count,
}) async {
  var ordinal = '';
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: themePack.bgSurface,
      title: Text(
        '跳到序号',
        style: TextStyle(
          color: themePack.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: TextFormField(
        onChanged: (value) => ordinal = value,
        autofocus: true,
        keyboardType: TextInputType.number,
        style: TextStyle(color: themePack.textPrimary, fontSize: 13),
        decoration: lunaInputDecoration(
          themePack,
          labelText: '序号',
          helperText: '1 - $count',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('取消', style: TextStyle(color: themePack.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: themePack.accent,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final n = int.tryParse(ordinal.trim()) ?? 1;
            Navigator.of(ctx).pop(n.clamp(1, count) - 1);
          },
          child: const Text('跳转'),
        ),
      ],
    ),
  );
}

/// Permanent deletion confirmation for a prompt block.
Future<bool> confirmDeletePromptBlock(
  BuildContext context, {
  required PromptItem item,
  required ThemePack themePack,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: themePack.bgSurface,
      title: Text(
        '永久删除提示词块',
        style: TextStyle(
          color: themePack.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        '删除「${item.name}」？该操作不可撤销。',
        style: TextStyle(color: themePack.textSecondary, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('取消', style: TextStyle(color: themePack.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('删除'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
