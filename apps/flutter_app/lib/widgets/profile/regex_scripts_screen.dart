import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/brand.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// SillyTavern-compatible Regex Scripts manager with JSON import/export
/// and a live regex preview sandbox powered by RustBridge.
class RegexScriptsScreen extends StatelessWidget {
  const RegexScriptsScreen({super.key});

  Future<void> _importRegexJson(BuildContext context) async {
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
      final raw = utf8.decode(bytes, allowMalformed: true);
      if (!context.mounted) return;
      final imported = await context.read<AppState>().importRegexScriptsJson(raw);
      if (context.mounted) {
        showLunaSnack(context, '成功导入 ${imported.length} 条正则脚本');
      }
    } catch (e) {
      if (context.mounted) showLunaSnack(context, '导入正则 JSON 失败: $e', isError: true);
    }
  }

  Future<void> _exportAll(BuildContext context) async {
    final scripts = context.read<AppState>().regexScripts;
    if (scripts.isEmpty) {
      showLunaSnack(context, '当前没有可导出的正则脚本');
      return;
    }
    final jsonStr = const JsonEncoder.withIndent('  ').convert(scripts.map((s) => s.toJson()).toList());
    await shareTextAsFile(
      filename: 'luna_regex_scripts.json',
      content: jsonStr,
      subject: '${AppBrand.displayName} 正则脚本导出',
      mimeType: 'application/json',
    );
  }

  Future<void> _openEditor(BuildContext context, {RegexScript? existing}) async {
    final result = await Navigator.of(context).push<RegexScript>(
      MaterialPageRoute<RegexScript>(
        builder: (_) => _RegexEditorScreen(existing: existing),
      ),
    );
    if (result != null && context.mounted) {
      await context.read<AppState>().saveRegexScript(result);
      if (context.mounted) showLunaSnack(context, '已保存正则脚本「${result.scriptName}」');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final scripts = state.regexScripts;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '正则脚本管理 (Regex)',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          IconButton(
            tooltip: '导入酒馆 Regex JSON',
            onPressed: () => _importRegexJson(context),
            icon: Icon(Icons.upload_file_rounded, color: theme.accentSecondary),
          ),
          IconButton(
            tooltip: '导出全部脚本',
            onPressed: () => _exportAll(context),
            icon: Icon(Icons.share_outlined, color: theme.textSecondary),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.accent,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('新建脚本'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importRegexJson(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.accentSecondary,
                    side: BorderSide(color: theme.accentSecondary.withValues(alpha: 0.45)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.file_upload_outlined, size: 18),
                  label: const Text('导入酒馆 Regex JSON'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openEditor(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('新建正则规则'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '已配置脚本 (${scripts.length})',
            subtitle: '兼容 SillyTavern 正则格式，支持前端展示净化与提示词改写',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          if (scripts.isEmpty)
            LunaGlassCard(
              themePack: theme,
              onTap: () => _openEditor(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: Column(
                  children: [
                    Icon(Icons.code_rounded, size: 32, color: theme.accent.withValues(alpha: 0.7)),
                    const SizedBox(height: 8),
                    Text(
                      '暂无正则脚本\n可用于隐藏思考标签、清理多余符号或格式化状态栏',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: theme.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
            )
          else
            ...scripts.map((s) {
              final enabled = !s.disabled;
              final scopedChar = s.scopedCharacterId == null
                  ? null
                  : state.characters.where((c) => c.id == s.scopedCharacterId).firstOrNull;
              return LunaGlassCard(
                themePack: theme,
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () => _openEditor(context, existing: s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.scriptName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: enabled ? theme.textPrimary : theme.textSecondary,
                            ),
                          ),
                        ),
                        Switch(
                          value: enabled,
                          activeThumbColor: theme.accent,
                          onChanged: (v) async {
                            await state.saveRegexScript(s.copyWith(disabled: !v));
                          },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            await state.deleteRegexScript(s.id);
                            if (context.mounted) showLunaSnack(context, '已删除正则脚本「${s.scriptName}」');
                          },
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 19),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.isDark
                            ? Colors.black.withValues(alpha: 0.28)
                            : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${s.findRegex}  →  ${s.replaceString.isEmpty ? '(删除匹配)' : s.replaceString}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: theme.accentSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (s.placement.contains(1))
                          LunaBadge(label: '用户输入', color: theme.accentSecondary, fontSize: 10),
                        if (s.placement.contains(2))
                          LunaBadge(label: 'AI 输出', color: theme.accent, fontSize: 10),
                        if (s.markdownOnly)
                          const LunaBadge(label: '仅展示生效', color: Color(0xFF10B981), fontSize: 10),
                        if (s.promptOnly)
                          const LunaBadge(label: '仅提示词生效', color: Color(0xFFF59E0B), fontSize: 10),
                        if (s.minDepth != null || s.maxDepth != null)
                          LunaBadge(
                            label: '深度 ${s.minDepth ?? 0}~${s.maxDepth ?? '∞'}',
                            color: const Color(0xFFEC4899),
                            fontSize: 10,
                          ),
                        if (scopedChar != null)
                          LunaBadge(label: '限定: ${scopedChar.name}', color: const Color(0xFF8B5CF6), fontSize: 10),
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

class _RegexEditorScreen extends StatefulWidget {
  final RegexScript? existing;

  const _RegexEditorScreen({this.existing});

  @override
  State<_RegexEditorScreen> createState() => _RegexEditorScreenState();
}

class _RegexEditorScreenState extends State<_RegexEditorScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _findCtrl;
  late final TextEditingController _replaceCtrl;
  late final TextEditingController _minDepthCtrl;
  late final TextEditingController _maxDepthCtrl;
  final _testInputCtrl = TextEditingController();

  late bool _placementUser;
  late bool _placementAi;
  late bool _enabled;
  late bool _markdownOnly;
  late bool _promptOnly;
  late bool _runOnEdit;
  String? _scopedCharId;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _nameCtrl = TextEditingController(text: s?.scriptName ?? '');
    _findCtrl = TextEditingController(text: s?.findRegex ?? '');
    _replaceCtrl = TextEditingController(text: s?.replaceString ?? '');
    _minDepthCtrl = TextEditingController(text: s?.minDepth?.toString() ?? '');
    _maxDepthCtrl = TextEditingController(text: s?.maxDepth?.toString() ?? '');

    _placementUser = s?.placement.contains(1) ?? false;
    _placementAi = s?.placement.contains(2) ?? true;
    _enabled = !(s?.disabled ?? false);
    _markdownOnly = s?.markdownOnly ?? false;
    _promptOnly = s?.promptOnly ?? false;
    _runOnEdit = s?.runOnEdit ?? false;
    _scopedCharId = s?.scopedCharacterId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _findCtrl.dispose();
    _replaceCtrl.dispose();
    _minDepthCtrl.dispose();
    _maxDepthCtrl.dispose();
    _testInputCtrl.dispose();
    super.dispose();
  }

  RegexScript _buildDraft() {
    final placement = <int>[
      if (_placementUser) 1,
      if (_placementAi) 2,
    ];
    return RegexScript(
      id: widget.existing?.id ?? 'rx_${const Uuid().v4()}',
      scriptName: _nameCtrl.text.trim().isEmpty ? '未命名正则脚本' : _nameCtrl.text.trim(),
      findRegex: _findCtrl.text,
      replaceString: _replaceCtrl.text,
      placement: placement.isEmpty ? const [2] : placement,
      disabled: !_enabled,
      markdownOnly: _markdownOnly,
      promptOnly: _promptOnly,
      runOnEdit: _runOnEdit,
      minDepth: int.tryParse(_minDepthCtrl.text.trim()),
      maxDepth: int.tryParse(_maxDepthCtrl.text.trim()),
      scopedCharacterId: _scopedCharId,
    );
  }

  void _save() {
    if (_findCtrl.text.trim().isEmpty) {
      showLunaSnack(context, '请填写查找正则表达式 (Find Regex)', isError: true);
      return;
    }
    Navigator.of(context).pop(_buildDraft());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;

    String previewOutput = '';
    if (_testInputCtrl.text.isNotEmpty && _findCtrl.text.trim().isNotEmpty) {
      final draft = _buildDraft().copyWith(disabled: false);
      previewOutput = state.rustBridge.applyRegex(
        text: _testInputCtrl.text,
        scripts: [draft],
        placement: _placementAi ? 2 : 1,
        isDisplay: !_promptOnly,
        isPrompt: !_markdownOnly,
        depth: draft.minDepth ?? 0,
        characterId: draft.scopedCharacterId,
      );
    }

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          widget.existing == null ? '新建正则脚本' : '编辑正则脚本',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('保存', style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700)),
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
                  controller: _nameCtrl,
                  style: TextStyle(color: theme.textPrimary),
                  decoration: lunaInputDecoration(theme, labelText: '脚本名称', hintText: '例如：去除多余 OOC 注释'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _findCtrl,
                  style: TextStyle(color: theme.textPrimary, fontFamily: 'monospace', fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '查找正则 (Find Regex) *',
                    hintText: r'/\(OOC:[\s\S]*?\)/gi 或普通正则',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _replaceCtrl,
                  maxLines: 3,
                  minLines: 1,
                  style: TextStyle(color: theme.textPrimary, fontFamily: 'monospace', fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '替换文本 (Replace With，支持 \$1 / {{match}})',
                    hintText: '留空则删除匹配片段',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Text('作用对象 (Placement)', style: TextStyle(fontSize: 12, color: theme.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('用户输入 (1)'),
                      selected: _placementUser,
                      onSelected: (v) => setState(() => _placementUser = v),
                    ),
                    FilterChip(
                      label: const Text('AI 回复 (2)'),
                      selected: _placementAi,
                      onSelected: (v) => setState(() => _placementAi = v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('启用此脚本', style: TextStyle(color: theme.textPrimary, fontSize: 13)),
                  value: _enabled,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _enabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('仅前端展示生效 (Display Only)', style: TextStyle(color: theme.textPrimary, fontSize: 13)),
                  subtitle: Text('不修改发给模型的原始提示词', style: TextStyle(color: theme.textSecondary, fontSize: 11)),
                  value: _markdownOnly,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() {
                    _markdownOnly = v;
                    if (v) _promptOnly = false;
                  }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('仅发送提示词生效 (Prompt Only)', style: TextStyle(color: theme.textPrimary, fontSize: 13)),
                  subtitle: Text('仅在组装上下文发送给 LLM 时生效', style: TextStyle(color: theme.textSecondary, fontSize: 11)),
                  value: _promptOnly,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() {
                    _promptOnly = v;
                    if (v) _markdownOnly = false;
                  }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('编辑消息时同步运行 (Run on Edit)', style: TextStyle(color: theme.textPrimary, fontSize: 13)),
                  value: _runOnEdit,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _runOnEdit = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _minDepthCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: theme.textPrimary, fontSize: 13),
                        decoration: lunaInputDecoration(theme, labelText: '最小深度 (Min Depth)', dense: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _maxDepthCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: theme.textPrimary, fontSize: 13),
                        decoration: lunaInputDecoration(theme, labelText: '最大深度 (Max Depth)', dense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _scopedCharId,
                  dropdownColor: theme.bgSurface,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(theme, labelText: '作用范围 (全局或限定角色)', dense: true),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('全局所有角色')),
                    ...state.characters.map(
                      (c) => DropdownMenuItem<String?>(value: c.id, child: Text('仅限：${c.name}')),
                    ),
                  ],
                  onChanged: (v) => setState(() => _scopedCharId = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '实时正则沙箱测试',
            subtitle: '调用 ${state.isRustLoaded ? 'Rust Core' : 'Dart'} 正则引擎即时验证替换结果',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _testInputCtrl,
                  maxLines: 3,
                  minLines: 2,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '输入测试文本',
                    hintText: '粘贴一段测试对话，下方即时展示替换后效果...',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (previewOutput.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('输出结果：', style: TextStyle(fontSize: 12, color: theme.accent, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.accent.withValues(alpha: 0.25)),
                    ),
                    child: Text(previewOutput, style: TextStyle(fontSize: 13, color: theme.textPrimary)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          LunaGradientButton(
            label: '保存正则脚本',
            icon: Icons.check_rounded,
            themePack: theme,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
