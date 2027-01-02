import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// Full-database backup/restore + SillyTavern V2 PNG character export
/// and single-session JSONL / TXT export center.
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _includeApiKeys = false;
  bool _mergeImport = true;
  bool _busy = false;
  String? _selectedCharId;
  String? _selectedSessionId;

  Future<void> _exportFullBackup() async {
    setState(() => _busy = true);
    try {
      final state = context.read<AppState>();
      var raw = await state.exportBackupJson();
      if (!_includeApiKeys) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final profiles = decoded['profiles'];
        if (profiles is List) {
          for (final p in profiles) {
            if (p is Map) {
              p['apiKey'] = '';
              if (p['imageGen'] is Map) {
                (p['imageGen'] as Map)['apiKey'] = '';
              }
            }
          }
        }
        raw = const JsonEncoder.withIndent('  ').convert(decoded);
      }

      final dateTag = DateTime.now().toIso8601String().split('T').first;
      await shareTextAsFile(
        filename: '${AppBrand.backupFilePrefix}_$dateTag.json',
        content: raw,
        subject: '${AppBrand.displayName} 整库数据备份 ($dateTag)',
        mimeType: 'application/json',
      );
      if (mounted) {
        showLunaSnack(
          context,
          _includeApiKeys ? '已导出整库备份（含 API Key，请妥善保管）' : '已安全导出整库备份（已剔除 API Key）',
        );
      }
    } catch (e) {
      if (mounted) showLunaSnack(context, '导出备份失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importFullBackup() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final file = res.files.first;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty || !mounted) return;
      final raw = utf8.decode(bytes, allowMalformed: true);

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(_mergeImport ? '合并导入整库备份' : '覆盖还原整库备份'),
          content: Text(
            _mergeImport
                ? '将以合并模式导入「${file.name}」，同 ID 条目更新，其余保留。是否继续？'
                : '警告：覆盖模式将使用「${file.name}」替换当前本机所有角色、世界书与聊天记录！是否继续？',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('确认导入'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      setState(() => _busy = true);
      await context.read<AppState>().importBackupJson(raw, merge: _mergeImport);
      if (mounted) {
        showLunaSnack(context, '整库备份导入成功，所有集合已刷新');
      }
    } catch (e) {
      if (mounted) showLunaSnack(context, '导入备份失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCharacterPng(LunaCharacter character) async {
    setState(() => _busy = true);
    try {
      final state = context.read<AppState>();
      final avatarPng = await loadAvatarAsPngBytes(character.displayCover);
      final outPngBytes = state.exportCharacterPngBytes(character, avatarPngBytes: avatarPng);
      await shareBytesAsFile(
        filename: '${character.name}_st_v2.png',
        bytes: outPngBytes,
        subject: 'SillyTavern V2 角色卡: ${character.name}',
        mimeType: 'image/png',
      );
      if (mounted) {
        showLunaSnack(
          context,
          '已生成标准 SillyTavern V2 PNG（含嵌入 chara 块，${(outPngBytes.length / 1024).toStringAsFixed(1)} KB）',
        );
      }
    } catch (e) {
      if (mounted) showLunaSnack(context, '导出角色卡 PNG 失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCharacterJson(LunaCharacter character) async {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(character.toCardV2Json());
      await shareTextAsFile(
        filename: '${character.name}_st_v2.json',
        content: jsonStr,
        subject: 'SillyTavern V2 角色卡 JSON: ${character.name}',
        mimeType: 'application/json',
      );
    } catch (e) {
      if (mounted) showLunaSnack(context, '导出角色 JSON 失败: $e', isError: true);
    }
  }

  Future<void> _exportSession(ChatSession session, {required bool asJsonl}) async {
    setState(() => _busy = true);
    try {
      final state = context.read<AppState>();
      final char = state.characters.where((c) => c.id == session.characterId).firstOrNull;
      if (char == null) {
        throw Exception('未找到该会话关联的角色');
      }
      final persona = state.personas.where((p) => p.id == session.personaId).firstOrNull ?? state.activePersona;
      final content = asJsonl
          ? await state.repository.exportChatToJsonl(session: session, character: char, persona: persona)
          : await state.repository.exportChatToTxt(session: session, character: char, persona: persona);
      final ext = asJsonl ? 'jsonl' : 'txt';
      await shareTextAsFile(
        filename: '${char.name}_${session.title}.$ext',
        content: content,
        subject: '${AppBrand.displayName} 会话导出: ${session.title}',
        mimeType: asJsonl ? 'application/x-ndjson' : 'text/plain',
      );
      if (mounted) {
        showLunaSnack(context, '已导出会话为 ${ext.toUpperCase()}');
      }
    } catch (e) {
      if (mounted) showLunaSnack(context, '导出会话失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final characters = state.characters;
    final sessions = state.sessions;

    final selectedChar = characters.where((c) => c.id == _selectedCharId).firstOrNull ??
        (characters.isNotEmpty ? characters.first : null);
    final selectedSession = sessions.where((s) => s.id == _selectedSessionId).firstOrNull ??
        (sessions.isNotEmpty ? sessions.first : null);

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '数据备份与酒馆导入导出',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          // Overview Stats
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LunaBadge(label: '角色 ${characters.length}', color: theme.accent),
                LunaBadge(label: '世界书 ${state.worldBooks.length}', color: theme.accentSecondary),
                LunaBadge(label: '预设 ${state.presets.length}', color: const Color(0xFF10B981)),
                LunaBadge(label: '会话 ${sessions.length}', color: const Color(0xFFF59E0B)),
                LunaBadge(label: '剧情记忆 ${state.memories.length}', color: const Color(0xFFEC4899)),
                LunaBadge(label: '正则 ${state.regexScripts.length}', color: const Color(0xFF6366F1)),
                LunaBadge(label: '外部插件 ${state.externalPlugins.length}', color: const Color(0xFF14B8A6)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LunaSectionHeader(
            title: '整库 JSON 备份与恢复',
            subtitle: '包含角色、世界书、预设、人设、聊天记录、记忆本、正则与插件配置',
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
                    '导出时包含 API Key',
                    style: TextStyle(color: theme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '默认关闭以防备份文件外泄密钥；仅迁移到自己另一台设备时开启',
                    style: TextStyle(color: theme.textSecondary, fontSize: 11),
                  ),
                  value: _includeApiKeys,
                  activeThumbColor: const Color(0xFFF59E0B),
                  onChanged: (v) => setState(() => _includeApiKeys = v),
                ),
                const SizedBox(height: 6),
                LunaGradientButton(
                  label: '导出整库备份 JSON',
                  icon: Icons.cloud_upload_outlined,
                  loading: _busy,
                  themePack: theme,
                  height: 46,
                  onPressed: _busy ? null : _exportFullBackup,
                ),
                const SizedBox(height: 16),
                Divider(color: theme.textSecondary.withValues(alpha: 0.16)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('恢复模式', style: TextStyle(fontSize: 12, color: theme.textSecondary, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    ChoiceChip(
                      label: const Text('合并导入 (安全)', style: TextStyle(fontSize: 11)),
                      selected: _mergeImport,
                      onSelected: (_) => setState(() => _mergeImport = true),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('覆盖还原', style: TextStyle(fontSize: 11)),
                      selected: !_mergeImport,
                      onSelected: (_) => setState(() => _mergeImport = false),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _importFullBackup,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.accentSecondary,
                      side: BorderSide(color: theme.accentSecondary.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('选择备份文件 (.json) 导入恢复'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '单角色导出 SillyTavern V2 PNG',
            subtitle: '调用 ${state.isRustLoaded ? 'Rust Core exportCharacterPng' : 'V2 PNG 编码器'} 写入标准 chara tEXt 块',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: selectedChar == null
                ? Text('暂无角色可导出', style: TextStyle(color: theme.textSecondary))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedChar.id,
                        dropdownColor: theme.bgSurface,
                        style: TextStyle(color: theme.textPrimary, fontSize: 13),
                        decoration: lunaInputDecoration(theme, labelText: '选择要导出的角色', dense: true),
                        items: characters
                            .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (${c.category ?? '原创'})')))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCharId = v),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _busy ? null : () => _exportCharacterPng(selectedChar),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.image_outlined, size: 18),
                              label: const Text('导出 V2 PNG'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy ? null : () => _exportCharacterJson(selectedChar),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.accentSecondary,
                                side: BorderSide(color: theme.accentSecondary.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.data_object_rounded, size: 18),
                              label: const Text('导出 V2 JSON'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          LunaSectionHeader(
            title: '单会话导出 JSONL / TXT',
            subtitle: '兼容 SillyTavern 聊天记录 JSONL 与纯文本剧情实录',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: selectedSession == null
                ? Text(
                    '暂无历史会话可导出，先与任意角色开启一段对话吧。',
                    style: TextStyle(color: theme.textSecondary, fontSize: 12),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedSession.id,
                        dropdownColor: theme.bgSurface,
                        style: TextStyle(color: theme.textPrimary, fontSize: 13),
                        decoration: lunaInputDecoration(theme, labelText: '选择要导出的会话', dense: true),
                        items: sessions
                            .map((s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                    s.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedSessionId = v),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _busy ? null : () => _exportSession(selectedSession, asJsonl: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.code_rounded, size: 18),
                              label: const Text('导出 JSONL'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy ? null : () => _exportSession(selectedSession, asJsonl: false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.accentSecondary,
                                side: BorderSide(color: theme.accentSecondary.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.description_outlined, size: 18),
                              label: const Text('导出 TXT 小说'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
