import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/profile/luna_glass_ui.dart';
import '../widgets/studio/ai_draft_dialog.dart';
import '../widgets/studio/portrait_picker_sheet.dart';

const List<String> kStudioCategories = [
  '古风',
  '科幻',
  '都市',
  '奇幻',
  '校园',
  '悬疑',
  '原创',
];

class CreateStudioScreen extends StatefulWidget {
  const CreateStudioScreen({super.key, this.onOpenCharacterChat});

  final void Function(String characterId)? onOpenCharacterChat;

  @override
  State<CreateStudioScreen> createState() => _CreateStudioScreenState();
}

class _CreateStudioScreenState extends State<CreateStudioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _publicIntroCtrl = TextEditingController();
  final _tagInputCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _personalityCtrl = TextEditingController();
  final _scenarioCtrl = TextEditingController();
  final _firstMesCtrl = TextEditingController();
  final _systemPromptCtrl = TextEditingController();
  final _postHistoryCtrl = TextEditingController();
  final _mesExampleCtrl = TextEditingController();
  final _creatorNotesCtrl = TextEditingController();
  final _imagePromptCtrl = TextEditingController();

  final List<TextEditingController> _altGreetingCtrls = [];
  final List<String> _tags = [];
  final Set<String> _selectedWorldBookIds = {};

  String _category = '原创';
  String _portraitPath = kBundledPortraits.first.assetPath;
  String _imageAspectRatio = '9:16';
  bool _showImageGenPanel = false;
  bool _showAdvanced = false;
  bool _isImporting = false;
  bool _isGeneratingImage = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _publicIntroCtrl.dispose();
    _tagInputCtrl.dispose();
    _descCtrl.dispose();
    _personalityCtrl.dispose();
    _scenarioCtrl.dispose();
    _firstMesCtrl.dispose();
    _systemPromptCtrl.dispose();
    _postHistoryCtrl.dispose();
    _mesExampleCtrl.dispose();
    _creatorNotesCtrl.dispose();
    _imagePromptCtrl.dispose();
    for (final c in _altGreetingCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _nameCtrl.clear();
      _taglineCtrl.clear();
      _publicIntroCtrl.clear();
      _tagInputCtrl.clear();
      _descCtrl.clear();
      _personalityCtrl.clear();
      _scenarioCtrl.clear();
      _firstMesCtrl.clear();
      _systemPromptCtrl.clear();
      _postHistoryCtrl.clear();
      _mesExampleCtrl.clear();
      _creatorNotesCtrl.clear();
      _imagePromptCtrl.clear();
      for (final c in _altGreetingCtrls) {
        c.dispose();
      }
      _altGreetingCtrls.clear();
      _tags.clear();
      _selectedWorldBookIds.clear();
      _category = '原创';
      _portraitPath = kBundledPortraits.first.assetPath;
    });
  }

  void _applyDraft(LunaCharacter draft) {
    setState(() {
      _nameCtrl.text = draft.name;
      if (draft.category != null && kStudioCategories.contains(draft.category)) {
        _category = draft.category!;
      } else {
        _category = '原创';
      }
      _taglineCtrl.text = draft.tagline ?? '';
      _publicIntroCtrl.text = draft.publicIntro;
      _descCtrl.text = draft.description;
      _personalityCtrl.text = draft.personality;
      _scenarioCtrl.text = draft.scenario;
      _firstMesCtrl.text = draft.firstMes;
      _systemPromptCtrl.text = draft.systemPrompt;
      _postHistoryCtrl.text = draft.postHistoryInstructions;
      _mesExampleCtrl.text = draft.mesExample;
      _creatorNotesCtrl.text = draft.creatorNotes;

      _tags
        ..clear()
        ..addAll(draft.tags);

      for (final c in _altGreetingCtrls) {
        c.dispose();
      }
      _altGreetingCtrls.clear();
      for (final g in draft.alternateGreetings) {
        _altGreetingCtrls.add(TextEditingController(text: g));
      }

      final imgPrompt = draft.extensions['luna_image_prompt']?.toString();
      if (imgPrompt != null && imgPrompt.trim().isNotEmpty) {
        _imagePromptCtrl.text = imgPrompt.trim();
        _showImageGenPanel = true;
      }

      // Match a fitting bundled portrait as initial visual preview by category
      final matchedIdx = kStudioCategories.indexOf(_category);
      if (matchedIdx >= 0 && matchedIdx < kBundledPortraits.length) {
        _portraitPath = kBundledPortraits[matchedIdx].assetPath;
      }
    });
  }

  Future<void> _importCharacterCard() async {
    setState(() => _isImporting = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['png', 'json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.first;
      final ext = (picked.extension ?? '').toLowerCase();
      final bytes = picked.bytes ?? (picked.path != null ? await File(picked.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) {
        if (mounted) showLunaSnack(context, '无法读取所选文件内容', isError: true);
        return;
      }

      if (!mounted) return;
      final appState = context.read<AppState>();
      final LunaCharacter imported;
      if (ext == 'png') {
        imported = await appState.importCharacterPngBytes(bytes);
      } else {
        final rawJson = utf8.decode(bytes, allowMalformed: true);
        imported = await appState.importCharacterJson(rawJson);
      }

      if (!mounted) return;
      await _showCreatedSuccessSheet(
        imported,
        title: '角色卡导入成功',
        subtitle: imported.characterBook != null && imported.characterBook!.entries.isNotEmpty
            ? '已解析 SillyTavern V2 角色卡（含 ${imported.characterBook!.entries.length} 条内置世界书）'
            : '已通过 ${appState.isRustLoaded ? 'Rust Core' : 'Dart 引擎'} 解析并保存至角色库',
      );
    } catch (e) {
      if (mounted) {
        showLunaSnack(context, '导入角色卡失败: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _openAiDraftDialog() async {
    final theme = context.read<AppState>().activeTheme;
    final draft = await showAiDraftDialog(context, themePack: theme);
    if (draft == null || !mounted) return;
    _applyDraft(draft);
    showLunaSnack(context, '已生成「${draft.name}」的完整设定，可继续微调或直接保存');
  }

  Future<void> _pickLocalPortrait() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      if (!mounted) return;
      final savedPath = await context.read<AppState>().repository.saveMediaBytes(bytes, extension: ext);
      if (!mounted) return;
      setState(() => _portraitPath = savedPath);
      showLunaSnack(context, '已从相册导入立绘');
    } catch (e) {
      if (mounted) showLunaSnack(context, '选择图片失败: $e', isError: true);
    }
  }

  Future<void> _pickBundledPortrait() async {
    final theme = context.read<AppState>().activeTheme;
    final chosen = await showBundledPortraitPicker(
      context,
      themePack: theme,
      currentAsset: _portraitPath,
    );
    if (chosen != null && mounted) {
      setState(() => _portraitPath = chosen);
    }
  }

  Future<void> _generatePortraitImage() async {
    var prompt = _imagePromptCtrl.text.trim();
    if (prompt.isEmpty) {
      final parts = <String>[
        if (_nameCtrl.text.trim().isNotEmpty) _nameCtrl.text.trim(),
        _category,
        if (_descCtrl.text.trim().isNotEmpty) _descCtrl.text.trim(),
      ];
      if (parts.isEmpty) {
        showLunaSnack(context, '请先填写生图提示词，或先填写角色名称与外貌设定', isError: true);
        return;
      }
      prompt = 'anime cinematic character portrait, vertical composition, detailed lighting, ${parts.join(', ')}';
      _imagePromptCtrl.text = prompt;
    }

    setState(() => _isGeneratingImage = true);
    try {
      final res = await context.read<AppState>().generateCharacterImage(
            prompt,
            aspectRatio: _imageAspectRatio,
          );
      final best = res.bestDisplayPath;
      if (best == null || best.isEmpty) {
        throw Exception('生图接口未返回有效图片路径');
      }
      if (!mounted) return;
      setState(() => _portraitPath = best);
      showLunaSnack(context, 'AI 立绘生成完成并已保存到本地');
    } catch (e) {
      if (mounted) {
        showLunaSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingImage = false);
    }
  }

  void _addTagFromInput() {
    final raw = _tagInputCtrl.text.trim();
    if (raw.isEmpty) return;
    final parts = raw.split(RegExp(r'[,，\s]+')).map((e) => e.trim()).where((e) => e.isNotEmpty);
    setState(() {
      for (final t in parts) {
        if (!_tags.contains(t)) {
          _tags.add(t);
        }
      }
      _tagInputCtrl.clear();
    });
  }

  void _addAlternateGreeting() {
    setState(() {
      _altGreetingCtrls.add(TextEditingController());
    });
  }

  void _removeAlternateGreeting(int index) {
    setState(() {
      final ctrl = _altGreetingCtrls.removeAt(index);
      ctrl.dispose();
    });
  }

  Future<void> _saveCharacter() async {
    if (!_formKey.currentState!.validate()) {
      showLunaSnack(context, '请完善必填项（角色名称）', isError: true);
      return;
    }
    setState(() => _isSaving = true);
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final altGreetings = _altGreetingCtrls
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final character = LunaCharacter(
        id: 'char_${const Uuid().v4()}',
        name: _nameCtrl.text.trim(),
        category: _category,
        tagline: _taglineCtrl.text.trim().isEmpty ? null : _taglineCtrl.text.trim(),
        tags: List<String>.from(_tags),
        description: _descCtrl.text.trim(),
        personality: _personalityCtrl.text.trim(),
        scenario: _scenarioCtrl.text.trim(),
        firstMes: _firstMesCtrl.text.trim(),
        alternateGreetings: altGreetings,
        systemPrompt: _systemPromptCtrl.text.trim(),
        postHistoryInstructions: _postHistoryCtrl.text.trim(),
        mesExample: _mesExampleCtrl.text.trim(),
        creatorNotes: _creatorNotesCtrl.text.trim(),
        creator: context.read<AppState>().activePersona.name,
        avatar: _portraitPath,
        cover: _portraitPath,
        worldBookIds: _selectedWorldBookIds.toList(),
        extensions: {
          if (_imagePromptCtrl.text.trim().isNotEmpty) 'luna_image_prompt': _imagePromptCtrl.text.trim(),
          if (_publicIntroCtrl.text.trim().isNotEmpty)
            'luna_public_intro': _publicIntroCtrl.text.trim(),
        },
        createdAt: now,
        updatedAt: now,
        isBuiltin: false,
      );

      await context.read<AppState>().saveCharacter(character);
      if (!mounted) return;
      await _showCreatedSuccessSheet(
        character,
        title: '角色创建成功',
        subtitle: '已保存至你的本地角色库，随时可以开启沉浸式互动剧情',
      );
    } catch (e) {
      if (mounted) showLunaSnack(context, '保存失败: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showCreatedSuccessSheet(
    LunaCharacter character, {
    required String title,
    required String subtitle,
  }) async {
    final theme = context.read<AppState>().activeTheme;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: LunaPortraitImage(
                        path: character.displayCover,
                        fallbackName: character.name,
                        themePack: theme,
                        width: 60,
                        height: 80,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LunaBadge(
                            label: title,
                            color: const Color(0xFF10B981),
                            icon: Icons.check_circle_rounded,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            character.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: theme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: TextStyle(fontSize: 12, color: theme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                LunaGradientButton(
                  label: '立即开始对话',
                  icon: Icons.chat_bubble_rounded,
                  themePack: theme,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    widget.onOpenCharacterChat?.call(character.id);
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _resetForm();
                    },
                    child: Text(
                      '清空并继续创作新角色',
                      style: TextStyle(color: theme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = appState.activeTheme;

    return LunaAmbientScaffold(
      themePack: theme,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '创作工坊',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            Text(
              '酒馆 V2 角色卡兼容 · AI 辅助捏人 · BYOK 立绘',
              style: TextStyle(fontSize: 11, color: theme.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '重置表单',
            onPressed: _resetForm,
            icon: Icon(Icons.refresh_rounded, color: theme.textSecondary),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: [
            _buildQuickActionsRow(theme, appState),
            const SizedBox(height: 18),
            LunaSectionHeader(
              title: '角色立绘与视觉预览',
              subtitle: '支持 BYOK AI 生图、本地相册上传或内置精绘模板',
              themePack: theme,
            ),
            const SizedBox(height: 12),
            _buildPortraitSection(theme, appState),
            const SizedBox(height: 22),
            LunaSectionHeader(
              title: '核心身份档案',
              subtitle: '星野式引导设定，让角色拥有独特灵魂',
              themePack: theme,
            ),
            const SizedBox(height: 12),
            _buildIdentityCard(theme),
            const SizedBox(height: 20),
            LunaSectionHeader(
              title: '人设与剧情开场',
              subtitle: '支持 {{char}} 与 {{user}} 宏变量',
              themePack: theme,
            ),
            const SizedBox(height: 12),
            _buildStoryCard(theme),
            const SizedBox(height: 20),
            LunaSectionHeader(
              title: '多开场白 (Alternate Greetings)',
              subtitle: '进入聊天时可左右切换不同开场剧情分支',
              themePack: theme,
              trailing: TextButton.icon(
                onPressed: _addAlternateGreeting,
                icon: Icon(Icons.add_circle_outline_rounded, size: 16, color: theme.accent),
                label: Text('新增开场白', style: TextStyle(color: theme.accent, fontSize: 12)),
              ),
            ),
            const SizedBox(height: 8),
            _buildAlternateGreetingsCard(theme),
            const SizedBox(height: 20),
            LunaSectionHeader(
              title: '绑定世界书 (World Info)',
              subtitle: '对话触发关键词时由 Rust 引擎自动注入设定',
              themePack: theme,
            ),
            const SizedBox(height: 10),
            _buildWorldBookBindingCard(theme, appState.worldBooks),
            const SizedBox(height: 20),
            _buildAdvancedCard(theme),
            const SizedBox(height: 24),
            LunaGradientButton(
              label: _isSaving ? '正在保存角色卡...' : '创建角色并入驻酒馆',
              icon: Icons.auto_fix_high_rounded,
              loading: _isSaving,
              themePack: theme,
              height: 52,
              onPressed: _saveCharacter,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsRow(ThemePack theme, AppState appState) {
    return Row(
      children: [
        Expanded(
          child: LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            borderColor: theme.accentSecondary.withValues(alpha: 0.35),
            onTap: _isImporting ? null : _importCharacterCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.accentSecondary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _isImporting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.accentSecondary,
                              ),
                            )
                          : Icon(Icons.upload_file_rounded, color: theme.accentSecondary, size: 18),
                    ),
                    const Spacer(),
                    LunaBadge(
                      label: appState.isRustLoaded ? 'Rust V2' : 'ST V2',
                      color: theme.accentSecondary,
                      fontSize: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '导入酒馆角色卡',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '一键导入 PNG / JSON',
                  style: TextStyle(fontSize: 11, color: theme.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LunaGlassCard(
            themePack: theme,
            padding: const EdgeInsets.all(14),
            borderColor: theme.accent.withValues(alpha: 0.40),
            onTap: _openAiDraftDialog,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.auto_awesome_rounded, color: theme.accent, size: 18),
                    ),
                    const Spacer(),
                    LunaBadge(label: 'LLM 灵感', color: theme.accent, fontSize: 10),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'AI 一句话捏人',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '自动补全人设与开场白',
                  style: TextStyle(fontSize: 11, color: theme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitSection(ThemePack theme, AppState appState) {
    final previewName = _nameCtrl.text.trim().isEmpty ? '新角色预览' : _nameCtrl.text.trim();
    final previewTagline = _taglineCtrl.text.trim().isEmpty ? '9:16 沉浸式立绘封面' : _taglineCtrl.text.trim();
    final activeImgModel = appState.activeProfile?.imageGen?.model ?? 'black-forest-labs/FLUX.1-schnell';

    return LunaGlassCard(
      themePack: theme,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 9:16 rounded glass portrait card
              SizedBox(
                width: 116,
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.accent.withValues(alpha: 0.45),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.accent.withValues(alpha: 0.22),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.5),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          LunaPortraitImage(
                            path: _portraitPath,
                            fallbackName: previewName,
                            themePack: theme,
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.56),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 26, 8, 8),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Color(0xE6090B14)],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    previewName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    previewTagline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_isGeneratingImage)
                            Container(
                              color: Colors.black.withValues(alpha: 0.55),
                              child: const Center(
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PortraitSourceButton(
                      icon: Icons.brush_rounded,
                      title: 'BYOK AI 生图',
                      subtitle: 'Flux / OpenAI Images',
                      color: theme.accent,
                      themePack: theme,
                      active: _showImageGenPanel,
                      onTap: () => setState(() => _showImageGenPanel = !_showImageGenPanel),
                    ),
                    const SizedBox(height: 10),
                    _PortraitSourceButton(
                      icon: Icons.photo_library_rounded,
                      title: '本地相册上传',
                      subtitle: '相册原图持久化保存',
                      color: theme.accentSecondary,
                      themePack: theme,
                      onTap: _pickLocalPortrait,
                    ),
                    const SizedBox(height: 10),
                    _PortraitSourceButton(
                      icon: Icons.collections_bookmark_rounded,
                      title: '内置精绘模板',
                      subtitle: '6 套高质立绘即刻选用',
                      color: const Color(0xFFF59E0B),
                      themePack: theme,
                      onTap: _pickBundledPortrait,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showImageGenPanel) ...[
            const SizedBox(height: 14),
            Divider(color: theme.textSecondary.withValues(alpha: 0.16), height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, size: 15, color: theme.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'AI 立绘绘制（模型：$activeImgModel）',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _imagePromptCtrl,
              maxLines: 3,
              minLines: 2,
              style: TextStyle(color: theme.textPrimary, fontSize: 13),
              decoration: lunaInputDecoration(
                theme,
                labelText: '画面提示词 (Prompt)',
                hintText: '英文效果更佳，如：silver haired swordsman in snow, moonlight, anime illustration...',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ...['9:16', '3:4', '1:1'].map((ratio) {
                  final selected = _imageAspectRatio == ratio;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(ratio),
                      selected: selected,
                      onSelected: (_) => setState(() => _imageAspectRatio = ratio),
                      selectedColor: theme.accent.withValues(alpha: 0.25),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected ? theme.accent : theme.textSecondary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                }),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isGeneratingImage ? null : _generatePortraitImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: _isGeneratingImage
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_fix_high_rounded, size: 16),
                  label: Text(_isGeneratingImage ? '绘制中...' : '生成立绘'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIdentityCard(ThemePack theme) {
    return LunaGlassCard(
      themePack: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameCtrl,
            style: TextStyle(color: theme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
            decoration: lunaInputDecoration(
              theme,
              labelText: '角色名称 *',
              hintText: '例如：塞拉菲娜、林汐、星见夜...',
              prefixIcon: Icon(Icons.badge_rounded, color: theme.accent, size: 18),
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) => (v == null || v.trim().isEmpty) ? '请填写角色名称' : null,
          ),
          const SizedBox(height: 14),
          Text(
            '题材分类',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kStudioCategories.map((cat) {
              final selected = _category == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _category = cat),
                selectedColor: theme.accent.withValues(alpha: 0.24),
                side: BorderSide(
                  color: selected
                      ? theme.accent
                      : theme.textSecondary.withValues(alpha: 0.2),
                ),
                labelStyle: TextStyle(
                  fontSize: 12,
                  color: selected ? theme.accent : theme.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _taglineCtrl,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '一句话简介 (Tagline)',
              hintText: '展示在发现页卡片上的金句或钩子',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagInputCtrl,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13),
                  decoration: lunaInputDecoration(
                    theme,
                    labelText: '角色标签 (Tags)',
                    hintText: '输入标签后点添加（支持逗号分隔）',
                    dense: true,
                  ),
                  onSubmitted: (_) => _addTagFromInput(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addTagFromInput,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accent.withValues(alpha: 0.2),
                  foregroundColor: theme.accent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('添加'),
              ),
            ],
          ),
          if (_tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _tags.map((tag) {
                return InputChip(
                  label: Text('#$tag', style: TextStyle(fontSize: 12, color: theme.textPrimary)),
                  deleteIconColor: theme.textSecondary,
                  onDeleted: () => setState(() => _tags.remove(tag)),
                  backgroundColor: theme.accent.withValues(alpha: 0.12),
                  side: BorderSide(color: theme.accent.withValues(alpha: 0.28)),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStoryCard(ThemePack theme) {
    return LunaGlassCard(
      themePack: theme,
      child: Column(
        children: [
          TextField(
            controller: _publicIntroCtrl,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '公开简介（仅展示，不发给 AI）',
              hintText: '展示在发现页与聊天开场顶部，可避免剧透隐藏设定；留空则自动回退',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _descCtrl,
            maxLines: 5,
            minLines: 3,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '隐藏人设（驱动 AI 演绎 · Description）',
              hintText: '外貌特征、身份背景、经历、能力、秘密与习惯（真正发送给模型）...',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _personalityCtrl,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '性格特质与语态 (Personality)',
              hintText: '例如：冷静克制、外冷内热、习惯用简短而带点调侃的语气说话...',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _scenarioCtrl,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '剧情场景设定 (Scenario)',
              hintText: '你与 {{char}} 相遇的时间、地点、氛围与当前事件背景...',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _firstMesCtrl,
            maxLines: 6,
            minLines: 3,
            style: TextStyle(color: theme.textPrimary, fontSize: 14),
            decoration: lunaInputDecoration(
              theme,
              labelText: '第一句开场白 (First Greeting)',
              hintText: '角色主动发起对话的第一幕，建议包含 （动作神态）与“对白”...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlternateGreetingsCard(ThemePack theme) {
    if (_altGreetingCtrls.isEmpty) {
      return LunaGlassCard(
        themePack: theme,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: _addAlternateGreeting,
        child: Row(
          children: [
            Icon(Icons.swipe_rounded, color: theme.textSecondary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '暂无备选开场白，点击添加多线开局（聊天中可左右滑动切换）',
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
            ),
            Icon(Icons.add_rounded, color: theme.accent),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(_altGreetingCtrls.length, (i) {
        return LunaGlassCard(
          themePack: theme,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  LunaBadge(label: '备选开场 #${i + 1}', color: theme.accentSecondary),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _removeAlternateGreeting(i),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _altGreetingCtrls[i],
                maxLines: 4,
                minLines: 2,
                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                decoration: lunaInputDecoration(
                  theme,
                  hintText: '输入另一条世界线的开场白...',
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildWorldBookBindingCard(ThemePack theme, List<WorldInfoBook> books) {
    return LunaGlassCard(
      themePack: theme,
      child: books.isEmpty
          ? Text(
              '当前还没有世界书，可在「我的 -> 世界书中心」创建或导入 SillyTavern Lorebook JSON。',
              style: TextStyle(fontSize: 12, color: theme.textSecondary),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: books.map((book) {
                final selected = _selectedWorldBookIds.contains(book.id);
                return FilterChip(
                  label: Text('${book.name} (${book.entries.length}条)'),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedWorldBookIds.add(book.id);
                      } else {
                        _selectedWorldBookIds.remove(book.id);
                      }
                    });
                  },
                  selectedColor: theme.accent.withValues(alpha: 0.24),
                  checkmarkColor: theme.accent,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: selected ? theme.accent : theme.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildAdvancedCard(ThemePack theme) {
    return LunaGlassCard(
      themePack: theme,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _showAdvanced = !_showAdvanced),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, color: theme.accent, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '进阶酒馆指令 (System Prompt / Post-History)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary,
                          ),
                        ),
                        Text(
                          '角色专属系统指令、越狱后置提示、对话示例与作者备注',
                          style: TextStyle(fontSize: 11, color: theme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _showAdvanced ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    color: theme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_showAdvanced)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  TextField(
                    controller: _systemPromptCtrl,
                    maxLines: 4,
                    minLines: 2,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '角色专属 System Prompt',
                      hintText: '覆盖或补充默认主系统提示词（留空则使用当前预设）',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _postHistoryCtrl,
                    maxLines: 3,
                    minLines: 2,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '后置指令 (Post-History Instructions)',
                      hintText: '追加在聊天历史末尾的文风或叙事规范',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _mesExampleCtrl,
                    maxLines: 4,
                    minLines: 2,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '对话示例 (Example Dialogue)',
                      hintText: '<START>\n{{user}}: ...\n{{char}}: ...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _creatorNotesCtrl,
                    maxLines: 2,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13),
                    decoration: lunaInputDecoration(
                      theme,
                      labelText: '作者备注 (Creator Notes)',
                      hintText: '不会注入给模型，仅用于角色卡说明与归档',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PortraitSourceButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final ThemePack themePack;
  final bool active;
  final VoidCallback onTap;

  const _PortraitSourceButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.themePack,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? color.withValues(alpha: 0.18)
                : (themePack.isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.03)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? color.withValues(alpha: 0.6)
                  : (themePack.isDark
                      ? Colors.white.withValues(alpha: 0.09)
                      : Colors.black.withValues(alpha: 0.08)),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: themePack.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: themePack.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: themePack.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
