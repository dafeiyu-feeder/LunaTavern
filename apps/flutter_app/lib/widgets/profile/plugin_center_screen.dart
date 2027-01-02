import 'dart:convert';
import '../chat/html_status_renderer.dart';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../models/models.dart';
import '../../plugins/plugins.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

const String kSampleExternalPluginJson = '''{
  "id": "ext.luna.cinematic-narrator",
  "name": "电影感旁白与快捷导演插件",
  "version": "1.0.0",
  "author": "${AppBrand.communityName}",
  "description": "注入电影分镜叙事风格、自定义 {{director_tone}} 宏、自动净化多余星号，并在聊天工具栏添加一键导演指令。",
  "promptInjections": [
    {
      "role": "system",
      "position": "before_history",
      "content": "[导演插件提示：注重光影、声音与镜头感描写，保持 {{director_tone}} 叙事节奏。]"
    }
  ],
  "macros": {
    "director_tone": "细腻电影分镜感"
  },
  "regexScripts": [
    {
      "id": "rx_cinematic_clean",
      "scriptName": "合并连续空行",
      "findRegex": "/\\\\n{3,}/g",
      "replaceString": "\\n\\n",
      "placement": [2],
      "markdownOnly": true
    }
  ],
  "quickPrompts": [
    {
      "title": "镜头拉近",
      "icon": "movie_filter",
      "description": "引导 AI 用特写镜头描写当前情绪",
      "prompt": "*镜头缓缓拉近，氛围在此刻骤然安静下来。请用细腻的微表情与环境细节推进这一幕。*"
    }
  ],
  "defaultSettings": {
    "cinematicIntensity": 2,
    "autoAttachTone": true
  }
}''';

/// Plugin Center highlighting Otherlane's extensible architecture:
/// 5 built-in standard plugins + runtime JSON external plugin importer,
/// dynamic per-plugin persistent settings editor, hook/slot badges, and `profileSettings` slot rendering.
class PluginCenterScreen extends StatelessWidget {
  const PluginCenterScreen({super.key});

