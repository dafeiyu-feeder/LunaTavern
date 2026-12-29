import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../studio/portrait_picker_sheet.dart';
import 'luna_glass_ui.dart';

/// Multi-Persona manager allowing creation, editing, deletion, avatar selection,
/// and switching the active default Persona (`{{user}}` / `{{persona}}`).
class PersonasScreen extends StatelessWidget {
  const PersonasScreen({super.key});

  Future<void> _openEditor(BuildContext context, {Persona? existing}) async {
    final theme = context.read<AppState>().activeTheme;
    final saved = await showModalBottomSheet<Persona>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PersonaEditorSheet(themePack: theme, existing: existing),
    );
    if (saved == null || !context.mounted) return;

    final state = context.read<AppState>();
    await state.savePersona(saved);
    if (saved.isDefault || existing == null) {
      await state.setActivePersona(saved.id);
    }
    if (context.mounted) {
      showLunaSnack(context, '已保存人设「${saved.name}」');
    }
  }

  Future<void> _confirmDelete(BuildContext context, Persona persona) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除人设'),
        content: Text('确定删除人设「${persona.name}」吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AppState>().deletePersona(persona.id);
      if (context.mounted) showLunaSnack(context, '已删除人设「${persona.name}」');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final personas = state.personas;
    final activeId = state.activePersona.id;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Text(
          '多人设管理 (Persona)',
          style: TextStyle(fontWeight: FontWeight.w800, color: theme.textPrimary),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openEditor(context),
            icon: Icon(Icons.add_rounded, color: theme.accent),
            label: Text('新建人设', style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            borderColor: theme.accent.withValues(alpha: 0.32),
            child: Row(
              children: [
                Icon(Icons.person_pin_rounded, color: theme.accent, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '人设决定了你在故事中扮演的身份（对应 {{user}} 与 {{persona}} 宏）。你可以为不同世界观建立多个身份随时切换。',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '我的人设档案 (${personas.length})',
            subtitle: '点击卡片切换为当前默认人设',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          ...personas.map((p) {
            final isActive = p.id == activeId;
            return LunaGlassCard(
              themePack: theme,
              margin: const EdgeInsets.only(bottom: 12),
              borderColor: isActive ? theme.accent.withValues(alpha: 0.72) : null,
              onTap: () async {
                await state.setActivePersona(p.id);
                if (context.mounted) showLunaSnack(context, '已切换默认人设为「${p.name}」');
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: LunaPortraitImage(
                      path: p.avatar,
                      fallbackName: p.name,
                      themePack: theme,
                      width: 56,
                      height: 56,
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
                                label: '当前使用',
                                color: theme.accent,
                                icon: Icons.check_circle_rounded,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          p.description.isEmpty ? '暂无详细人设描述' : p.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: '编辑',
                        onPressed: () => _openEditor(context, existing: p),
                        icon: Icon(Icons.edit_rounded, color: theme.accent, size: 19),
                      ),
                      if (personas.length > 1)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: '删除',
                          onPressed: () => _confirmDelete(context, p),
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 19),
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

class _PersonaEditorSheet extends StatefulWidget {
  final ThemePack themePack;
  final Persona? existing;

  const _PersonaEditorSheet({required this.themePack, this.existing});

  @override
  State<_PersonaEditorSheet> createState() => _PersonaEditorSheetState();
}

class _PersonaEditorSheetState extends State<_PersonaEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  String? _avatarPath;
  bool _setAsDefault = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _avatarPath = widget.existing?.avatar;
    _setAsDefault = widget.existing?.isDefault ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickGalleryAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      if (!mounted) return;
      final path = await context.read<AppState>().repository.saveMediaBytes(bytes, extension: ext);
      if (!mounted) return;
      setState(() => _avatarPath = path);
    } catch (e) {
      if (mounted) showLunaSnack(context, '选择头像失败: $e', isError: true);
    }
  }

  Future<void> _pickBundledAvatar() async {
    final chosen = await showBundledPortraitPicker(
      context,
      themePack: widget.themePack,
      currentAsset: _avatarPath,
    );
    if (chosen != null && mounted) {
      setState(() => _avatarPath = chosen);
    }
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      showLunaSnack(context, '请填写人设名称', isError: true);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final persona = widget.existing != null
        ? widget.existing!.copyWith(
            name: name,
            description: _descCtrl.text.trim(),
            avatar: _avatarPath,
            isDefault: _setAsDefault,
            updatedAt: now,
          )
        : Persona(
            id: 'persona_${const Uuid().v4()}',
            name: name,
            description: _descCtrl.text.trim(),
            avatar: _avatarPath,
            isDefault: _setAsDefault,
            createdAt: now,
            updatedAt: now,
          );
    Navigator.of(context).pop(persona);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themePack;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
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
                widget.existing == null ? '新建人设档案' : '编辑人设档案',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: theme.textPrimary),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: LunaPortraitImage(
                      path: _avatarPath,
                      fallbackName: _nameCtrl.text.isEmpty ? '旅' : _nameCtrl.text,
                      themePack: theme,
                      width: 68,
                      height: 68,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickGalleryAvatar,
                          icon: const Icon(Icons.photo_library_outlined, size: 16),
                          label: const Text('相册上传', style: TextStyle(fontSize: 12)),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pickBundledAvatar,
                          icon: const Icon(Icons.collections_outlined, size: 16),
                          label: const Text('内置头像', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                style: TextStyle(color: theme.textPrimary, fontSize: 14),
                decoration: lunaInputDecoration(theme, labelText: '人设昵称 ({{user}}) *', hintText: '例如：旅人、林清羽...'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 5,
                minLines: 3,
                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                decoration: lunaInputDecoration(
                  theme,
                  labelText: '人设设定 ({{persona}})',
                  hintText: '描述你的外貌、身份、性格、专长或与角色的关系，将自动注入提示词...',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('保存后立即设为当前人设', style: TextStyle(color: theme.textPrimary, fontSize: 13)),
                value: _setAsDefault,
                activeThumbColor: theme.accent,
                onChanged: (v) => setState(() => _setAsDefault = v),
              ),
              const SizedBox(height: 12),
              LunaGradientButton(
                label: '保存人设',
                icon: Icons.check_rounded,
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
