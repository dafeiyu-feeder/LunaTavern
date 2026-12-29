import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// Chat Completion Preset Center with SillyTavern JSON import/export,
/// sampling sliders, and interactive prompt order editor.
class PresetsScreen extends StatelessWidget {
  const PresetsScreen({super.key});

  Future<void> _importPreset(BuildContext context) async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final file = res.files.first;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) return;

      final rawJson = utf8.decode(bytes, allowMalformed: true);
      final nameHint = file.name.replaceAll(RegExp(r'\.json$', caseSensitive: false), '');
      if (!context.mounted) return;
      final preset = await context.read<AppState>().importPresetJson(rawJson, name: nameHint);
      if (context.mounted) {
        showLunaSnack(context, '已导入并启用预设「${preset.name}」');
      }
    } catch (e) {
      if (context.mounted) showLunaSnack(context, '导入预设失败: $e', isError: true);
    }
  }

  Future<void> _duplicatePreset(BuildContext context, ChatCompletionPreset source) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final copy = source.copyWith(
      id: 'preset_${const Uuid().v4()}',
      name: '${source.name} (副本)',
      createdAt: now,
      updatedAt: now,
    );
    await context.read<AppState>().savePreset(copy);
    if (context.mounted) showLunaSnack(context, '已复制预设「${copy.name}」');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final presets = state.presets;
    final activeId = state.activePreset.id;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          'Chat Completion 预设',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          IconButton(
            tooltip: '导入酒馆预设 JSON',
            onPressed: () => _importPreset(context),
            icon: Icon(Icons.upload_file_rounded, color: theme.accentSecondary),
          ),
          IconButton(
            tooltip: '复制当前预设新建',
            onPressed: () => _duplicatePreset(context, state.activePreset),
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
                  onPressed: () => _importPreset(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.accentSecondary,
                    side: BorderSide(color: theme.accentSecondary.withValues(alpha: 0.45)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.file_upload_outlined, size: 18),
                  label: const Text('导入酒馆预设 JSON'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _duplicatePreset(context, state.activePreset),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.copy_all_rounded, size: 18),
                  label: const Text('基于当前新建'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '预设列表 (${presets.length})',
            subtitle: '点击切换启用，点击编辑按钮调节采样参数与 Prompt 顺序',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          ...presets.map((p) {
            final isActive = p.id == activeId;
            return LunaGlassCard(
              themePack: theme,
              margin: const EdgeInsets.only(bottom: 12),
              borderColor: isActive ? theme.accent.withValues(alpha: 0.72) : null,
              onTap: () async {
                await state.setActivePreset(p.id);
                if (context.mounted) showLunaSnack(context, '已启用预设「${p.name}」');
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 8),
                              LunaBadge(
                                label: '当前启用',
                                color: theme.accent,
                                icon: Icons.check_circle_rounded,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: '导出预设 JSON',
                        onPressed: () async {
                          final raw = state.exportPresetJson(p);
                          await shareTextAsFile(
                            filename: '${p.name}_preset.json',
                            content: raw,
                            mimeType: 'application/json',
                          );
                        },
                        icon: Icon(Icons.share_outlined, color: theme.accentSecondary, size: 19),
                      ),
                      IconButton(
                        tooltip: '调参 & Prompt 编排',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _PresetEditorScreen(preset: p),
                            ),
                          );
                        },
                        icon: Icon(Icons.tune_rounded, color: theme.accent, size: 20),
                      ),
                      if (presets.length > 1)
                        IconButton(
                          tooltip: '删除',
                          onPressed: () async {
                            await state.deletePreset(p.id);
                            if (context.mounted) showLunaSnack(context, '已删除预设「${p.name}」');
                          },
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 19),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      LunaBadge(label: 'Temp ${p.temperature.toStringAsFixed(2)}', color: theme.accent),
                      LunaBadge(label: 'TopP ${p.topP.toStringAsFixed(2)}', color: theme.accentSecondary),
                      LunaBadge(label: 'MaxTok ${p.maxTokens}', color: const Color(0xFF10B981)),
                      LunaBadge(label: 'Ctx ${p.maxContext}', color: const Color(0xFFF59E0B)),
                      LunaBadge(label: '${p.promptOrder.where((e) => e.enabled).length}/${p.promptOrder.length} Prompt', color: const Color(0xFFEC4899)),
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

class _PresetEditorScreen extends StatefulWidget {
  final ChatCompletionPreset preset;

  const _PresetEditorScreen({required this.preset});

  @override
  State<_PresetEditorScreen> createState() => _PresetEditorScreenState();
}

class _PresetEditorScreenState extends State<_PresetEditorScreen> {
  late final TextEditingController _nameCtrl;
  late double _temperature;
  late double _topP;
  late int _maxTokens;
  late int _maxContext;
  late double _frequencyPenalty;
  late double _presencePenalty;
  late bool _stream;
  late List<PromptItem> _prompts;
  late List<PromptOrderEntry> _order;

  @override
  void initState() {
    super.initState();
    final p = widget.preset;
    _nameCtrl = TextEditingController(text: p.name);
    _temperature = p.temperature.clamp(0.0, 2.0);
    _topP = p.topP.clamp(0.0, 1.0);
    _maxTokens = p.maxTokens.clamp(128, 8192);
    _maxContext = p.maxContext.clamp(2048, 131072);
    _frequencyPenalty = p.frequencyPenalty.clamp(-2.0, 2.0);
    _presencePenalty = p.presencePenalty.clamp(-2.0, 2.0);
    _stream = p.stream;
    _prompts = List<PromptItem>.from(p.prompts);
    _order = List<PromptOrderEntry>.from(p.promptOrder);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  PromptItem? _findPrompt(String identifier) {
    for (final p in _prompts) {
      if (p.identifier == identifier) return p;
    }
    return null;
  }

  void _moveOrder(int index, int delta) {
    final next = index + delta;
    if (next < 0 || next >= _order.length) return;
    setState(() {
      final item = _order.removeAt(index);
      _order.insert(next, item);
    });
  }

  Future<void> _editPromptItem(PromptItem item, {bool isNew = false}) async {
    final theme = context.read<AppState>().activeTheme;
    final titleCtrl = TextEditingController(text: item.name);
    final contentCtrl = TextEditingController(text: item.content);
    var role = item.role;

    final updated = await showDialog<PromptItem>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.bgSurface,
              title: Text(
                isNew ? '新增 Prompt 块' : '编辑 Prompt 块',
                style: TextStyle(color: theme.textPrimary, fontWeight: FontWeight.w700),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      style: TextStyle(color: theme.textPrimary),
                      decoration: lunaInputDecoration(theme, labelText: '名称'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      dropdownColor: theme.bgSurface,
                      style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      decoration: lunaInputDecoration(theme, labelText: 'Role', dense: true),
                      items: const [
                        DropdownMenuItem(value: 'system', child: Text('system')),
                        DropdownMenuItem(value: 'user', child: Text('user')),
                        DropdownMenuItem(value: 'assistant', child: Text('assistant')),
                      ],
                      onChanged: (v) => setDialogState(() => role = v ?? 'system'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: contentCtrl,
                      maxLines: 6,
                      minLines: 3,
                      style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      decoration: lunaInputDecoration(
                        theme,
                        labelText: '提示词内容 (支持 {{char}} / {{user}})',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('取消')),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop(item.copyWith(
                      name: titleCtrl.text.trim().isEmpty ? item.name : titleCtrl.text.trim(),
                      role: role,
                      content: contentCtrl.text,
                    ));
                  },
                  child: const Text('确定'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    contentCtrl.dispose();

    if (updated != null && mounted) {
      setState(() {
        final idx = _prompts.indexWhere((p) => p.identifier == updated.identifier);
        if (idx >= 0) {
          _prompts[idx] = updated;
        } else {
          _prompts.add(updated);
          _order.add(PromptOrderEntry(identifier: updated.identifier, enabled: true));
        }
      });
    }
  }

  Future<void> _save() async {
    final updated = widget.preset.copyWith(
      name: _nameCtrl.text.trim().isEmpty ? widget.preset.name : _nameCtrl.text.trim(),
      temperature: _temperature,
      topP: _topP,
      maxTokens: _maxTokens,
      maxContext: _maxContext,
      frequencyPenalty: _frequencyPenalty,
      presencePenalty: _presencePenalty,
      stream: _stream,
      prompts: _prompts,
      promptOrder: _order,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await context.read<AppState>().savePreset(updated);
    if (!mounted) return;
    showLunaSnack(context, '已保存预设「${updated.name}」');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppState>().activeTheme;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text('预设参数与 Prompt 编排', style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary)),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('保存', style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        children: [
          LunaSectionHeader(title: '采样参数 (Sampling)', themePack: theme),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                  decoration: lunaInputDecoration(theme, labelText: '预设名称'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('流式输出 (Streaming SSE)', style: TextStyle(color: theme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _stream,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _stream = v),
                ),
                _ParamSlider(
                  label: 'Temperature (随机度)',
                  valueText: _temperature.toStringAsFixed(2),
                  value: _temperature,
                  min: 0.0,
                  max: 2.0,
                  divisions: 40,
                  themePack: theme,
                  onChanged: (v) => setState(() => _temperature = v),
                ),
                _ParamSlider(
                  label: 'Top P (核采样)',
                  valueText: _topP.toStringAsFixed(2),
                  value: _topP,
                  min: 0.05,
                  max: 1.0,
                  divisions: 19,
                  themePack: theme,
                  onChanged: (v) => setState(() => _topP = v),
                ),
                _ParamSlider(
                  label: 'Max Tokens (单轮最大输出)',
                  valueText: '$_maxTokens',
                  value: _maxTokens.toDouble(),
                  min: 128,
                  max: 8192,
                  divisions: 63,
                  themePack: theme,
                  onChanged: (v) => setState(() => _maxTokens = (v / 64).round() * 64),
                ),
                _ParamSlider(
                  label: 'Max Context (上下文窗口)',
                  valueText: '$_maxContext',
                  value: _maxContext.toDouble(),
                  min: 2048,
                  max: 131072,
                  divisions: 63,
                  themePack: theme,
                  onChanged: (v) => setState(() => _maxContext = (v / 1024).round() * 1024),
                ),
                _ParamSlider(
                  label: 'Frequency Penalty (频率惩罚)',
                  valueText: _frequencyPenalty.toStringAsFixed(2),
                  value: _frequencyPenalty,
                  min: -2.0,
                  max: 2.0,
                  divisions: 40,
                  themePack: theme,
                  onChanged: (v) => setState(() => _frequencyPenalty = v),
                ),
                _ParamSlider(
                  label: 'Presence Penalty (存在惩罚)',
                  valueText: _presencePenalty.toStringAsFixed(2),
                  value: _presencePenalty,
                  min: -2.0,
                  max: 2.0,
                  divisions: 40,
                  themePack: theme,
                  onChanged: (v) => setState(() => _presencePenalty = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: 'Prompt 编排顺序 (${_order.length})',
            subtitle: '开关启用状态、调整注入先后或编辑自定义提示词',
            themePack: theme,
            trailing: TextButton.icon(
              onPressed: () => _editPromptItem(
                PromptItem(
                  identifier: 'custom_${const Uuid().v4().substring(0, 8)}',
                  name: '自定义指令块',
                  role: 'system',
                  content: '',
                ),
                isNew: true,
              ),
              icon: Icon(Icons.add_rounded, size: 16, color: theme.accent),
              label: Text('新增块', style: TextStyle(color: theme.accent, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(_order.length, (i) {
            final entry = _order[i];
            final item = _findPrompt(entry.identifier);
            final isMarker = item?.marker == true;
            return LunaGlassCard(
              themePack: theme,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Column(
                    children: [
                      InkWell(
                        onTap: i > 0 ? () => _moveOrder(i, -1) : null,
                        child: Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 20,
                          color: i > 0 ? theme.textPrimary : theme.textSecondary.withValues(alpha: 0.25),
                        ),
                      ),
                      InkWell(
                        onTap: i < _order.length - 1 ? () => _moveOrder(i, 1) : null,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: i < _order.length - 1
                              ? theme.textPrimary
                              : theme.textSecondary.withValues(alpha: 0.25),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: (item != null && !isMarker) ? () => _editPromptItem(item) : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item?.name ?? entry.identifier,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: entry.enabled ? theme.textPrimary : theme.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              LunaBadge(
                                label: isMarker ? '插槽' : (item?.role ?? 'system'),
                                color: isMarker ? theme.accentSecondary : theme.accent,
                                fontSize: 10,
                              ),
                            ],
                          ),
                          if (!isMarker && (item?.content ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                item!.content,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: theme.textSecondary),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Switch(
                    value: entry.enabled,
                    activeThumbColor: theme.accent,
                    onChanged: (v) {
                      setState(() => _order[i] = entry.copyWith(enabled: v));
                    },
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),
          LunaGradientButton(
            label: '保存预设修改',
            icon: Icons.save_rounded,
            themePack: theme,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _ParamSlider extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ThemePack themePack;
  final ValueChanged<double> onChanged;

  const _ParamSlider({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.themePack,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: themePack.textSecondary)),
            const Spacer(),
            Text(
              valueText,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: themePack.accent),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: themePack.accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
