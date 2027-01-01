import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/contracts/modes.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// Multi-API Connection Profiles manager with 8 built-in provider presets,
/// model discovery, connection testing, and BYOK image generation config.
class ConnectionProfilesScreen extends StatelessWidget {
  const ConnectionProfilesScreen({super.key});

  Future<void> _openPresetPicker(BuildContext context) async {
    final appState = context.read<AppState>();
    final theme = appState.activeTheme;
    final presets = appState.allProviderPresets;

    final chosen = await showModalBottomSheet<ProviderPreset>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: theme.bgSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: theme.isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : theme.accent.withValues(alpha: 0.15),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    children: [
                      Icon(Icons.hub_rounded, color: theme.accent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '选择服务商模板快速新建',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    shrinkWrap: true,
                    itemCount: presets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final p = presets[idx];
                      return LunaGlassCard(
                        themePack: theme,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: () => Navigator.of(ctx).pop(p),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: theme.accent.withValues(alpha: 0.16),
                              ),
                              child: Icon(
                                _providerIcon(p.provider),
                                color: theme.accent,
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
                                      if (p.supportsImageGen) ...[
                                        const SizedBox(width: 6),
                                        const LunaBadge(
                                          label: '支持生图',
                                          color: Color(0xFF10B981),
                                          fontSize: 10,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${p.defaultModel} · ${p.baseUrl}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.add_circle_outline_rounded,
                              color: theme.accent,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen == null || !context.mounted) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final draft = ConnectionProfile(
      id: 'prof_${const Uuid().v4()}',
      name: chosen.name,
      provider: chosen.provider,
      baseUrl: chosen.baseUrl,
      apiKey: '',
      model: chosen.defaultModel,
      presetKey: chosen.key,
      imageGen: chosen.supportsImageGen
          ? ImageGenConfig(
              enabled: true,
              provider: chosen.key == 'siliconflow'
                  ? 'siliconflow'
                  : 'openai-compatible',
              baseUrl: chosen.baseUrl,
              apiKey: '',
              model:
                  chosen.defaultImageModel ??
                  'black-forest-labs/FLUX.1-schnell',
            )
          : null,
      createdAt: now,
      updatedAt: now,
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ConnectionProfileEditorScreen(
          initial: draft,
          presetHint: chosen,
          isNew: true,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ConnectionProfile profile,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除连接方案'),
        content: Text('确定删除「${profile.name}」吗？该操作无法撤销。'),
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
    if (confirmed == true && context.mounted) {
      await context.read<AppState>().deleteProfile(profile.id);
      if (context.mounted) showLunaSnack(context, '已删除连接方案「${profile.name}」');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final profiles = state.profiles;
    final activeId = state.activeProfile?.id;
    final auxProfile = state.auxiliaryProfile;
    final auxId = state.auxiliaryProfileId;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '多 API 连接方案',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openPresetPicker(context),
            icon: Icon(Icons.add_rounded, color: theme.accent),
            label: Text(
              '新建方案',
              style: TextStyle(
                color: theme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            borderColor: theme.accentSecondary.withValues(alpha: 0.35),
            child: Row(
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: theme.accentSecondary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'BYOK 本地直连：API Key 仅保存在本机，直接请求目标大模型接口，不经过任何第三方中转。',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            borderColor: const Color(0xFF10B981).withValues(alpha: 0.38),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: Color(0xFF10B981),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '轻量副模型（辅助任务省钱槽）',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    if (auxProfile != null)
                      TextButton(
                        onPressed: () async {
                          await state.setAuxiliaryProfile(null);
                          if (context.mounted) {
                            showLunaSnack(context, '已取消副模型绑定，恢复跟随主模型');
                          }
                        },
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(
                          '恢复跟随主模型',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  auxProfile != null
                      ? '当前绑定：${auxProfile.name}（${auxProfile.model.isEmpty ? "未指定模型" : auxProfile.model}）${auxProfile.hasApiKey ? "" : " · 待填 Key，暂回退主模型"}'
                      : '当前未单独绑定：剧情总结、事件羁绊、行动选项与软重置摘要默认跟随主模型。可在下方方案一键指定便宜小模型降本提速。',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '已保存方案 (${profiles.length})',
            subtitle: '点击卡片立即切换当前对话使用的模型连接',
            themePack: theme,
          ),
          const SizedBox(height: 12),
          if (profiles.isEmpty)
            LunaGlassCard(
              themePack: theme,
              onTap: () => _openPresetPicker(context),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    '暂无连接方案，点击右上角「新建方案」快速接入 DeepSeek / OpenAI / Claude / Gemini 等',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                  ),
                ),
              ),
            )
          else
            ...profiles.map((p) {
              final isActive = p.id == activeId;
              final isAux = p.id == auxId;
              final presetMatch = state.allProviderPresets
                  .where((pr) => pr.key == p.presetKey)
                  .firstOrNull;
              return LunaGlassCard(
                themePack: theme,
                margin: const EdgeInsets.only(bottom: 12),
                borderColor: isActive
                    ? theme.accent.withValues(alpha: 0.72)
                    : null,
                onTap: () async {
                  await state.setActiveProfile(p.id);
                  if (context.mounted) {
                    showLunaSnack(context, '已切换到「${p.name}」');
                  }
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
                            color:
                                (isActive ? theme.accent : theme.textSecondary)
                                    .withValues(alpha: 0.16),
                          ),
                          child: Icon(
                            _providerIcon(p.provider),
                            color: isActive
                                ? theme.accent
                                : theme.textSecondary,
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
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: theme.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isActive) ...[
                                    const SizedBox(width: 8),
                                    LunaBadge(
                                      label: '主模型',
                                      color: theme.accent,
                                      icon: Icons.check_circle_rounded,
                                    ),
                                  ],
                                  if (isAux) ...[
                                    const SizedBox(width: 6),
                                    const LunaBadge(
                                      label: '副模型',
                                      color: Color(0xFF10B981),
                                      icon: Icons.bolt_rounded,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                p.model.isEmpty ? '未指定模型' : p.model,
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
                        IconButton(
                          tooltip: '编辑',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _ConnectionProfileEditorScreen(
                                  initial: p,
                                  presetHint: presetMatch,
                                  isNew: false,
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.edit_rounded,
                            color: theme.accent,
                            size: 20,
                          ),
                        ),
                        if (profiles.length > 1)
                          IconButton(
                            tooltip: '删除',
                            onPressed: () => _confirmDelete(context, p),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFEF4444),
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        LunaBadge(
                          label: _providerLabel(p.provider),
                          color: theme.accentSecondary,
                        ),
                        LunaBadge(
                          label: p.hasApiKey ? 'Key 已配置' : '待填写 Key',
                          color: p.hasApiKey
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                          icon: p.hasApiKey
                              ? Icons.vpn_key_rounded
                              : Icons.warning_amber_rounded,
                        ),
                        if (p.imageGen?.enabled == true)
                          LunaBadge(
                            label: '生图: ${p.imageGen!.model.split('/').last}',
                            color: const Color(0xFFEC4899),
                            icon: Icons.brush_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            await state.setAuxiliaryProfile(
                              isAux ? null : p.id,
                            );
                            if (context.mounted) {
                              showLunaSnack(
                                context,
                                isAux
                                    ? '已取消「${p.name}」的副模型绑定'
                                    : '已将「${p.name}」设为轻量副模型（用于摘要与建议）',
                              );
                            }
                          },
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          icon: Icon(
                            isAux ? Icons.bolt_rounded : Icons.bolt_outlined,
                            size: 16,
                            color: isAux
                                ? const Color(0xFF10B981)
                                : theme.textSecondary,
                          ),
                          label: Text(
                            isAux ? '取消副模型' : '设为副模型',
                            style: TextStyle(
                              fontSize: 12,
                              color: isAux
                                  ? const Color(0xFF10B981)
                                  : theme.textSecondary,
                              fontWeight: isAux
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 8),
          LunaSectionHeader(
            title: '快速添加内置服务商预设',
            subtitle: '8 大主流接口一键预填 Base URL 与默认模型',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.allProviderPresets.map((preset) {
              return ActionChip(
                avatar: Icon(
                  _providerIcon(preset.provider),
                  size: 15,
                  color: theme.accent,
                ),
                label: Text(
                  preset.name,
                  style: TextStyle(fontSize: 12, color: theme.textPrimary),
                ),
                backgroundColor: theme.bgSurface.withValues(alpha: 0.8),
                side: BorderSide(color: theme.accent.withValues(alpha: 0.25)),
                onPressed: () {
                  final now = DateTime.now().millisecondsSinceEpoch;
                  final draft = ConnectionProfile(
                    id: 'prof_${const Uuid().v4()}',
                    name: preset.name,
                    provider: preset.provider,
                    baseUrl: preset.baseUrl,
                    model: preset.defaultModel,
                    presetKey: preset.key,
                    imageGen: preset.supportsImageGen
                        ? ImageGenConfig(
                            enabled: true,
                            provider: preset.key == 'siliconflow'
                                ? 'siliconflow'
                                : 'openai-compatible',
                            baseUrl: preset.baseUrl,
                            model:
                                preset.defaultImageModel ??
                                'black-forest-labs/FLUX.1-schnell',
                          )
                        : null,
                    createdAt: now,
                    updatedAt: now,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ConnectionProfileEditorScreen(
                        initial: draft,
                        presetHint: preset,
                        isNew: true,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ConnectionProfileEditorScreen extends StatefulWidget {
  final ConnectionProfile initial;
  final ProviderPreset? presetHint;
  final bool isNew;

  const _ConnectionProfileEditorScreen({
    required this.initial,
    this.presetHint,
    required this.isNew,
  });

  @override
  State<_ConnectionProfileEditorScreen> createState() =>
      _ConnectionProfileEditorScreenState();
}

class _ConnectionProfileEditorScreenState
    extends State<_ConnectionProfileEditorScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _baseUrlCtrl;
  late final TextEditingController _apiKeyCtrl;
  late final TextEditingController _modelCtrl;

  late final TextEditingController _imgBaseUrlCtrl;
  late final TextEditingController _imgApiKeyCtrl;
  late final TextEditingController _imgModelCtrl;

  late ProviderType _provider;
  late bool _imageGenEnabled;
  late String _imgProvider;
  late String _imgSize;

  bool _obscureKey = true;
  bool _obscureImgKey = true;
  bool _fetchingModels = false;
  bool _testing = false;
  ConnectionTestResult? _testResult;
  List<String> _fetchedModels = [];

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _provider = p.provider;
    _nameCtrl = TextEditingController(text: p.name);
    _baseUrlCtrl = TextEditingController(text: p.baseUrl);
    _apiKeyCtrl = TextEditingController(text: p.apiKey);
    _modelCtrl = TextEditingController(text: p.model);

    final img = p.imageGen ?? const ImageGenConfig();
    _imageGenEnabled = p.imageGen?.enabled ?? false;
    _imgProvider = img.provider;
    _imgSize = img.defaultSize;
    _imgBaseUrlCtrl = TextEditingController(text: img.baseUrl);
    _imgApiKeyCtrl = TextEditingController(text: img.apiKey);
    _imgModelCtrl = TextEditingController(text: img.model);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _baseUrlCtrl.dispose();
    _apiKeyCtrl.dispose();
    _modelCtrl.dispose();
    _imgBaseUrlCtrl.dispose();
    _imgApiKeyCtrl.dispose();
    _imgModelCtrl.dispose();
    super.dispose();
  }

  ConnectionProfile _buildDraft() {
    return widget.initial.copyWith(
      name: _nameCtrl.text.trim().isEmpty ? '未命名方案' : _nameCtrl.text.trim(),
      provider: _provider,
      baseUrl: _baseUrlCtrl.text.trim(),
      apiKey: _apiKeyCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      imageGen: ImageGenConfig(
        enabled: _imageGenEnabled,
        provider: _imgProvider,
        baseUrl: _imgBaseUrlCtrl.text.trim(),
        apiKey: _imgApiKeyCtrl.text.trim(),
        model: _imgModelCtrl.text.trim(),
        defaultSize: _imgSize,
      ),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> _fetchModels() async {
    setState(() => _fetchingModels = true);
    try {
      final models = await context.read<AppState>().fetchModelsForProfile(
        _buildDraft(),
      );
      if (!mounted) return;
      setState(() => _fetchedModels = models);
      if (models.isEmpty) {
        showLunaSnack(context, '接口未返回模型列表，可手动输入模型 ID');
      } else {
        await _showModelPickerSheet(models);
      }
    } catch (e) {
      if (mounted) {
        showLunaSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _fetchingModels = false);
    }
  }

  Future<void> _showModelPickerSheet(List<String> models) async {
    final theme = context.read<AppState>().activeTheme;
    var query = '';
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = query.isEmpty
                ? models
                : models
                      .where(
                        (m) => m.toLowerCase().contains(query.toLowerCase()),
                      )
                      .toList();
            return Container(
              height: MediaQuery.of(ctx).size.height * 0.72,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: theme.bgSurface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.textSecondary.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '选择模型（共 ${models.length} 个）',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      decoration: lunaInputDecoration(
                        theme,
                        hintText: '搜索模型名称...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: theme.textSecondary,
                          size: 18,
                        ),
                        dense: true,
                      ),
                      onChanged: (v) => setModalState(() => query = v.trim()),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, idx) {
                          final m = filtered[idx];
                          final active = m == _modelCtrl.text.trim();
                          return ListTile(
                            dense: true,
                            title: Text(
                              m,
                              style: TextStyle(
                                color: active
                                    ? theme.accent
                                    : theme.textPrimary,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                            trailing: active
                                ? Icon(
                                    Icons.check_rounded,
                                    color: theme.accent,
                                    size: 18,
                                  )
                                : null,
                            onTap: () => Navigator.of(ctx).pop(m),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _modelCtrl.text = selected);
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _testResult = null;
    });
    try {
      final res = await context.read<AppState>().testProfileConnection(
        _buildDraft(),
      );
      if (!mounted) return;
      setState(() {
        _testResult = res;
        if (res.models.isNotEmpty) {
          _fetchedModels = res.models;
        }
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save({bool activate = false}) async {
    if (_baseUrlCtrl.text.trim().isEmpty) {
      showLunaSnack(context, '请填写 API Base URL', isError: true);
      return;
    }
    final saved = _buildDraft();
    final state = context.read<AppState>();
    await state.saveProfile(saved);
    if (activate || widget.isNew) {
      await state.setActiveProfile(saved.id);
    }
    if (!mounted) return;
    showLunaSnack(context, '已保存连接方案「${saved.name}」');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppState>().activeTheme;
    final suggested = widget.presetHint?.suggestedModels ?? const <String>[];

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          widget.isNew ? '新建连接方案' : '编辑连接方案',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _save(),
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
          LunaSectionHeader(title: '基础对话模型配置', themePack: theme),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 14),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '方案名称',
                    hintText: '例如：DeepSeek 生产环境',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '协议类型',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ProviderType.values.map((pt) {
                    final selected = _provider == pt;
                    return ChoiceChip(
                      label: Text(_providerLabel(pt)),
                      selected: selected,
                      onSelected: (_) => setState(() => _provider = pt),
                      selectedColor: theme.accent.withValues(alpha: 0.24),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected ? theme.accent : theme.textPrimary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _baseUrlCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: 'Base URL',
                    hintText: 'https://api.deepseek.com/v1',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apiKeyCtrl,
                  obscureText: _obscureKey,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: 'API Key',
                    hintText: widget.presetHint?.apiKeyPlaceholder ?? 'sk-...',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                      icon: Icon(
                        _obscureKey
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: theme.textSecondary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _modelCtrl,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: lunaInputDecoration(
                          theme,
                          labelText: '模型 ID (Model)',
                          hintText: 'deepseek-chat / gpt-4o-mini...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _fetchingModels ? null : _fetchModels,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.accent.withValues(alpha: 0.2),
                        foregroundColor: theme.accent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _fetchingModels
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.accent,
                              ),
                            )
                          : const Icon(Icons.cloud_download_outlined, size: 16),
                      label: const Text(
                        '拉取模型',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (suggested.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: suggested.map((m) {
                      return ActionChip(
                        label: Text(
                          m,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textPrimary,
                          ),
                        ),
                        onPressed: () => setState(() => _modelCtrl.text = m),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _testing ? null : _testConnection,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.accentSecondary,
                          side: BorderSide(
                            color: theme.accentSecondary.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _testing
                            ? SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.accentSecondary,
                                ),
                              )
                            : const Icon(Icons.network_check_rounded, size: 18),
                        label: Text(_testing ? '正在测速...' : '测试连接'),
                      ),
                    ),
                    if (_fetchedModels.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _showModelPickerSheet(_fetchedModels),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.accent,
                          side: BorderSide(
                            color: theme.accent.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: Text('列表 (${_fetchedModels.length})'),
                      ),
                    ],
                  ],
                ),
                if (_testResult != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          (_testResult!.ok
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444))
                              .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            (_testResult!.ok
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFEF4444))
                                .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _testResult!.ok
                              ? Icons.check_circle_rounded
                              : Icons.error_outline_rounded,
                          size: 18,
                          color: _testResult!.ok
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_testResult!.message} (${_testResult!.latencyMs} ms)',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: 'BYOK AI 生图接口配置',
            subtitle: '用于创作工坊角色立绘绘制（支持硅基流动 Flux / OpenAI Images）',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '启用 BYOK 立绘生图',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '关闭时仍可使用本地相册与内置立绘模板',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary),
                  ),
                  value: _imageGenEnabled,
                  activeThumbColor: theme.accent,
                  onChanged: (v) => setState(() => _imageGenEnabled = v),
                ),
                if (_imageGenEnabled) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('硅基流动 Flux'),
                        selected: _imgProvider == 'siliconflow',
                        onSelected: (_) {
                          setState(() {
                            _imgProvider = 'siliconflow';
                            if (_imgBaseUrlCtrl.text.trim().isEmpty) {
                              _imgBaseUrlCtrl.text =
                                  'https://api.siliconflow.cn/v1';
                            }
                            if (_imgModelCtrl.text.trim().isEmpty ||
                                _imgModelCtrl.text == 'dall-e-3') {
                              _imgModelCtrl.text =
                                  'black-forest-labs/FLUX.1-schnell';
                            }
                          });
                        },
                      ),
                      ChoiceChip(
                        label: const Text('OpenAI 兼容 Images'),
                        selected: _imgProvider != 'siliconflow',
                        onSelected: (_) {
                          setState(() {
                            _imgProvider = 'openai-compatible';
                            if (_imgModelCtrl.text.contains('FLUX')) {
                              _imgModelCtrl.text = 'dall-e-3';
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _imgBaseUrlCtrl,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '生图 Base URL（留空复用上方对话 Base URL）',
                      hintText: 'https://api.siliconflow.cn/v1',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _imgApiKeyCtrl,
                    obscureText: _obscureImgKey,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '生图 API Key（留空自动复用上方对话 Key）',
                      hintText: 'sk-...',
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _obscureImgKey = !_obscureImgKey),
                        icon: Icon(
                          _obscureImgKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: theme.textSecondary,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _imgModelCtrl,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '生图模型 ID',
                      hintText: 'black-forest-labs/FLUX.1-schnell 或 dall-e-3',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children:
                        const [
                          'black-forest-labs/FLUX.1-schnell',
                          'Kwai-Kolors/Kolors',
                          'gpt-image-1',
                          'dall-e-3',
                        ].map((m) {
                          return ActionChip(
                            label: Text(
                              m.split('/').last,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.textPrimary,
                              ),
                            ),
                            onPressed: () =>
                                setState(() => _imgModelCtrl.text = m),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['768x1024', '720x1280', '1024x1024', '1024x1536']
                        .map((s) {
                          return ChoiceChip(
                            label: Text(
                              s,
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: _imgSize == s,
                            onSelected: (_) => setState(() => _imgSize = s),
                          );
                        })
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          LunaGradientButton(
            label: '保存并设为当前启用方案',
            icon: Icons.save_rounded,
            themePack: theme,
            onPressed: () => _save(activate: true),
          ),
        ],
      ),
    );
  }
}

IconData _providerIcon(ProviderType type) {
  switch (type) {
    case ProviderType.anthropic:
      return Icons.auto_awesome_rounded;
    case ProviderType.gemini:
      return Icons.diamond_outlined;
    case ProviderType.openaiCompatible:
      return Icons.bolt_rounded;
  }
}

String _providerLabel(ProviderType type) {
  switch (type) {
    case ProviderType.anthropic:
      return 'Anthropic 原生';
    case ProviderType.gemini:
      return 'Gemini 原生';
    case ProviderType.openaiCompatible:
      return 'OpenAI 兼容';
  }
}
