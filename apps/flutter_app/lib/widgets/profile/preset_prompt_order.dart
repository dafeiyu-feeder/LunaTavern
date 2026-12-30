import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';
import 'preset_prompt_edit.dart';

/// Flat prompt orchestration page: searchable order list with long-press drag
/// reordering, jump-to-ordinal, block add/edit/duplicate/delete, and a tray
/// of blocks currently outside the orchestration.
class PresetPromptOrderPage extends StatefulWidget {
  final ChatCompletionPreset draft;
  final ValueChanged<ChatCompletionPreset> onChanged;

  const PresetPromptOrderPage({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  @override
  State<PresetPromptOrderPage> createState() => PresetPromptOrderPageState();
}

class PresetPromptOrderPageState extends State<PresetPromptOrderPage>
    with AutomaticKeepAliveClientMixin {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _headerKey = GlobalKey();
  Timer? _highlightTimer;
  String _query = '';
  bool _onlyEnabled = false;
  int? _highlightIndex;

  double get _rowExtent =>
      36 + 60 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  ChatCompletionPreset get _draft => widget.draft;

  bool get _filterActive => _query.isNotEmpty || _onlyEnabled;

  void _apply(ChatCompletionPreset value) => widget.onChanged(value);

  void _toggleAt(int index, bool value) {
    final order = List<PromptOrderEntry>.from(_draft.promptOrder);
    order[index] = order[index].copyWith(enabled: value);
    _apply(_draft.copyWith(promptOrder: order));
  }

  /// Reorder with the already-adjusted newIndex from onReorderItem.
  void _reorder(int oldIndex, int newIndex) {
    final order = List<PromptOrderEntry>.from(_draft.promptOrder);
    final moved = order.removeAt(oldIndex);
    order.insert(newIndex.clamp(0, order.length), moved);
    _apply(_draft.copyWith(promptOrder: order));
  }

  /// Removes an entry from the order; the block itself is kept in prompts.
  void _removeFromOrder(int index) {
    final order = List<PromptOrderEntry>.from(_draft.promptOrder)
      ..removeAt(index);
    _apply(_draft.copyWith(promptOrder: order));
  }

  /// Appends a currently-unordered block back to the orchestration.
  void _addBack(PromptItem item) {
    final order = List<PromptOrderEntry>.from(_draft.promptOrder)
      ..add(PromptOrderEntry(identifier: item.identifier, enabled: true));
    _apply(_draft.copyWith(promptOrder: order));
  }

  /// Opens the editor on a fresh block; only a confirmed edit inserts it.
  Future<void> _addBlock() async {
    final item = PromptItem(
      identifier: 'custom_${const Uuid().v4().substring(0, 8)}',
      name: '自定义提示词',
      role: 'system',
      content: '',
    );
    final updated = await showPromptItemEditorDialog(
      context,
      item: item,
      themePack: context.read<AppState>().activeTheme,
      isNew: true,
    );
    if (updated == null || !mounted) return;
    final prompts = List<PromptItem>.from(_draft.prompts)..add(updated);
    final order = List<PromptOrderEntry>.from(_draft.promptOrder)
      ..add(PromptOrderEntry(identifier: updated.identifier, enabled: true));
    _apply(_draft.copyWith(prompts: prompts, promptOrder: order));
  }

  Future<void> _editPrompt(PromptItem item) async {
    final updated = await showPromptItemEditorDialog(
      context,
      item: item,
      themePack: context.read<AppState>().activeTheme,
    );
    if (updated == null || !mounted) return;
    final prompts = List<PromptItem>.from(_draft.prompts);
    final idx = prompts.indexWhere((p) => p.identifier == updated.identifier);
    if (idx >= 0) {
      prompts[idx] = updated;
    } else {
      prompts.add(updated);
    }
    _apply(_draft.copyWith(prompts: prompts));
  }

  Future<void> _duplicateAt(int orderIndex) async {
    final entry = _draft.promptOrder[orderIndex];
    final item = _promptOf(entry.identifier);
    if (item == null || item.marker == true) return;
    final copy = item.copyWith(
      identifier: '${item.identifier}_${const Uuid().v4().substring(0, 6)}',
      name: '${item.name} (副本)',
    );
    final prompts = List<PromptItem>.from(_draft.prompts);
    final promptIdx = prompts.indexWhere(
      (p) => p.identifier == item.identifier,
    );
    prompts.insert(promptIdx + 1, copy);
    final order = List<PromptOrderEntry>.from(_draft.promptOrder)
      ..insert(
        orderIndex + 1,
        PromptOrderEntry(identifier: copy.identifier, enabled: true),
      );
    _apply(_draft.copyWith(prompts: prompts, promptOrder: order));
  }

  /// Permanently deletes a block: it leaves prompts and the global order.
  /// Built-in markers and blocks referenced by other prompt-order groups are
  /// never deleted.
  Future<void> _deleteBlock(PromptItem item) async {
    if (item.marker == true || _draft.referencedByOtherOrder(item.identifier)) {
      return;
    }
    final confirmed = await confirmDeletePromptBlock(
      context,
      item: item,
      themePack: context.read<AppState>().activeTheme,
    );
    if (!confirmed || !mounted) return;
    final prompts = _draft.prompts
        .where((p) => p.identifier != item.identifier)
        .toList();
    final order = _draft.promptOrder
        .where((e) => e.identifier != item.identifier)
        .toList();
    _apply(_draft.copyWith(prompts: prompts, promptOrder: order));
  }

  Future<void> _jumpToOrdinal() async {
    final count = _draft.promptOrder.length;
    if (count == 0) return;
    final index = await showJumpToOrdinalDialog(
      context,
      themePack: context.read<AppState>().activeTheme,
      count: count,
    );
    if (index == null || !mounted) return;
    _focusIndex(index);
  }

  void focusPrompt(String identifier) {
    final index = _draft.promptOrder.indexWhere(
      (e) => e.identifier == identifier,
    );
    if (index >= 0) _focusIndex(index);
  }

  void _focusIndex(int index) {
    _highlightTimer?.cancel();
    setState(() {
      _query = '';
      _searchCtrl.clear();
      _onlyEnabled = false;
      _highlightIndex = index;
    });
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlightIndex = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollCtrl.hasClients) return;
      final position = _scrollCtrl.position;
      final header = _headerKey.currentContext?.size?.height ?? 0;
      final offset =
          header +
          index * _rowExtent -
          (position.viewportDimension - _rowExtent) / 3;
      _scrollCtrl.jumpTo(offset.clamp(0.0, position.maxScrollExtent));
    });
  }

  PromptItem? _promptOf(String identifier) {
    for (final p in _draft.prompts) {
      if (p.identifier == identifier) return p;
    }
    return null;
  }

  bool _matchesQuery(String name, String identifier, String content) {
    final q = _query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        identifier.toLowerCase().contains(q) ||
        content.toLowerCase().contains(q);
  }

  /// Whether an order entry passes the search and enabled-only filters.
  bool _entryVisible(PromptOrderEntry entry, PromptItem? item) {
    if (_onlyEnabled && !entry.enabled) return false;
    if (_query.isEmpty) return true;
    return _matchesQuery(
      item?.name ?? '',
      entry.identifier,
      item?.content ?? '',
    );
  }

  /// Whether an unordered block passes the search filter. The enabled-only
  /// filter hides the tray entirely.
  bool _blockVisible(PromptItem item) =>
      _query.isEmpty || _matchesQuery(item.name, item.identifier, item.content);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = context.watch<AppState>().activeTheme;
    final promptById = <String, PromptItem>{
      for (final p in _draft.prompts) p.identifier: p,
    };

    final searchCard = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: LunaGlassCard(
        themePack: theme,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      dense: true,
                      hintText: '搜索名称 / 正文 / 标识',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: theme.textSecondary,
                      ),
                    ),
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('仅启用', style: TextStyle(fontSize: 12)),
                  labelStyle: TextStyle(
                    color: _onlyEnabled
                        ? theme.textPrimary
                        : theme.textSecondary,
                  ),
                  selected: _onlyEnabled,
                  selectedColor: theme.accent.withValues(alpha: 0.28),
                  checkmarkColor: theme.accent,
                  backgroundColor: theme.textSecondary.withValues(alpha: 0.10),
                  onSelected: (v) => setState(() => _onlyEnabled = v),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: '跳到序号',
                  onPressed: _draft.promptOrder.isEmpty ? null : _jumpToOrdinal,
                  icon: Icon(
                    Icons.format_list_numbered_rounded,
                    size: 20,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
            if (_filterActive)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.block_rounded,
                      size: 12,
                      color: theme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '筛选中：拖拽排序已禁用',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    final orderHeader = Column(
      key: _headerKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LunaSectionHeader(
          title: '编排顺序 (${_draft.promptOrder.length})',
          subtitle: _filterActive ? null : '长按拖动排序',
          themePack: theme,
          trailing: TextButton.icon(
            onPressed: _addBlock,
            icon: Icon(Icons.add_rounded, size: 16, color: theme.accent),
            label: Text(
              '新增块',
              style: TextStyle(color: theme.accent, fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );

    Widget list;
    if (_filterActive) {
      // Filtered view: a plain ListView, drag reorder disabled.
      final children = <Widget>[orderHeader];
      for (var i = 0; i < _draft.promptOrder.length; i++) {
        final entry = _draft.promptOrder[i];
        final item = promptById[entry.identifier];
        if (_entryVisible(entry, item)) {
          children.add(_orderRow(theme, i, entry, item));
        }
      }
      if (!_onlyEnabled) {
        children.add(_unorderedSection(theme));
      }
      list = ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: children,
      );
    } else {
      final rowKeys = _draft.orderKeys;
      list = ReorderableListView.builder(
        scrollController: _scrollCtrl,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        header: orderHeader,
        footer: _unorderedSection(theme),
        itemCount: _draft.promptOrder.length,
        itemExtent: _rowExtent,
        onReorderItem: _reorder,
        itemBuilder: (context, i) {
          final entry = _draft.promptOrder[i];
          return Container(
            key: ValueKey(rowKeys[i]),
            child: _orderRow(theme, i, entry, promptById[entry.identifier]),
          );
        },
      );
    }

    return Column(
      children: [
        searchCard,
        Expanded(child: list),
      ],
    );
  }

  Widget _unorderedSection(ThemePack theme) {
    final orderedIds = _draft.promptOrder.map((e) => e.identifier).toSet();
    final unordered = _draft.prompts
        .where((p) => !orderedIds.contains(p.identifier) && _blockVisible(p))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        LunaSectionHeader(
          title: '未编排块 (${unordered.length})',
          subtitle: '加回编排后生效',
          themePack: theme,
        ),
        const SizedBox(height: 8),
        if (unordered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '暂无未编排块',
              style: TextStyle(fontSize: 12, color: theme.textSecondary),
            ),
          )
        else
          ...unordered.map((item) => _unorderedRow(theme, item)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _orderRow(
    ThemePack theme,
    int index,
    PromptOrderEntry entry,
    PromptItem? item,
  ) {
    final isMarker = item?.marker == true;
    final highlighted = _highlightIndex == index;
    final canDelete =
        item != null &&
        !isMarker &&
        !_draft.referencedByOtherOrder(item.identifier);

    return LunaGlassCard(
      themePack: theme,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderColor: highlighted
          ? theme.accent
          : (entry.enabled
                ? null
                : theme.textSecondary.withValues(alpha: 0.18)),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _blockBody(theme, item, entry.identifier, entry.enabled),
          ),
          PopupMenuButton<String>(
            tooltip: '块操作',
            color: theme.bgSurface,
            icon: Icon(
              Icons.more_vert_rounded,
              size: 20,
              color: theme.textSecondary,
            ),
            itemBuilder: (context) => [
              if (item != null && !isMarker)
                _menuItem(
                  'edit',
                  Icons.edit_rounded,
                  '编辑',
                  const Color(0xFF94A3B8),
                ),
              if (item != null && !isMarker)
                _menuItem(
                  'copy',
                  Icons.content_copy_rounded,
                  '复制块',
                  const Color(0xFF94A3B8),
                ),
              _menuItem(
                'remove',
                Icons.playlist_remove_rounded,
                '移出编排',
                const Color(0xFF94A3B8),
              ),
              if (canDelete)
                _menuItem(
                  'delete',
                  Icons.delete_outline_rounded,
                  '永久删除',
                  const Color(0xFFEF4444),
                ),
            ],
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  if (item != null) _editPrompt(item);
                  break;
                case 'copy':
                  _duplicateAt(index);
                  break;
                case 'remove':
                  _removeFromOrder(index);
                  break;
                case 'delete':
                  if (item != null) _deleteBlock(item);
                  break;
              }
            },
          ),
          Switch(
            value: entry.enabled,
            activeThumbColor: theme.accent,
            onChanged: (v) => _toggleAt(index, v),
          ),
        ],
      ),
    );
  }

  Widget _unorderedRow(ThemePack theme, PromptItem item) {
    final isMarker = item.marker == true;
    final canDelete =
        !isMarker && !_draft.referencedByOtherOrder(item.identifier);

    return LunaGlassCard(
      themePack: theme,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _blockBody(theme, item, item.identifier, true)),
          if (!isMarker)
            IconButton(
              tooltip: '编辑',
              onPressed: () => _editPrompt(item),
              icon: Icon(
                Icons.edit_rounded,
                size: 18,
                color: theme.textSecondary,
              ),
            ),
          IconButton(
            tooltip: '加回编排',
            onPressed: () => _addBack(item),
            icon: Icon(
              Icons.playlist_add_rounded,
              size: 20,
              color: theme.accent,
            ),
          ),
          if (canDelete)
            IconButton(
              tooltip: '永久删除',
              onPressed: () => _deleteBlock(item),
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: Color(0xFFEF4444),
              ),
            ),
        ],
      ),
    );
  }

  /// Tap target + name, role/position badges and content preview of a block.
  Widget _blockBody(
    ThemePack theme,
    PromptItem? item,
    String identifier,
    bool enabled,
  ) {
    final isMarker = item?.marker == true;
    return InkWell(
      onTap: item == null
          ? null
          : () => isMarker
                ? showMarkerInfoDialog(
                    context,
                    item: item,
                    themePack: context.read<AppState>().activeTheme,
                  )
                : _editPrompt(item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item?.name ?? identifier,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: enabled ? theme.textPrimary : theme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              isMarker ? '插槽' : (item?.role ?? 'system'),
              if (item?.injectionPosition == 1)
                '深度 ${item?.injectionDepth ?? 4}',
              if (item?.forbidOverrides == true) '禁止覆盖',
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: _roleColor(theme, item?.role),
            ),
          ),
          if (item != null && !isMarker && item.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                item.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: theme.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label,
    Color color,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }

  Color _roleColor(ThemePack theme, String? role) {
    switch (role) {
      case 'user':
        return theme.accentSecondary;
      case 'assistant':
        return const Color(0xFF10B981);
      case 'system':
      default:
        return theme.accent;
    }
  }
}
