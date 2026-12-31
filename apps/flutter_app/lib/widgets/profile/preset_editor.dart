import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';
import 'preset_parameters.dart';
import 'preset_preview.dart';
import 'preset_prompt_order.dart';

/// Full Luna-themed Chat Completion preset editor.
///
/// The first tab edits the prompt orchestration, the second the sampling
/// parameters, and the third controls embedded scripts. All edits stay in a local
/// draft until an explicit save or save-as-copy; leaving with unsaved changes
/// asks for confirmation first. A preset created with [isNew] only lands in
/// the repository on save, and a save-as-copy from inside a chat binds that
/// chat to the copy (a plain save never changes what a chat follows).
class PresetEditorScreen extends StatefulWidget {
  final ChatCompletionPreset preset;
  final bool fromChat;
  final String draftText;
  final bool isNew;

  const PresetEditorScreen({
    super.key,
    required this.preset,
    this.fromChat = false,
    this.draftText = '',
    this.isNew = false,
  });

  @override
  State<PresetEditorScreen> createState() => _PresetEditorScreenState();
}

class _PresetEditorScreenState extends State<PresetEditorScreen>
    with SingleTickerProviderStateMixin {
  late ChatCompletionPreset _draft;
  late final TabController _tabController;
  late final TextEditingController _nameCtrl;
  final GlobalKey<PresetPromptOrderPageState> _orderPageKey = GlobalKey();
  bool _dirty = false;
  bool _isNew = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.preset;
    // A brand-new preset has never been persisted, so it counts as unsaved.
    _dirty = widget.isNew;
    _isNew = widget.isNew;
    _nameCtrl = TextEditingController(text: widget.preset.name)
      ..addListener(_onNameChanged);
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  /// The name field edits the draft lazily; it only flags the editor dirty.
  void _onNameChanged() {
    if (_dirty) return;
    if (_nameCtrl.text.trim() != _draft.name) setState(() => _dirty = true);
  }

  /// Applies a draft change and marks the editor dirty.
  void _apply(ChatCompletionPreset value) {
    setState(() {
      _draft = value;
      _dirty = true;
    });
  }

  String get _nextName {
    final trimmed = _nameCtrl.text.trim();
    return trimmed.isEmpty ? _draft.name : trimmed;
  }

  Future<void> _save({bool asCopy = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final state = context.read<AppState>();
      final now = DateTime.now().millisecondsSinceEpoch;
      var target = _draft.copyWith(name: _nextName);
      if (asCopy) {
        target = target.copyWith(
          id: 'preset_${const Uuid().v4()}',
          name: '${target.name} (副本)',
          createdAt: now,
        );
      }
      await state.savePreset(target);
      // Only a copy saved from inside a chat binds that chat to the preset.
      if (widget.fromChat && asCopy) await state.setSessionPreset(target.id);
      if (!mounted) return;
      setState(() {
        _draft = target;
        _nameCtrl.text = target.name;
        _dirty = false;
        _isNew = false;
      });
      if (asCopy) {
        showLunaSnack(
          context,
          widget.fromChat
              ? '已另存为副本「${target.name}」并绑定当前聊天'
              : '已另存为副本「${target.name}」',
        );
      } else {
        showLunaSnack(context, '已保存预设「${target.name}」');
      }
    } on Exception {
      if (mounted) showLunaSnack(context, '无法保存预设', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Confirms discarding unsaved changes. The affected-chat count is already
  /// visible above the tabs, so the dialog only states the loss.
  Future<bool> _confirmDiscard() async {
    final theme = context.read<AppState>().activeTheme;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: theme.bgSurface,
          title: Text(
            '未保存的修改',
            style: TextStyle(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            '退出将丢弃未保存的修改。',
            style: TextStyle(color: theme.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('继续编辑', style: TextStyle(color: theme.textPrimary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('丢弃并退出'),
            ),
          ],
        );
      },
    );
    return discard ?? false;
  }

  /// Leaves the editor after the user confirms discarding the draft changes.
  Future<void> _handlePop() async {
    final discard = await _confirmDiscard();
    if (!mounted || !discard) return;
    Navigator.of(context).pop();
  }

  /// Opens the final-prompt preview and jumps to the returned prompt block.
  Future<void> _preview() async {
    final hit = await showPresetPreview(
      context,
      _draft.copyWith(name: _nextName),
      draftText: widget.draftText,
    );
    if (hit == null || hit.isEmpty || !mounted) return;
    _tabController.index = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _orderPageKey.currentState?.focusPrompt(hit);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final usage = state.presetUsageCount(_draft.id);

    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handlePop();
      },
      child: LunaAmbientScaffold(
        themePack: theme,
        appBar: AppBar(
          title: Text(
            _isNew ? '新建预设' : _draft.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              tooltip: '预览最终 Prompt',
              onPressed: _preview,
              icon: Icon(
                Icons.visibility_rounded,
                color: theme.accentSecondary,
              ),
            ),
            TextButton(
              onPressed: _saving ? null : () => _save(),
              child: Text(
                '保存',
                style: TextStyle(
                  color: theme.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: '更多操作',
              color: theme.bgSurface,
              icon: Icon(Icons.more_vert_rounded, color: theme.textSecondary),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'copy',
                  child: Row(
                    children: [
                      Icon(
                        Icons.copy_all_rounded,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(width: 10),
                      Text('另存为副本'),
                    ],
                  ),
                ),
              ],
              onSelected: (action) {
                if (action == 'copy') _save(asCopy: true);
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelColor: theme.textPrimary,
            unselectedLabelColor: theme.textSecondary,
            indicatorColor: theme.accent,
            dividerColor: theme.textSecondary.withValues(alpha: 0.12),
            tabs: const [
              Tab(text: 'Prompt 编排'),
              Tab(text: '采样参数'),
              Tab(text: '正则脚本'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Preset name + affected-chat count stay visible above the tabs.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: LunaGlassCard(
                themePack: theme,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: lunaInputDecoration(theme, labelText: '预设名称'),
                    ),
                    if (usage > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '当前预设正在 $usage 个聊天中使用。',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  PresetPromptOrderPage(
                    key: _orderPageKey,
                    draft: _draft,
                    onChanged: _apply,
                  ),
                  PresetParameters(preset: _draft, onChanged: _apply),
                  PresetScripts(draft: _draft, onChanged: _apply),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PresetScripts extends StatelessWidget {
  const PresetScripts({
    super.key,
    required this.draft,
    required this.onChanged,
  });
  final ChatCompletionPreset draft;
  final ValueChanged<ChatCompletionPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    final scripts = draft.regexScripts;
    return ListView(
      children: [
        if (draft.hasHelper)
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('酒馆助手脚本已保留，暂不支持运行'),
          ),
        if (scripts.isEmpty) const ListTile(title: Text('此预设没有内嵌正则脚本')),
        for (final (i, s) in scripts.indexed)
          SwitchListTile(
            title: Text(s.scriptName),
            value: !s.disabled,
            onChanged: (v) => onChanged(draft.toggleScript(i, v)),
            subtitle: Wrap(
              spacing: 6,
              children: [
                Chip(
                  label: Text(
                    s.markdownOnly == s.promptOnly
                        ? '显示和提示词'
                        : s.promptOnly
                        ? '仅提示词'
                        : '仅显示',
                  ),
                ),
                if (s.unsupportedDisplay)
                  const Chip(label: Text('HTML 显示暂不支持')),
              ],
            ),
          ),
      ],
    );
  }
}
