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

class _AccentPreset {
  final String name;
  final Color primary;
  final Color secondary;
  const _AccentPreset(this.name, this.primary, this.secondary);
}

const List<_AccentPreset> _kAccentPresets = [
  _AccentPreset('星璃紫', Color(0xFFA78BFA), Color(0xFF38BDF8)),
  _AccentPreset('绯月玫', Color(0xFFFB7185), Color(0xFFF59E0B)),
  _AccentPreset('赛博青', Color(0xFF22D3EE), Color(0xFF818CF8)),
  _AccentPreset('翠竹青', Color(0xFF34D399), Color(0xFF38BDF8)),
  _AccentPreset('琥珀金', Color(0xFFFBBF24), Color(0xFFF472B6)),
  _AccentPreset('樱雾粉', Color(0xFFF472B6), Color(0xFFC084FC)),
];

/// Theme & Appearance Studio with 1-tap switching across built-in & imported ThemePacks,
/// live visual sliders (`glassBlur`, `bubbleRadius`, `fontScale`, accent palette, dark/light),
/// and JSON ThemePack import/export.
class ThemeStudioScreen extends StatefulWidget {
  const ThemeStudioScreen({super.key});

  @override
  State<ThemeStudioScreen> createState() => _ThemeStudioScreenState();
}

