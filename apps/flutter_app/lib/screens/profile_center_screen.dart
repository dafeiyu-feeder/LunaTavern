import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/contracts/modes.dart';
import '../core/brand.dart';
import '../models/models.dart';
import '../plugins/plugins.dart';
import '../state/app_state.dart';
import '../widgets/profile/backup_screen.dart';
import '../widgets/profile/connection_profiles_screen.dart';
import '../widgets/profile/luna_glass_ui.dart';
import '../widgets/profile/personas_screen.dart';
import '../widgets/profile/plugin_center_screen.dart';
import '../widgets/profile/presets_screen.dart';
import '../widgets/profile/regex_scripts_screen.dart';
import '../widgets/profile/theme_studio_screen.dart';
import '../widgets/profile/world_info_screen.dart';

class ProfileCenterScreen extends StatefulWidget {
  const ProfileCenterScreen({super.key, this.onOpenCharacterChat});

  final void Function(String characterId)? onOpenCharacterChat;

  @override
  State<ProfileCenterScreen> createState() => _ProfileCenterScreenState();
}

class _ProfileCenterScreenState extends State<ProfileCenterScreen> {
  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _openSelfHostedPreviewDialog(AppState state) async {
    final theme = state.activeTheme;
    final urlCtrl = TextEditingController(
      text: state.selfHostedUrl.isNotEmpty ? state.selfHostedUrl : 'https://otherlane.example.com',
    );
    final tokenCtrl = TextEditingController(text: state.selfHostedToken);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgSurface,
        title: Row(
          children: [
            Icon(Icons.dns_rounded, color: theme.accentSecondary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '自部署 ${AppBrand.appName} 后端（接口预留）',
                style: TextStyle(color: theme.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '模式 2 面向自建 Rust ${AppBrand.appName} 服务端（基于统一 DataRepository / SyncProvider 契约），支持多端同步与服务端 API 代理。你可以先预填端点地址，待后端上线后无缝切换。',
                style: TextStyle(color: theme.textSecondary, fontSize: 12, height: 1.45),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlCtrl,
                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                decoration: lunaInputDecoration(theme, labelText: '服务端 Endpoint 预览', hintText: 'https://otherlane.example.com'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tokenCtrl,
                obscureText: true,
                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                decoration: lunaInputDecoration(theme, labelText: '访问令牌 (可选)', hintText: 'Bearer Token'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('关闭')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('保存预配置'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      await state.setSelfHostedConfig(url: urlCtrl.text.trim(), token: tokenCtrl.text.trim());
      if (mounted) showLunaSnack(context, '已保存自部署后端预配置端点');
    }
    urlCtrl.dispose();
    tokenCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final persona = state.activePersona;
    final profile = state.activeProfile;
    final enabledPluginCount = state.plugins.where((p) => p.enabled).length;
    final profileSlots = state.getSlots(PluginSlotName.profileSettings);

    final entries = <_HubEntry>[
      _HubEntry(
        title: '多 API 连接方案',
        subtitle: profile != null
            ? '${profile.name} · ${profile.hasApiKey ? '已就绪' : '待填 Key'}'
            : '8 大服务商模板 + BYOK 生图',
        icon: Icons.hub_rounded,
        color: theme.accent,
        badge: '${state.profiles.length} 方案',
        onTap: () => _push(const ConnectionProfilesScreen()),
      ),
      _HubEntry(
        title: '世界书中心',
        subtitle: 'Lorebook 导入/导出 · 蓝灯与递归',
        icon: Icons.menu_book_rounded,
        color: theme.accentSecondary,
        badge: '${state.worldBooks.length} 本',
        onTap: () => _push(const WorldInfoScreen()),
      ),
      _HubEntry(
        title: 'Chat Completion 预设',
        subtitle: 'Prompt 编排 · 参数 · 预览',
        icon: Icons.tune_rounded,
        color: const Color(0xFF10B981),
        badge: state.globalPreset.name,
        onTap: () => _push(const PresetsScreen()),
      ),
      _HubEntry(
        title: '多人设管理 (Persona)',
        subtitle: '当前扮演：${persona.name}',
        icon: Icons.badge_rounded,
        color: const Color(0xFFF59E0B),
        badge: '${state.personas.length} 人设',
        onTap: () => _push(const PersonasScreen()),
      ),
      _HubEntry(
        title: '正则脚本管理',
        subtitle: 'SillyTavern Regex · 实时沙箱测试',
        icon: Icons.code_rounded,
        color: const Color(0xFF6366F1),
        badge: '${state.regexScripts.length} 条',
        onTap: () => _push(const RegexScriptsScreen()),
      ),
      _HubEntry(
        title: '插件中心',
        subtitle: '内置核心插件 + JSON 外部插件热加载',
        icon: Icons.extension_rounded,
        color: const Color(0xFFEC4899),
        badge: '$enabledPluginCount/${state.plugins.length} 启用',
        onTap: () => _push(const PluginCenterScreen()),
      ),
      _HubEntry(
        title: '主题与外观工坊',
        subtitle: '当前：${theme.name}',
        icon: Icons.palette_rounded,
        color: const Color(0xFF8B5CF6),
        badge: theme.isDark ? '暗夜玻璃' : '琉璃浅色',
        onTap: () => _push(const ThemeStudioScreen()),
      ),
      _HubEntry(
        title: '数据备份与酒馆导入导出',
        subtitle: '整库备份 · V2 PNG 角色卡 · JSONL/TXT',
        icon: Icons.backup_rounded,
        color: const Color(0xFF14B8A6),
        badge: '本地安全',
        onTap: () => _push(const BackupScreen()),
      ),
    ];

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '控制中心',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          IconButton(
            tooltip: '快捷切换明暗主题',
            onPressed: () {
              final nextId = theme.isDark ? kBuiltinLightTheme.id : kBuiltinDarkTheme.id;
              state.setActiveTheme(nextId);
            },
            icon: Icon(
              theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: theme.accent,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
        children: [
          _buildHeroCard(state, theme, persona, profile),
          const SizedBox(height: 14),
          _buildMetricsRow(state, theme, enabledPluginCount),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '三模式运行架构',
            subtitle: '当前纯本地 BYOK 零依赖运行，同时预留自部署与云端接口契约',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          _buildThreeModeCard(state, theme),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '高级能力与酒馆生态',
            subtitle: '全量兼容 SillyTavern 核心资产与高可自定义扩展系统',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          ...entries.map((e) => _buildEntryTile(e, theme)),
          if (profileSlots.isNotEmpty) ...[
            const SizedBox(height: 18),
            LunaSectionHeader(
              title: '插件扩展入口 (profileSettings)',
              subtitle: '由已激活插件注入的控制中心卡片',
              themePack: theme,
            ),
            const SizedBox(height: 10),
            ...profileSlots.map((slot) => LunaGlassCard(
                  themePack: theme,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  onTap: () => _push(const PluginCenterScreen()),
                  child: Row(
                    children: [
                      Icon(Icons.widgets_rounded, color: theme.accentSecondary, size: 20),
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
                                style: TextStyle(fontSize: 11, color: theme.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: theme.textSecondary),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroCard(
    AppState state,
    ThemePack theme,
    Persona persona,
    ConnectionProfile? profile,
  ) {
    final rustActive = state.isRustLoaded;
    final engineColor = rustActive ? const Color(0xFF10B981) : const Color(0xFF38BDF8);
    final engineLabel = rustActive ? 'Rust Core v1.0.0 已激活' : 'Dart 兼容引擎';

    return LunaGlassCard(
      themePack: theme,
      borderColor: theme.accent.withValues(alpha: 0.42),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.accent.withValues(alpha: 0.5), width: 1.4),
                  boxShadow: [
                    BoxShadow(
                      color: theme.accent.withValues(alpha: 0.25),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.5),
                  child: Image.asset(
                    'assets/branding/icon.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: theme.accent,
                      child: const Icon(Icons.nightlight_round, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppBrand.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: theme.textPrimary,
                          ),
                        ),
                        LunaBadge(
                          label: engineLabel,
                          color: engineColor,
                          icon: rustActive ? Icons.memory_rounded : Icons.bolt_rounded,
                          fontSize: 10,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '原 LunaTavern · ${state.engineVersion}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: theme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Active Persona quick chip
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _push(const PersonasScreen()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.accent.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_rounded, size: 14, color: theme.accent),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '人设：${persona.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Active Connection Profile quick pill
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _push(const ConnectionProfilesScreen()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (profile?.hasApiKey == true ? const Color(0xFF10B981) : const Color(0xFFF59E0B))
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: (profile?.hasApiKey == true ? const Color(0xFF10B981) : const Color(0xFFF59E0B))
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        profile?.hasApiKey == true ? Icons.link_rounded : Icons.vpn_key_outlined,
                        size: 14,
                        color: profile?.hasApiKey == true ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          profile != null ? '${profile.name} (${profile.model})' : '点击配置 API 连接',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(AppState state, ThemePack theme, int enabledPlugins) {
    return Row(
      children: [
        _MetricPill(label: '角色卡', value: '${state.characters.length}', color: theme.accent, themePack: theme),
        const SizedBox(width: 8),
        _MetricPill(label: '世界书', value: '${state.worldBooks.length}', color: theme.accentSecondary, themePack: theme),
        const SizedBox(width: 8),
        _MetricPill(label: '插件', value: '$enabledPlugins', color: const Color(0xFFEC4899), themePack: theme),
        const SizedBox(width: 8),
        _MetricPill(label: '会话', value: '${state.sessions.length}', color: const Color(0xFF10B981), themePack: theme),
      ],
    );
  }

  Widget _buildThreeModeCard(AppState state, ThemePack theme) {
    return LunaGlassCard(
      themePack: theme,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          _ModeRow(
            icon: Icons.smartphone_rounded,
            title: '模式 1 · 本地直连模式',
            subtitle: '纯本地 BYOK 直连大模型与原子 JSON 存储，完全离线可用',
            badgeLabel: state.appMode == AppMode.local ? '当前运行中' : '切换至此',
            badgeColor: const Color(0xFF10B981),
            active: state.appMode == AppMode.local,
            themePack: theme,
            onTap: () => state.setAppMode(AppMode.local),
          ),
          Divider(color: theme.textSecondary.withValues(alpha: 0.14), height: 18),
          _ModeRow(
            icon: Icons.dns_rounded,
            title: '模式 2 · 自部署 ${AppBrand.appName} 后端',
            subtitle: state.selfHostedUrl.isNotEmpty
                ? '已预配端点：${state.selfHostedUrl} · 接口已预留，即将推出'
                : '接口已预留，即将推出（点击可预填自建 Rust 服务端地址）',
            badgeLabel: '即将推出',
            badgeColor: theme.accentSecondary,
            active: false,
            themePack: theme,
            onTap: () => _openSelfHostedPreviewDialog(state),
          ),
          Divider(color: theme.textSecondary.withValues(alpha: 0.14), height: 18),
          _ModeRow(
            icon: Icons.cloud_sync_rounded,
            title: '模式 3 · ${AppBrand.communityName}',
            subtitle: '接口已预留，即将推出（跨设备增量同步与角色/插件工坊）',
            badgeLabel: '即将推出',
            badgeColor: theme.accent,
            active: false,
            themePack: theme,
            onTap: () => showLunaSnack(context, '${AppBrand.communityName} 与多端同步接口已预留，敬请期待'),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryTile(_HubEntry entry, ThemePack theme) {
    return LunaGlassCard(
      themePack: theme,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: entry.onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: entry.color.withValues(alpha: 0.16),
              border: Border.all(color: entry.color.withValues(alpha: 0.30)),
            ),
            child: Icon(entry.icon, color: entry.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: theme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 105),
            child: LunaBadge(label: entry.badge, color: entry.color, fontSize: 10),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: theme.textSecondary, size: 20),
        ],
      ),
    );
  }
}

class _HubEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String badge;
  final VoidCallback onTap;

  const _HubEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.badge,
    required this.onTap,
  });
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final ThemePack themePack;

  const _MetricPill({
    required this.label,
    required this.value,
    required this.color,
    required this.themePack,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: LunaGlassCard(
        themePack: themePack,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        borderRadius: 16,
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: themePack.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final Color badgeColor;
  final bool active;
  final ThemePack themePack;
  final VoidCallback onTap;

  const _ModeRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeColor,
    required this.active,
    required this.themePack,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                color: badgeColor.withValues(alpha: active ? 0.22 : 0.12),
              ),
              child: Icon(icon, color: badgeColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: themePack.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      LunaBadge(label: badgeLabel, color: badgeColor, fontSize: 10),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: themePack.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: themePack.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }
}
