import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../profile/luna_glass_ui.dart';

const List<String> kInspirationIdeas = [
  '雨夜便利店里失忆的赛博少女，手里攥着半张发光的记忆芯片',
  '隐居雪山剑阁的毒舌白发师尊，嘴硬心软却总在暗中护短',
  '民国旧书店里专门回收「遗憾」的怪谈收藏家，带着金丝眼镜',
  '在末日列车餐车里经营深夜食堂的神秘列车长，擅长调制梦境茶',
];

/// Interactive dialog / bottom sheet for 1-sentence AI character generation.
Future<LunaCharacter?> showAiDraftDialog(BuildContext context, {required ThemePack themePack}) {
  return showModalBottomSheet<LunaCharacter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AiDraftSheet(themePack: themePack),
  );
}

class _AiDraftSheet extends StatefulWidget {
  final ThemePack themePack;

  const _AiDraftSheet({required this.themePack});

  @override
  State<_AiDraftSheet> createState() => _AiDraftSheetState();
}

class _AiDraftSheetState extends State<_AiDraftSheet> {
  final _ideaCtrl = TextEditingController();
  bool _generating = false;
  String? _error;

  @override
  void dispose() {
    _ideaCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final idea = _ideaCtrl.text.trim();
    if (idea.isEmpty) {
      setState(() => _error = '请输入一句角色灵感，或点选下方示例灵感');
      return;
    }
    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final appState = context.read<AppState>();
      final draft = await appState.generateCharacterDraft(idea);
      if (!mounted) return;
      Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themePack;
    final state = context.watch<AppState>();
    final profile = state.activeProfile;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(colors: [theme.accent, theme.accentSecondary]),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI 一句话辅助捏人',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary,
                          ),
                        ),
                        Text(
                          profile != null && profile.hasApiKey
                              ? '将使用当前方案：${profile.name} (${profile.model})'
                              : '尚未配置 API Key，请先在「我的 -> 模型连接」填写',
                          style: TextStyle(fontSize: 12, color: theme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _generating ? null : () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: theme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _ideaCtrl,
                maxLines: 3,
                minLines: 2,
                enabled: !_generating,
                style: TextStyle(color: theme.textPrimary, fontSize: 14),
                decoration: lunaInputDecoration(
                  theme,
                  labelText: '描述你的角色灵感',
                  hintText: '例如：雨夜便利店里失忆的赛博少女，外冷内热，总在寻找一首老歌...',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '灵感示例（点击填入）',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kInspirationIdeas.map((sample) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _generating ? null : () => setState(() => _ideaCtrl.text = sample),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.accent.withValues(alpha: 0.28)),
                      ),
                      child: Text(
                        sample,
                        style: TextStyle(fontSize: 12, color: theme.textPrimary),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              LunaGradientButton(
                label: _generating ? '正在编织人设与开场白...' : '生成完整角色设定',
                icon: Icons.bolt_rounded,
                loading: _generating,
                themePack: theme,
                onPressed: _generate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