class _ThemeStudioScreenState extends State<ThemeStudioScreen> {
  final _nameCtrl = TextEditingController(text: '我的专属毛玻璃');
  bool _isDark = true;
  Color _accent = const Color(0xFFA78BFA);
  Color _accentSecondary = const Color(0xFF38BDF8);
  double _glassBlur = 18.0;
  double _bubbleRadius = 20.0;
  double _fontScale = 1.0;
  bool _hydratedFromActive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hydratedFromActive) {
      final active = context.read<AppState>().activeTheme;
      _syncWorkshopFrom(active);
      _hydratedFromActive = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _syncWorkshopFrom(ThemePack pack) {
    _isDark = pack.isDark;
    _accent = pack.accent;
    _accentSecondary = pack.accentSecondary;
    _glassBlur = pack.glassBlur.clamp(4.0, 30.0);
    _bubbleRadius = pack.bubbleRadius.clamp(8.0, 28.0);
    _fontScale = pack.fontScale.clamp(0.85, 1.30);
  }

  ThemePack _buildPreviewPack() {
    final bgPrimary = _isDark ? const Color(0xFF0B0D17) : const Color(0xFFF4F6FB);
    final bgSurface = _isDark ? const Color(0xFF151929) : const Color(0xFFFFFFFF);
    final bubbleUser = _accent.withValues(alpha: _isDark ? 0.80 : 0.90);
    final bubbleChar = _isDark ? const Color(0xBD131726) : const Color(0xEBFFFFFF);
    final textPrimary = _isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final textSecondary = _isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return ThemePack(
      id: 'theme_custom_${const Uuid().v4().substring(0, 8)}',
      name: _nameCtrl.text.trim().isEmpty ? '自定义主题' : _nameCtrl.text.trim(),
      base: _isDark ? 'dark' : 'light',
      author: context.read<AppState>().activePersona.name,
      description: '通过 ${AppBrand.appName} 主题工坊定制',
      isBuiltin: false,
      tokens: {
        'bgPrimary': colorToHex(bgPrimary),
        'bgSurface': colorToHex(bgSurface),
        'accent': colorToHex(_accent),
        'accentSecondary': colorToHex(_accentSecondary),
        'bubbleUser': colorToHex(bubbleUser),
        'bubbleChar': colorToHex(bubbleChar),
        'textPrimary': colorToHex(textPrimary),
        'textSecondary': colorToHex(textSecondary),
        'glassBlur': double.parse(_glassBlur.toStringAsFixed(1)),
        'bubbleRadius': double.parse(_bubbleRadius.toStringAsFixed(1)),
        'fontScale': double.parse(_fontScale.toStringAsFixed(2)),
      },
    );
  }

  Future<void> _saveCustomTheme() async {
    final pack = _buildPreviewPack();
    await context.read<AppState>().importThemePackJson(jsonEncode(pack.toJson()));
    if (mounted) {
      showLunaSnack(context, '已保存并应用自定义主题「${pack.name}」');
    }
  }

  Future<void> _importThemeFromFile() async {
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
      if (!mounted) return;
      final pack = await context.read<AppState>().importThemePackJson(raw);
      if (!mounted) return;
      setState(() => _syncWorkshopFrom(pack));
      showLunaSnack(context, '已导入并切换主题包「${pack.name}」');
    } catch (e) {
      if (mounted) showLunaSnack(context, '导入主题包失败: $e', isError: true);
    }
  }

  Future<void> _importThemeByPaste() async {
    final theme = context.read<AppState>().activeTheme;
    final ctrl = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgSurface,
        title: Text('粘贴主题包 JSON', style: TextStyle(color: theme.textPrimary, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          minLines: 4,
          style: TextStyle(color: theme.textPrimary, fontFamily: 'monospace', fontSize: 12),
          decoration: lunaInputDecoration(theme, hintText: '{ "id": "...", "name": "...", "base": "dark", "tokens": {...} }'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('取消')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: const Text('导入')),
        ],
      ),
    );
    ctrl.dispose();
    if (raw == null || raw.isEmpty || !mounted) return;
    try {
      final pack = await context.read<AppState>().importThemePackJson(raw);
      if (!mounted) return;
      setState(() => _syncWorkshopFrom(pack));
      showLunaSnack(context, '已导入并应用主题「${pack.name}」');
    } catch (e) {
      if (mounted) showLunaSnack(context, '主题包 JSON 格式错误: $e', isError: true);
    }
  }

  Future<void> _exportActiveTheme(ThemePack active) async {
    final raw = const JsonEncoder.withIndent('  ').convert(active.toJson());
    await shareTextAsFile(
      filename: '${active.id}_theme.json',
      content: raw,
      subject: '${AppBrand.displayName} 主题包: ${active.name}',
      mimeType: 'application/json',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final themes = state.allThemes;
    final previewPack = _buildPreviewPack();

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '主题与外观工坊',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          IconButton(
            tooltip: '复制当前主题 JSON',
            onPressed: () async {
              final raw = const JsonEncoder.withIndent('  ').convert(theme.toJson());
              await Clipboard.setData(ClipboardData(text: raw));
              if (context.mounted) showLunaSnack(context, '已复制当前主题 JSON');
            },
            icon: Icon(Icons.copy_rounded, color: theme.textSecondary, size: 20),
          ),
          IconButton(
            tooltip: '导出当前主题包',
            onPressed: () => _exportActiveTheme(theme),
            icon: Icon(Icons.share_outlined, color: theme.accentSecondary, size: 20),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          LunaSectionHeader(
            title: '内置与已安装主题 (${themes.length})',
            subtitle: '一键切换暗夜毛玻璃、月白琉璃、绯月丝绒或自定义主题包',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          ...themes.map((pack) {
            final isActive = pack.id == theme.id;
            return LunaGlassCard(
              themePack: theme,
              margin: const EdgeInsets.only(bottom: 10),
              borderColor: isActive ? pack.accent.withValues(alpha: 0.78) : null,
              onTap: () async {
                await state.setActiveTheme(pack.id);
                if (!mounted) return;
                setState(() => _syncWorkshopFrom(pack));
                showLunaSnack(this.context, '已切换到主题「${pack.name}」');
              },
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: pack.bgPrimary,
                      border: Border.all(color: pack.accent.withValues(alpha: 0.65), width: 1.5),
                    ),
                    child: Center(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [pack.accent, pack.accentSecondary]),
                        ),
                      ),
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
                                pack.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 6),
                              LunaBadge(
                                label: '使用中',
                                color: pack.accent,
                                icon: Icons.check_circle_rounded,
                                fontSize: 10,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          pack.description ?? '${pack.isDark ? '深色模式' : '浅色模式'} · 圆角 ${pack.bubbleRadius.round()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: theme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (!pack.isBuiltin)
                    IconButton(
                      tooltip: '删除自定义主题',
                      onPressed: () async {
                        await state.deleteCustomTheme(pack.id);
                        if (context.mounted) showLunaSnack(context, '已删除主题「${pack.name}」');
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 19),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '实时调色与毛玻璃工坊',
            subtitle: '调节模糊度、气泡圆角、字号缩放与霓虹强调色并保存为新主题包',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          // Live mini chat preview
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: previewPack.bgPrimary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: previewPack.accent.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    LunaBadge(label: '实时聊天气泡预览', color: previewPack.accent, fontSize: 10),
                    const Spacer(),
                    Text(
                      'Blur ${_glassBlur.round()} · R${_bubbleRadius.round()} · ${_fontScale.toStringAsFixed(2)}x',
                      style: TextStyle(fontSize: 10, color: previewPack.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                    decoration: BoxDecoration(
                      color: previewPack.bubbleChar,
                      borderRadius: BorderRadius.circular(_bubbleRadius),
                      border: Border.all(
                        color: previewPack.isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : previewPack.accent.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      '「雪落寒竹峰，今夜的茶还未凉——你可愿听我讲一段旧事？」',
                      style: TextStyle(
                        color: previewPack.textPrimary,
                        fontSize: 13 * _fontScale,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(
                      color: previewPack.bubbleUser,
                      borderRadius: BorderRadius.circular(_bubbleRadius),
                    ),
                    child: Text(
                      '*微笑落座，接过温热的瓷杯。* 好啊，洗耳恭听。',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13 * _fontScale,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 14),
                  decoration: lunaInputDecoration(theme, labelText: '自定义主题名称'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('明暗基底', style: TextStyle(fontSize: 12, color: theme.textSecondary, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    ChoiceChip(
                      label: const Text('暗夜模式 Dark'),
                      selected: _isDark,
                      onSelected: (_) => setState(() => _isDark = true),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('琉璃浅色 Light'),
                      selected: !_isDark,
                      onSelected: (_) => setState(() => _isDark = false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('主题强调色组合', style: TextStyle(fontSize: 12, color: theme.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kAccentPresets.map((preset) {
                    final selected = _accent.toARGB32() == preset.primary.toARGB32();
                    return GestureDetector(
                      onTap: () => setState(() {
                        _accent = preset.primary;
                        _accentSecondary = preset.secondary;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: selected
                              ? preset.primary.withValues(alpha: 0.22)
                              : theme.bgPrimary.withValues(alpha: 0.5),
                          border: Border.all(
                            color: selected ? preset.primary : theme.textSecondary.withValues(alpha: 0.22),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: [preset.primary, preset.secondary]),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(preset.name, style: TextStyle(fontSize: 12, color: theme.textPrimary)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                _ThemeSliderRow(
                  label: '毛玻璃模糊强度 (glassBlur)',
                  valueText: '${_glassBlur.round()} px',
                  value: _glassBlur,
                  min: 4,
                  max: 30,
                  divisions: 26,
                  color: _accent,
                  themePack: theme,
                  onChanged: (v) => setState(() => _glassBlur = v),
                ),
                _ThemeSliderRow(
                  label: '聊天气泡圆角 (bubbleRadius)',
                  valueText: '${_bubbleRadius.round()} px',
                  value: _bubbleRadius,
                  min: 8,
                  max: 28,
                  divisions: 20,
                  color: _accent,
                  themePack: theme,
                  onChanged: (v) => setState(() => _bubbleRadius = v),
                ),
                _ThemeSliderRow(
                  label: '全局字体缩放 (fontScale)',
                  valueText: '${_fontScale.toStringAsFixed(2)}x',
                  value: _fontScale,
                  min: 0.85,
                  max: 1.30,
                  divisions: 9,
                  color: _accent,
                  themePack: theme,
                  onChanged: (v) => setState(() => _fontScale = v),
                ),
                const SizedBox(height: 12),
                LunaGradientButton(
                  label: '保存并应用为自定义主题',
                  icon: Icons.palette_rounded,
                  themePack: previewPack,
                  onPressed: _saveCustomTheme,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(title: 'JSON 主题包导入与分享', themePack: theme),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _importThemeFromFile,
                  icon: const Icon(Icons.file_upload_outlined, size: 17),
                  label: const Text('导入 .json 文件', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _importThemeByPaste,
                  icon: const Icon(Icons.paste_rounded, size: 17),
                  label: const Text('粘贴主题 JSON', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeSliderRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color color;
  final ThemePack themePack;
  final ValueChanged<double> onChanged;

  const _ThemeSliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.color,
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
            Text(valueText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: color,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