  Future<void> _openImportPluginSheet(BuildContext context) async {
    final theme = context.read<AppState>().activeTheme;
    final imported = await showModalBottomSheet<ExternalPluginPackage>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ImportExternalPluginSheet(themePack: theme),
    );
    if (imported != null && context.mounted) {
      showLunaSnack(context, '已安装并激活插件「${imported.name}」');
    }
  }

  Future<void> _openPluginSettings(BuildContext context, PluginInfoSnapshot plugin) async {
    final theme = context.read<AppState>().activeTheme;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PluginSettingsSheet(pluginId: plugin.id, themePack: theme),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final allPlugins = state.plugins;
    final builtins = allPlugins.where((p) => p.isBuiltin).toList();
    final externals = allPlugins.where((p) => !p.isBuiltin).toList();
    final profileSlots = state.getSlots(PluginSlotName.profileSettings);

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '插件中心 (Plugins)',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openImportPluginSheet(context),
            icon: Icon(Icons.extension_rounded, color: theme.accent, size: 18),
            label: Text('导入插件包', style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          LunaGlassCard(
            themePack: theme,
            borderColor: theme.accent.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(colors: [theme.accent, theme.accentSecondary]),
                      ),
                      child: const Icon(Icons.hub_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '开放式插件与 UI 插槽架构',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: theme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '支持 Prompt 钩子、正则规则、自定义宏、工具栏快捷指令、服务商预设与主题包热插拔',
                            style: TextStyle(fontSize: 11, color: theme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LunaGradientButton(
                  label: '导入外部 JSON 插件包（含一键示例模板）',
                  icon: Icons.add_box_outlined,
                  themePack: theme,
                  height: 44,
                  onPressed: () => _openImportPluginSheet(context),
                ),
              ],
            ),
          ),
          if (profileSlots.isNotEmpty) ...[
            const SizedBox(height: 18),
            LunaSectionHeader(
              title: '插件扩展设置插槽 (profileSettings)',
              subtitle: '由已激活插件动态注册的设置入口',
              themePack: theme,
            ),
            const SizedBox(height: 10),
            ...profileSlots.map((slot) => LunaGlassCard(
                  themePack: theme,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  onTap: () {
                    final target = allPlugins.where((p) => p.id == slot.pluginId).firstOrNull;
                    if (target != null) {
                      _openPluginSettings(context, target);
                    } else {
                      showLunaSnack(context, '插件插槽：${slot.title}');
                    }
                  },
                  child: Row(
                    children: [
                      Icon(Icons.widgets_outlined, color: theme.accentSecondary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slot.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: theme.textPrimary,
                              ),
                            ),
                            if (slot.description != null && slot.description!.isNotEmpty)
                              Text(
                                slot.description!,
                                style: TextStyle(fontSize: 12, color: theme.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      LunaBadge(label: slot.pluginId, color: theme.accentSecondary, fontSize: 10),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '内置标准插件 (${builtins.length})',
            subtitle: '点击任意插件可配置独立持久化参数',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          ...builtins.map((p) => _buildPluginCard(context, state, theme, p)),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '用户导入扩展插件 (${externals.length})',
            subtitle: '运行时声明式 JSON 插件包，即装即生效',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          if (externals.isEmpty)
            LunaGlassCard(
              themePack: theme,
              onTap: () => _openImportPluginSheet(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline_rounded, color: theme.accent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '还没有外部插件，点击上方按钮体验「一键示例插件模板」',
                      style: TextStyle(fontSize: 12, color: theme.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else
            ...externals.map((p) => _buildPluginCard(context, state, theme, p)),
        ],
      ),
    );
  }

  Widget _buildPluginCard(
    BuildContext context,
    AppState state,
    ThemePack theme,
    PluginInfoSnapshot p,
  ) {
    final badges = _pluginCapabilityBadges(state, p);

    return LunaGlassCard(
      themePack: theme,
      margin: const EdgeInsets.only(bottom: 10),
      borderColor: p.enabled ? theme.accent.withValues(alpha: 0.36) : null,
      onTap: () => _openPluginSettings(context, p),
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
                  color: (p.enabled ? theme.accent : theme.textSecondary).withValues(alpha: 0.16),
                ),
                child: Icon(
                  _pluginIcon(p.id),
                  color: p.enabled ? theme.accent : theme.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'v${p.version}',
                          style: TextStyle(fontSize: 11, color: theme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),
              Switch(
                value: p.enabled,
                activeThumbColor: theme.accent,
                onChanged: (v) async {
                  await state.togglePlugin(p.id, v);
                  if (context.mounted) {
                    showLunaSnack(context, '${v ? '已启用' : '已停用'}「${p.name}」');
                  }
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
                label: p.isBuiltin ? '官方内置' : '外部 JSON 包',
                color: p.isBuiltin ? theme.accentSecondary : const Color(0xFFEC4899),
                fontSize: 10,
              ),
              ...badges.map((b) => LunaBadge(label: b.label, color: b.color, fontSize: 10)),
              if (p.settings.isNotEmpty)
                LunaBadge(
                  label: '${p.settings.length} 项可调参数',
                  color: const Color(0xFF10B981),
                  icon: Icons.tune_rounded,
                  fontSize: 10,
                ),
            ],
          ),
          if (p.lastError != null && p.lastError!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '运行异常: ${p.lastError}',
              style: const TextStyle(color: Color(0xFFEF4444), fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _BadgeSpec {
  final String label;
  final Color color;
  const _BadgeSpec(this.label, this.color);
}

List<_BadgeSpec> _pluginCapabilityBadges(AppState state, PluginInfoSnapshot p) {
  switch (p.id) {
    case 'luna.reasoning-fold':
      return const [
        _BadgeSpec('onAfterReceive', Color(0xFF8B5CF6)),
        _BadgeSpec('Display Hook', Color(0xFF38BDF8)),
      ];
    case 'luna.regex-processor':
      return const [
        _BadgeSpec('onBeforeSend', Color(0xFF8B5CF6)),
        _BadgeSpec('Display Hook', Color(0xFF38BDF8)),
      ];
    case 'luna.html-status-bar':
      return const [_BadgeSpec('仅固定样例', Color(0xFFF59E0B))];
    case 'luna.story-memory':
      return const [
        _BadgeSpec('beforePromptBuild', Color(0xFF8B5CF6)),
        _BadgeSpec('chatDrawer 插槽', Color(0xFF10B981)),
      ];
    case 'luna.reply-inspiration':
      return const [
        _BadgeSpec('chatToolbar 插槽', Color(0xFF10B981)),
        _BadgeSpec('LLM 生成助手', Color(0xFFF59E0B)),
      ];
    default:
      final pkg = state.externalPlugins.where((e) => e.id == p.id).firstOrNull;
      if (pkg == null) return const [_BadgeSpec('扩展插件', Color(0xFF8B5CF6))];
      return [
        if (pkg.promptInjections.isNotEmpty)
          _BadgeSpec('Prompt 注入 (${pkg.promptInjections.length})', const Color(0xFF8B5CF6)),
        if (pkg.regexScripts.isNotEmpty)
          _BadgeSpec('正则 (${pkg.regexScripts.length})', const Color(0xFF38BDF8)),
        if (pkg.macros.isNotEmpty)
          _BadgeSpec('宏 (${pkg.macros.length})', const Color(0xFFF59E0B)),
        if (pkg.quickPrompts.isNotEmpty)
          _BadgeSpec('工具栏插槽 (${pkg.quickPrompts.length})', const Color(0xFF10B981)),
        if (pkg.themes.isNotEmpty)
          _BadgeSpec('主题包 (${pkg.themes.length})', const Color(0xFFEC4899)),
        if (pkg.providerPresets.isNotEmpty)
          _BadgeSpec('服务商预设 (${pkg.providerPresets.length})', const Color(0xFF6366F1)),
      ];
  }
}

IconData _pluginIcon(String id) {
  switch (id) {
    case 'luna.reasoning-fold':
      return Icons.psychology_rounded;
    case 'luna.regex-processor':
      return Icons.code_rounded;
    case 'luna.html-status-bar':
      return Icons.dashboard_customize_rounded;
    case 'luna.story-memory':
      return Icons.auto_stories_rounded;
    case 'luna.reply-inspiration':
      return Icons.auto_awesome_rounded;
    default:
      return Icons.extension_rounded;
  }
}

class _PluginSettingsSheet extends StatefulWidget {
  final String pluginId;
  final ThemePack themePack;

  const _PluginSettingsSheet({required this.pluginId, required this.themePack});

  @override
  State<_PluginSettingsSheet> createState() => _PluginSettingsSheetState();
}

class _PluginSettingsSheetState extends State<_PluginSettingsSheet> {
  final _newKeyCtrl = TextEditingController();
  final _newValCtrl = TextEditingController();

  @override
  void dispose() {
    _newKeyCtrl.dispose();
    _newValCtrl.dispose();
    super.dispose();
  }

  String _friendlySettingLabel(String key) {
    switch (key) {
      case 'autoCollapse':
        return '自动折叠思考过程 (autoCollapse)';
      case 'stripFromMainText':
        return '从正文移除已提取的 HTML 源码 (stripFromMainText)';
      case 'maxInjectedEntries':
        return '每轮最大注入剧情记忆条数 (maxInjectedEntries)';
      case 'suggestionCount':
        return '每次生成回复灵感条数 (suggestionCount)';
      default:
        return key;
    }
  }

  Future<void> _addCustomSetting(AppState state) async {
    final k = _newKeyCtrl.text.trim();
    final rawV = _newValCtrl.text.trim();
    if (k.isEmpty) return;
    dynamic parsed = rawV;
    if (rawV == 'true') {
      parsed = true;
    } else if (rawV == 'false') {
      parsed = false;
    } else if (int.tryParse(rawV) != null) {
      parsed = int.parse(rawV);
    } else if (double.tryParse(rawV) != null) {
      parsed = double.parse(rawV);
    }
    await state.setPluginSetting(widget.pluginId, k, parsed);
    _newKeyCtrl.clear();
    _newValCtrl.clear();
    if (mounted) showLunaSnack(context, '已保存参数 $k');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = widget.themePack;
    final plugin = state.plugins.where((p) => p.id == widget.pluginId).firstOrNull;
    if (plugin == null) {
      return const SizedBox.shrink();
    }
    final externalPkg = state.externalPlugins.where((e) => e.id == plugin.id).firstOrNull;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.84),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: theme.bgSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(_pluginIcon(plugin.id), color: theme.accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plugin.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.textPrimary),
                        ),
                        Text(
                          '${plugin.id} · v${plugin.version} · ${plugin.author}',
                          style: TextStyle(fontSize: 11, color: theme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: plugin.enabled,
                    activeThumbColor: theme.accent,
                    onChanged: (v) => state.togglePlugin(plugin.id, v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(plugin.description, style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.45)),
              const SizedBox(height: 16),
              if (plugin.id == 'luna.html-status-bar' && plugin.enabled)
                HtmlStatusRenderer(
                  html: '<div class="status-card"><strong>月光小站</strong><p>候车室 · 雨夜</p></div>',
                  themePack: theme,
                ),
              if (plugin.id != 'luna.html-status-bar') ...[
              LunaSectionHeader(title: '独立持久化配置参数', themePack: theme),
              const SizedBox(height: 10),
              if (plugin.settings.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '此插件暂无默认参数，可在下方添加自定义键值对。',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary),
                  ),
                )
              else
                ...plugin.settings.entries.map((entry) {
                  final key = entry.key;
                  final val = entry.value;
                  if (val is bool) {
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _friendlySettingLabel(key),
                        style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      ),
                      value: val,
                      activeThumbColor: theme.accent,
                      onChanged: (next) => state.setPluginSetting(plugin.id, key, next),
                    );
                  }
                  if (val is int) {
                    final minVal = key == 'suggestionCount' ? 1 : 0;
                    final maxVal = key == 'maxInjectedEntries' ? 20 : (key == 'suggestionCount' ? 6 : 50);
                    final clamped = val.clamp(minVal, maxVal);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _friendlySettingLabel(key),
                                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                              ),
                            ),
                            Text(
                              '$val',
                              style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        Slider(
                          value: clamped.toDouble(),
                          min: minVal.toDouble(),
                          max: maxVal.toDouble(),
                          divisions: maxVal - minVal,
                          activeColor: theme.accent,
                          onChanged: (next) => state.setPluginSetting(plugin.id, key, next.round()),
                        ),
                      ],
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextFormField(
                      initialValue: val?.toString() ?? '',
                      style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      decoration: lunaInputDecoration(theme, labelText: _friendlySettingLabel(key), dense: true),
                      onFieldSubmitted: (next) => state.setPluginSetting(plugin.id, key, next),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newKeyCtrl,
                      style: TextStyle(color: theme.textPrimary, fontSize: 12),
                      decoration: lunaInputDecoration(theme, hintText: '新增参数 Key', dense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _newValCtrl,
                      style: TextStyle(color: theme.textPrimary, fontSize: 12),
                      decoration: lunaInputDecoration(theme, hintText: '值 (bool/数字/文本)', dense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _addCustomSetting(state),
                    style: IconButton.styleFrom(backgroundColor: theme.accent),
                    icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  ),
                ],
              ),
              ],
              if (externalPkg != null) ...[
                const SizedBox(height: 18),
                LunaSectionHeader(title: '声明式扩展内容清单', themePack: theme),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    LunaBadge(label: 'Prompt 注入: ${externalPkg.promptInjections.length}', color: theme.accent),
                    LunaBadge(label: '正则脚本: ${externalPkg.regexScripts.length}', color: theme.accentSecondary),
                    LunaBadge(label: '自定义宏: ${externalPkg.macros.length}', color: const Color(0xFFF59E0B)),
                    LunaBadge(label: '快捷指令: ${externalPkg.quickPrompts.length}', color: const Color(0xFF10B981)),
                    LunaBadge(label: '主题包: ${externalPkg.themes.length}', color: const Color(0xFFEC4899)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await state.deleteExternalPlugin(externalPkg.id);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        showLunaSnack(context, '已卸载外部插件「${externalPkg.name}」');
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('卸载此外部插件'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ImportExternalPluginSheet extends StatefulWidget {
  final ThemePack themePack;

  const _ImportExternalPluginSheet({required this.themePack});

  @override
  State<_ImportExternalPluginSheet> createState() => _ImportExternalPluginSheetState();
}

class _ImportExternalPluginSheetState extends State<_ImportExternalPluginSheet> {
  final _jsonCtrl = TextEditingController();
  bool _importing = false;
  String? _error;

  @override
  void dispose() {
    _jsonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final f = res.files.first;
      final bytes = f.bytes ?? (f.path != null ? await File(f.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) return;
      setState(() {
        _jsonCtrl.text = utf8.decode(bytes, allowMalformed: true);
        _error = null;
      });
    } catch (e) {
      setState(() => _error = '读取文件失败: $e');
    }
  }

  Future<void> _submit() async {
    final raw = _jsonCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = '请先粘贴插件包 JSON、选择文件或点选「插入示例插件模板」');
      return;
    }
    setState(() {
      _importing = true;
      _error = null;
    });
    try {
      final pkg = await context.read<AppState>().importExternalPluginJson(raw);
      if (!mounted) return;
      Navigator.of(context).pop(pkg);
    } catch (e) {
      if (mounted) setState(() => _error = '解析插件 JSON 失败: $e');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themePack;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: theme.bgSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '导入外部 JSON 插件包',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: theme.textPrimary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.folder_open_rounded, size: 16),
                      label: const Text('选择 .json 文件', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _jsonCtrl.text = kSampleExternalPluginJson;
                          _error = null;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.accent.withValues(alpha: 0.2),
                        foregroundColor: theme.accent,
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                      label: const Text('插入示例插件模板', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _jsonCtrl,
                maxLines: 10,
                minLines: 6,
                style: TextStyle(color: theme.textPrimary, fontFamily: 'monospace', fontSize: 11.5),
                decoration: lunaInputDecoration(
                  theme,
                  labelText: '插件清单 JSON (ExternalPluginPackage)',
                  hintText: '{ "id": "...", "name": "...", "promptInjections": [...], "macros": {...} }',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
              ],
              const SizedBox(height: 14),
              LunaGradientButton(
                label: _importing ? '正在校验并注册插件...' : '安装并激活插件',
                icon: Icons.download_done_rounded,
                loading: _importing,
                themePack: theme,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
