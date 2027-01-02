import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/brand.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// World Info / Lorebook management center with SillyTavern JSON import/export
/// and complete entry editor (keys, secondary keys, selective logic, constant blue-light, recursion).
class WorldInfoScreen extends StatelessWidget {
  const WorldInfoScreen({super.key});

  Future<void> _importWorldBook(BuildContext context) async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final file = res.files.first;
      final bytes =
          file.bytes ??
          (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) return;

      final rawJson = utf8.decode(bytes, allowMalformed: true);
      final nameHint = file.name.replaceAll(
        RegExp(r'\.json$', caseSensitive: false),
        '',
      );
      if (!context.mounted) return;
      final book = await context.read<AppState>().importWorldInfoJson(
        rawJson,
        name: nameHint,
      );
      if (context.mounted) {
        showLunaSnack(
          context,
          '已导入世界书「${book.name}」（${book.entries.length} 条目）',
        );
      }
    } catch (e) {
      if (context.mounted) showLunaSnack(context, '导入世界书失败: $e', isError: true);
    }
  }

  Future<void> _createNewBook(BuildContext context) async {
    final theme = context.read<AppState>().activeTheme;
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final scanCtrl = TextEditingController(text: '6');
    final budgetCtrl = TextEditingController(text: '1200');
    var recursive = true;

    final created = await showDialog<WorldInfoBook>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.bgSurface,
              title: Text(
                '新建世界书',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      style: TextStyle(color: theme.textPrimary),
                      decoration: lunaInputDecoration(
                        theme,
                        labelText: '世界书名称 *',
                        hintText: '例如：赛博新港设定集',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      style: TextStyle(color: theme.textPrimary),
                      decoration: lunaInputDecoration(theme, labelText: '简介说明'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: scanCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: theme.textPrimary),
                            decoration: lunaInputDecoration(
                              theme,
                              labelText: '扫描深度',
                              dense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: budgetCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: theme.textPrimary),
                            decoration: lunaInputDecoration(
                              theme,
                              labelText: 'Token 预算',
                              dense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '允许递归触发',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      value: recursive,
                      onChanged: (v) => setDialogState(() => recursive = v),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final now = DateTime.now().millisecondsSinceEpoch;
                    Navigator.of(ctx).pop(
                      WorldInfoBook(
                        id: 'wb_${const Uuid().v4()}',
                        name: name,
                        description: descCtrl.text.trim(),
                        scanDepth: int.tryParse(scanCtrl.text.trim()) ?? 6,
                        tokenBudget:
                            int.tryParse(budgetCtrl.text.trim()) ?? 1200,
                        recursiveScanning: recursive,
                        entries: const [],
                        createdAt: now,
                        updatedAt: now,
                      ),
                    );
                  },
                  child: const Text('创建'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    descCtrl.dispose();
    scanCtrl.dispose();
    budgetCtrl.dispose();

    if (created != null && context.mounted) {
      await context.read<AppState>().saveWorldBook(created);
      if (context.mounted) showLunaSnack(context, '已创建世界书「${created.name}」');
    }
  }

  Future<void> _exportBook(BuildContext context, WorldInfoBook book) async {
    try {
      final jsonStr = context.read<AppState>().exportWorldInfoJson(book);
      await shareTextAsFile(
        filename: '${book.name}_world_info.json',
        content: jsonStr,
        subject: '${AppBrand.displayName} 世界书: ${book.name}',
        mimeType: 'application/json',
      );
    } catch (e) {
      if (context.mounted) showLunaSnack(context, '导出失败: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final books = state.worldBooks;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '世界书中心 (Lorebook)',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: '导入酒馆世界书 JSON',
            onPressed: () => _importWorldBook(context),
            icon: Icon(Icons.upload_file_rounded, color: theme.accentSecondary),
          ),
          IconButton(
            tooltip: '新建世界书',
            onPressed: () => _createNewBook(context),
            icon: Icon(Icons.add_circle_outline_rounded, color: theme.accent),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importWorldBook(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.accentSecondary,
                    side: BorderSide(
                      color: theme.accentSecondary.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.file_upload_outlined, size: 18),
                  label: const Text('导入酒馆 JSON'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _createNewBook(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('新建世界书'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            borderColor: const Color(0xFF10B981).withValues(alpha: 0.35),
            child: Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF10B981),
                title: Row(
                  children: [
                    const Icon(
                      Icons.savings_outlined,
                      color: Color(0xFF10B981),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '前缀缓存友好模式（省输入费）',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '蓝灯常驻词条留在系统开头保缓存，绿灯动态触发词条自动改道插入对话尾部（深度 2），大幅提升大模型 Prompt Prefix Cache 命中率。',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.textSecondary,
                    height: 1.4,
                  ),
                ),
                value: state.worldInfoPrefixCacheFriendly,
                onChanged: (v) => state.setWorldInfoPrefixCacheFriendly(v),
              ),
            ),
          ),
          const SizedBox(height: 14),
          LunaSectionHeader(
            title: '全部世界书 (${books.length})',
            subtitle: '支持蓝灯常驻、绿灯关键词、次级逻辑、递归扫描与粘滞/冷却/延迟时序',
            themePack: theme,
          ),
          const SizedBox(height: 12),
          if (books.isEmpty)
            LunaGlassCard(
              themePack: theme,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    '暂无世界书，点击上方「导入酒馆 JSON」或「新建世界书」开始配置。',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            ...books.map((book) {
              final globalActive = book.extensions['globalActive'] == true;
              final linkedChars = state.characters
                  .where((c) => c.worldBookIds.contains(book.id))
                  .length;
              return LunaGlassCard(
                themePack: theme,
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _WorldBookDetailScreen(bookId: book.id),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: theme.accent.withValues(alpha: 0.16),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: theme.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                              if (book.description.isNotEmpty)
                                Text(
                                  book.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Switch(
                          value: globalActive,
                          activeThumbColor: theme.accent,
                          onChanged: (v) async {
                            final nextExt = Map<String, dynamic>.from(
                              book.extensions,
                            );
                            nextExt['globalActive'] = v;
                            await state.saveWorldBook(
                              book.copyWith(extensions: nextExt),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        LunaBadge(
                          label: '${book.entries.length} 条目',
                          color: theme.accent,
                        ),
                        LunaBadge(
                          label: '深度 ${book.scanDepth}',
                          color: theme.accentSecondary,
                        ),
                        LunaBadge(
                          label: '预算 ${book.tokenBudget} tok',
                          color: const Color(0xFFF59E0B),
                        ),
                        if (globalActive)
                          const LunaBadge(
                            label: '全局启用',
                            color: Color(0xFF10B981),
                          ),
                        if (linkedChars > 0)
                          LunaBadge(
                            label: '已绑 $linkedChars 角色',
                            color: const Color(0xFFEC4899),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _exportBook(context, book),
                          icon: Icon(
                            Icons.share_outlined,
                            size: 15,
                            color: theme.accentSecondary,
                          ),
                          label: Text(
                            '导出 JSON',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.accentSecondary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    _WorldBookDetailScreen(bookId: book.id),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.edit_note_rounded,
                            size: 16,
                            color: theme.accent,
                          ),
                          label: Text(
                            '编辑条目',
                            style: TextStyle(fontSize: 12, color: theme.accent),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _WorldBookDetailScreen extends StatelessWidget {
  final String bookId;

  const _WorldBookDetailScreen({required this.bookId});

  Future<void> _openEntryEditor(
    BuildContext context,
    WorldInfoBook book, {
    WorldInfoEntry? entry,
  }) async {
    final result = await Navigator.of(context).push<WorldInfoEntry>(
      MaterialPageRoute<WorldInfoEntry>(
        builder: (_) => _WorldInfoEntryEditorScreen(
          initial:
              entry ??
              WorldInfoEntry(
                id: 'wi_${const Uuid().v4()}',
                uid: book.entries.length,
                keys: const [],
                content: '',
              ),
          isNew: entry == null,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    final nextEntries = List<WorldInfoEntry>.from(book.entries);
    final idx = nextEntries.indexWhere((e) => e.id == result.id);
    if (idx >= 0) {
      nextEntries[idx] = result;
    } else {
      nextEntries.add(result);
    }
    await context.read<AppState>().saveWorldBook(
      book.copyWith(entries: nextEntries),
    );
    if (context.mounted) {
      showLunaSnack(
        context,
        '已保存条目「${result.comment.isEmpty ? '未命名条目' : result.comment}」',
      );
    }
  }

  Future<void> _confirmDeleteBook(
    BuildContext context,
    WorldInfoBook book,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除世界书'),
        content: Text('确定删除「${book.name}」及其全部 ${book.entries.length} 个条目吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AppState>().deleteWorldBook(book.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final book = state.worldBooks.where((b) => b.id == bookId).firstOrNull;
    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('世界书')),
        body: const Center(child: Text('该世界书不存在或已被删除')),
      );
    }

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          book.name,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: '复制酒馆 JSON',
            onPressed: () async {
              final raw = state.exportWorldInfoJson(book);
              await Clipboard.setData(ClipboardData(text: raw));
              if (context.mounted) showLunaSnack(context, '已复制世界书 JSON 到剪贴板');
            },
            icon: Icon(
              Icons.copy_rounded,
              color: theme.textSecondary,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: '分享导出 JSON',
            onPressed: () async {
              final raw = state.exportWorldInfoJson(book);
              await shareTextAsFile(
                filename: '${book.name}_world_info.json',
                content: raw,
                mimeType: 'application/json',
              );
            },
            icon: Icon(
              Icons.share_rounded,
              color: theme.accentSecondary,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: '删除世界书',
            onPressed: () => _confirmDeleteBook(context, book),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFEF4444),
              size: 20,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.accent,
        foregroundColor: Colors.white,
        onPressed: () => _openEntryEditor(context, book),
        icon: const Icon(Icons.add_rounded),
        label: const Text('新增条目'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (book.description.isNotEmpty) ...[
                  Text(
                    book.description,
                    style: TextStyle(fontSize: 13, color: theme.textPrimary),
                  ),
                  const SizedBox(height: 10),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    LunaBadge(
                      label: '扫描深度 ${book.scanDepth}',
                      color: theme.accentSecondary,
                    ),
                    LunaBadge(
                      label: '预算 ${book.tokenBudget} tok',
                      color: const Color(0xFFF59E0B),
                    ),
                    LunaBadge(
                      label: book.recursiveScanning ? '递归扫描已开' : '递归扫描关闭',
                      color: book.recursiveScanning
                          ? const Color(0xFF10B981)
                          : theme.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '词条列表 (${book.entries.length})',
            subtitle: '蓝灯 = 始终注入 · 绿灯 = 关键词命中注入',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          if (book.entries.isEmpty)
            LunaGlassCard(
              themePack: theme,
              onTap: () => _openEntryEditor(context, book),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    '暂无条目，点击右下角「新增条目」添加世界观设定',
                    style: TextStyle(color: theme.textSecondary),
                  ),
                ),
              ),
            )
          else
            ...book.entries.map((entry) {
              final lampColor = !entry.enabled
                  ? theme.textSecondary
                  : (entry.constant
                        ? const Color(0xFF38BDF8)
                        : const Color(0xFF10B981));
              return LunaGlassCard(
                themePack: theme,
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () => _openEntryEditor(context, book, entry: entry),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: lampColor,
                            boxShadow: [
                              BoxShadow(
                                color: lampColor.withValues(alpha: 0.6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.comment.isNotEmpty
                                ? entry.comment
                                : (entry.keys.isNotEmpty
                                      ? entry.keys.join(', ')
                                      : '未命名条目'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                        Switch(
                          value: entry.enabled,
                          activeThumbColor: theme.accent,
                          onChanged: (val) async {
                            final next = book.entries
                                .map(
                                  (e) => e.id == entry.id
                                      ? e.copyWith(enabled: val)
                                      : e,
                                )
                                .toList();
                            await state.saveWorldBook(
                              book.copyWith(entries: next),
                            );
                          },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            final next = book.entries
                                .where((e) => e.id != entry.id)
                                .toList();
                            await state.saveWorldBook(
                              book.copyWith(entries: next),
                            );
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        LunaBadge(
                          label: entry.constant ? '蓝灯常驻' : '关键词触发',
                          color: entry.constant
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF10B981),
                          fontSize: 10,
                        ),
                        LunaBadge(
                          label: _positionLabel(entry.position),
                          color: theme.accent,
                          fontSize: 10,
                        ),
                        LunaBadge(
                          label: 'Order ${entry.order}',
                          color: theme.textSecondary,
                          fontSize: 10,
                        ),
                        if (entry.position == WorldInfoPosition.atDepth)
                          LunaBadge(
                            label: 'Depth ${entry.depth}',
                            color: const Color(0xFFF59E0B),
                            fontSize: 10,
                          ),
                        if ((entry.sticky ?? 0) > 0)
                          LunaBadge(
                            label: '粘滞 ${entry.sticky}轮',
                            color: const Color(0xFF38BDF8),
                            fontSize: 10,
                          ),
                        if ((entry.cooldown ?? 0) > 0)
                          LunaBadge(
                            label: '冷却 ${entry.cooldown}轮',
                            color: const Color(0xFFEC4899),
                            fontSize: 10,
                          ),
                        if ((entry.delay ?? 0) > 0)
                          LunaBadge(
                            label: '延迟 ${entry.delay}轮',
                            color: const Color(0xFFF59E0B),
                            fontSize: 10,
                          ),
                      ],
                    ),
                    if (entry.keys.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '主关键词: ${entry.keys.join(' · ')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.accentSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      entry.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _WorldInfoEntryEditorScreen extends StatefulWidget {
  final WorldInfoEntry initial;
  final bool isNew;

  const _WorldInfoEntryEditorScreen({
    required this.initial,
    required this.isNew,
  });

  @override
  State<_WorldInfoEntryEditorScreen> createState() =>
      _WorldInfoEntryEditorScreenState();
}

class _WorldInfoEntryEditorScreenState
    extends State<_WorldInfoEntryEditorScreen> {
  late final TextEditingController _commentCtrl;
  late final TextEditingController _keysCtrl;
  late final TextEditingController _secKeysCtrl;
  late final TextEditingController _contentCtrl;
  late final TextEditingController _orderCtrl;
  late final TextEditingController _depthCtrl;
  late final TextEditingController _stickyCtrl;
  late final TextEditingController _cooldownCtrl;
  late final TextEditingController _delayCtrl;

  late bool _enabled;
  late bool _constant;
  late bool _selective;
  late int _selectiveLogic;
  late WorldInfoPosition _position;
  late String _role;
  late int _probability;
  late bool _caseSensitive;
  late bool _matchWholeWords;
  late bool _preventRecursion;
  late bool _excludeRecursion;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _commentCtrl = TextEditingController(text: e.comment);
    _keysCtrl = TextEditingController(text: e.keys.join(', '));
    _secKeysCtrl = TextEditingController(text: e.secondaryKeys.join(', '));
    _contentCtrl = TextEditingController(text: e.content);
    _orderCtrl = TextEditingController(text: e.order.toString());
    _depthCtrl = TextEditingController(text: e.depth.toString());
    _stickyCtrl = TextEditingController(
      text: (e.sticky ?? 0) > 0 ? '${e.sticky}' : '',
    );
    _cooldownCtrl = TextEditingController(
      text: (e.cooldown ?? 0) > 0 ? '${e.cooldown}' : '',
    );
    _delayCtrl = TextEditingController(
      text: (e.delay ?? 0) > 0 ? '${e.delay}' : '',
    );

    _enabled = e.enabled;
    _constant = e.constant;
    _selective = e.selective;
    _selectiveLogic = e.selectiveLogic;
    _position = e.position;
    _role = e.role;
    _probability = e.probability;
    _caseSensitive = e.caseSensitive ?? false;
    _matchWholeWords = e.matchWholeWords ?? false;
    _preventRecursion = e.preventRecursion ?? false;
    _excludeRecursion = e.excludeRecursion ?? false;
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _keysCtrl.dispose();
    _secKeysCtrl.dispose();
    _contentCtrl.dispose();
    _orderCtrl.dispose();
    _depthCtrl.dispose();
    _stickyCtrl.dispose();
    _cooldownCtrl.dispose();
    _delayCtrl.dispose();
    super.dispose();
  }

  List<String> _splitKeys(String raw) => raw
      .split(RegExp(r'[,，\n]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  void _save() {
    if (_contentCtrl.text.trim().isEmpty) {
      showLunaSnack(context, '请填写条目正文内容', isError: true);
      return;
    }
    int? parsePositive(String raw) {
      final v = int.tryParse(raw.trim());
      return (v != null && v > 0) ? v : null;
    }

    final stickyVal = parsePositive(_stickyCtrl.text);
    final cooldownVal = parsePositive(_cooldownCtrl.text);
    final delayVal = parsePositive(_delayCtrl.text);

    final updated = widget.initial.copyWith(
      comment: _commentCtrl.text.trim(),
      keys: _splitKeys(_keysCtrl.text),
      secondaryKeys: _splitKeys(_secKeysCtrl.text),
      content: _contentCtrl.text.trim(),
      enabled: _enabled,
      constant: _constant,
      selective: _selective,
      selectiveLogic: _selectiveLogic,
      position: _position,
      order: int.tryParse(_orderCtrl.text.trim()) ?? 100,
      depth: int.tryParse(_depthCtrl.text.trim()) ?? 4,
      role: _role,
      probability: _probability,
      caseSensitive: _caseSensitive,
      matchWholeWords: _matchWholeWords,
      preventRecursion: _preventRecursion,
      excludeRecursion: _excludeRecursion,
      sticky: stickyVal,
      clearSticky: stickyVal == null,
      cooldown: cooldownVal,
      clearCooldown: cooldownVal == null,
      delay: delayVal,
      clearDelay: delayVal == null,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppState>().activeTheme;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          widget.isNew ? '新增世界书条目' : '编辑世界书条目',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              '保存',
              style: TextStyle(
                color: theme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _commentCtrl,
                  style: TextStyle(color: theme.textPrimary),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '条目标题 / 备注 (Comment)',
                    hintText: '例如：寒竹峰地理设定',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _keysCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '主关键词 (Primary Keys，逗号分隔)',
                    hintText: '太微剑宗, 寒竹峰, 山门',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _secKeysCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '次关键词 (Secondary Keys，逗号分隔)',
                    hintText: '可选：配合选择性逻辑使用',
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '启用此条目',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _enabled,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _enabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '蓝灯常驻 (Constant)',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '无需关键词匹配，每轮对话自动注入',
                    style: TextStyle(color: theme.textSecondary, fontSize: 11),
                  ),
                  value: _constant,
                  activeThumbColor: const Color(0xFF38BDF8),
                  onChanged: (v) => setState(() => _constant = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '启用次关键词逻辑 (Selective)',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _selective,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _selective = v),
                ),
                if (_selective) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: _selectiveLogic,
                    dropdownColor: theme.bgSurface,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '次关键词逻辑 (Selective Logic)',
                      dense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 0,
                        child: Text('AND ANY（包含任一次关键词）'),
                      ),
                      DropdownMenuItem(
                        value: 1,
                        child: Text('NOT ALL（不同时包含全部）'),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text('NOT ANY（不包含任一次关键词）'),
                      ),
                      DropdownMenuItem(
                        value: 3,
                        child: Text('AND ALL（包含全部次关键词）'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectiveLogic = v ?? 0),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<WorldInfoPosition>(
                  initialValue: _position,
                  dropdownColor: theme.bgSurface,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '插入位置 (Position)',
                    dense: true,
                  ),
                  items: WorldInfoPosition.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(_positionLabel(p)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(
                    () => _position = v ?? WorldInfoPosition.afterChar,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _orderCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '插入顺序 (Order)',
                          dense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _depthCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '深度 (Depth)',
                          dense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _stickyCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '粘滞 (Sticky)',
                          hintText: '0=关闭',
                          dense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _cooldownCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '冷却 (Cooldown)',
                          hintText: '0=关闭',
                          dense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _delayCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '延迟 (Delay)',
                          hintText: '0=关闭',
                          dense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '时序效果（按消息轮数）：粘滞=触发后持续保留；冷却=失效后暂不重触发；延迟=开聊满指定条数才生效。',
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  dropdownColor: theme.bgSurface,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '注入消息角色 (Role)',
                    dense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'system', child: Text('System')),
                    DropdownMenuItem(value: 'user', child: Text('User')),
                    DropdownMenuItem(
                      value: 'assistant',
                      child: Text('Assistant'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _role = v ?? 'system'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '触发概率',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_probability%',
                      style: TextStyle(
                        color: theme.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _probability.toDouble().clamp(0, 100),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  activeColor: theme.accent,
                  onChanged: (v) => setState(() => _probability = v.round()),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '区分大小写 (Case Sensitive)',
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  ),
                  value: _caseSensitive,
                  activeColor: theme.accent,
                  onChanged: (v) => setState(() => _caseSensitive = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '整词匹配 (Match Whole Words)',
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  ),
                  value: _matchWholeWords,
                  activeColor: theme.accent,
                  onChanged: (v) =>
                      setState(() => _matchWholeWords = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '阻止递归扫描 (Prevent Recursion)',
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  ),
                  value: _preventRecursion,
                  activeColor: theme.accent,
                  onChanged: (v) =>
                      setState(() => _preventRecursion = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '不被其他条目递归激活 (Exclude Recursion)',
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  ),
                  value: _excludeRecursion,
                  activeColor: theme.accent,
                  onChanged: (v) =>
                      setState(() => _excludeRecursion = v ?? false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LunaGlassCard(
            themePack: theme,
            child: TextField(
              controller: _contentCtrl,
              maxLines: 8,
              minLines: 4,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 13,
                height: 1.5,
              ),
              decoration: lunaInputDecoration(
                theme,
                labelText: '条目正文内容 (Content) *',
                hintText: '输入需要注入给模型的世界观设定、规则或背景资料...',
              ),
            ),
          ),
          const SizedBox(height: 20),
          LunaGradientButton(
            label: '保存条目',
            icon: Icons.check_rounded,
            themePack: theme,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

String _positionLabel(WorldInfoPosition pos) {
  switch (pos) {
    case WorldInfoPosition.beforeChar:
      return '角色设定之前 (before_char)';
    case WorldInfoPosition.afterChar:
      return '角色设定之后 (after_char)';
    case WorldInfoPosition.beforeAn:
      return '作者注之前 (before_an)';
    case WorldInfoPosition.afterAn:
      return '作者注之后 (after_an)';
    case WorldInfoPosition.atDepth:
      return '指定对话深度 (@D at_depth)';
  }
}
