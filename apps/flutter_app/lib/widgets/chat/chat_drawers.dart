import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../plugins/plugins.dart';
import '../../state/app_state.dart';
import '../../theme/glass_widgets.dart';
import '../../theme/luna_theme.dart';

/// Compact frosted-glass sheet to switch API Connection Profiles mid-chat.
Future<void> showApiQuickSwitcherSheet({
  required BuildContext context,
  required VoidCallback onOpenApiSettings,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Consumer<AppState>(
        builder: (ctx, state, _) {
          final pack = state.activeTheme;
          final profiles = state.profiles;
          final activeId = state.activeProfile?.id;

          return _GlassSheetShell(
            themePack: pack,
            title: '切换模型连接',
            subtitle: '随时在对话中热切换 DeepSeek / OpenAI / Claude / Gemini 等配置',
            trailing: TextButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                onOpenApiSettings();
              },
              icon: const Icon(Icons.settings_rounded, size: 16),
              label: const Text('管理连接'),
            ),
            child: profiles.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Icon(Icons.cloud_off_rounded, size: 36, color: pack.textSecondary),
                        const SizedBox(height: 10),
                        Text('尚未配置任何模型连接', style: TextStyle(color: pack.textSecondary)),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onOpenApiSettings();
                          },
                          icon: const Icon(Icons.key_rounded, size: 18),
                          label: const Text('前往配置 API Key'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: profiles.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final p = profiles[index];
                      final selected = p.id == activeId;
                      return GlassCard(
                        themePack: pack,
                        blur: 10,
                        borderRadius: BorderRadius.circular(16),
                        color: selected
                            ? pack.accent.withValues(alpha: 0.2)
                            : LunaTheme.glassFillColor(pack, alpha: 0.45),
                        borderColor: selected
                            ? pack.accent.withValues(alpha: 0.65)
                            : LunaTheme.glassBorderColor(pack),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        onTap: () async {
                          await state.setActiveProfile(p.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.hasApiKey
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFFFBBF24),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                      color: pack.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${p.model.isNotEmpty ? p.model : "未指定模型"} · ${p.hasApiKey ? "已填 Key" : "待填 API Key"}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: pack.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(Icons.check_circle_rounded, color: pack.accent, size: 20),
                          ],
                        ),
                      );
                    },
                  ),
          );
        },
      );
    },
  );
}

/// Multi-Session & Story Branch Drawer for the active character.
Future<void> showSessionBranchSheet({
  required BuildContext context,
  required LunaCharacter character,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Consumer<AppState>(
        builder: (ctx, state, _) {
          final pack = state.activeTheme;
          final sessions = state.sessionsForCharacter(character.id);
          final activeId = state.activeSession?.id;

          return _GlassSheetShell(
            themePack: pack,
            title: '对话篇章与剧情分支',
            subtitle: '${character.name} · 共 ${sessions.length} 条时间线',
            trailing: FilledButton.icon(
              onPressed: () async {
                final greetingIdx = await _pickGreetingIndexIfMultiple(ctx, character, pack);
                if (greetingIdx == null) return;
                await state.createNewSession(character.id, greetingIndex: greetingIdx);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('新篇章'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Export bar for active session
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final data = await state.exportActiveChatJsonl();
                          if (data == null || !ctx.mounted) return;
                          await _shareOrCopyExport(ctx, data, '${character.name}_chat.jsonl');
                        },
                        icon: const Icon(Icons.data_object_rounded, size: 16),
                        label: const Text('导出 JSONL'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final data = await state.exportActiveChatTxt();
                          if (data == null || !ctx.mounted) return;
                          await _shareOrCopyExport(ctx, data, '${character.name}_chat.txt');
                        },
                        icon: const Icon(Icons.description_outlined, size: 16),
                        label: const Text('导出 TXT'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (sessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Text('暂无历史篇章', style: TextStyle(color: pack.textSecondary)),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * 0.48,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: sessions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (_, idx) {
                        final s = sessions[idx];
                        final selected = s.id == activeId;
                        final isBranch = s.extra['parentSessionId'] != null;

                        return GlassCard(
                          themePack: pack,
                          blur: 10,
                          borderRadius: BorderRadius.circular(16),
                          color: selected
                              ? pack.accent.withValues(alpha: 0.2)
                              : LunaTheme.glassFillColor(pack, alpha: 0.48),
                          borderColor: selected
                              ? pack.accent.withValues(alpha: 0.65)
                              : LunaTheme.glassBorderColor(pack),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          onTap: () async {
                            await state.selectSession(s.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Row(
                            children: [
                              Icon(
                                isBranch ? Icons.account_tree_rounded : Icons.forum_rounded,
                                size: 19,
                                color: selected ? pack.accent : pack.textSecondary,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            s.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: pack.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isBranch) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: pack.accentSecondary.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              '分支',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: pack.accentSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (s.lastMessagePreview != null && s.lastMessagePreview!.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        s.lastMessagePreview!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12, color: pack.textSecondary),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: '重命名',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.edit_outlined, size: 17, color: pack.textSecondary),
                                onPressed: () => _showRenameSessionDialog(ctx, state, s),
                              ),
                              IconButton(
                                tooltip: '删除篇章',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent.shade100),
                                onPressed: () async {
                                  await state.deleteSession(s.id);
                                  if (state.activeSession == null &&
                                      state.sessionsForCharacter(character.id).isEmpty) {
                                    await state.createNewSession(character.id);
                                  } else if (state.activeSession == null) {
                                    await state.selectSession(state.sessionsForCharacter(character.id).first.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Story Memory Book Drawer (`luna.story-memory`).
Future<void> showStoryMemorySheet({
  required BuildContext context,
  required LunaCharacter character,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StoryMemorySheetBody(character: character),
  );
}

class _StoryMemorySheetBody extends StatefulWidget {
  final LunaCharacter character;
  const _StoryMemorySheetBody({required this.character});

  @override
  State<_StoryMemorySheetBody> createState() => _StoryMemorySheetBodyState();
}

class _StoryMemorySheetBodyState extends State<_StoryMemorySheetBody> {
  bool _summarizing = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pack = state.activeTheme;
    final memories = state.memoriesForCharacter(widget.character.id);

    return _GlassSheetShell(
      themePack: pack,
      title: '剧情记忆本',
      subtitle: '已启用 ${memories.where((m) => m.enabled).length} / ${memories.length} 条 · 自动注入上下文',
      trailing: IconButton(
        tooltip: '手动添加记忆',
        icon: Icon(Icons.add_circle_outline_rounded, color: pack.accent),
        onPressed: () => _showAddMemoryDialog(context, state, widget.character),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1-Click AI Summary CTA
          Container(
            decoration: BoxDecoration(
              gradient: LunaTheme.accentGradient(pack),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: pack.accent.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _summarizing
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        setState(() => _summarizing = true);
                        final entry = await state.summarizeActiveChatToMemory();
                        if (!mounted) return;
                        setState(() => _summarizing = false);
                        if (entry != null) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('已将当前剧情总结写入记忆本')),
                          );
                        } else if (state.lastError != null) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(state.lastError!)),
                          );
                        }
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_summarizing)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      else
                        const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _summarizing ? '正在 AI 总结剧情...' : 'AI 总结当前剧情写入记忆',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (memories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  Icon(Icons.auto_stories_outlined, size: 36, color: pack.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    '还没有记录剧情记忆\n点击上方一键 AI 总结，或右上角手动添加关键约定',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: pack.textSecondary, height: 1.5),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.46),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: memories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (_, idx) {
                  final m = memories[idx];
                  return GlassCard(
                    themePack: pack,
                    blur: 10,
                    borderRadius: BorderRadius.circular(16),
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: m.enabled ? pack.textPrimary : pack.textSecondary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: pack.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '权重 ${m.importance}',
                                style: TextStyle(fontSize: 10.5, color: pack.accent, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Switch.adaptive(
                              value: m.enabled,
                              onChanged: (_) => state.toggleMemory(m.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          m.content,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: m.enabled
                                ? pack.textPrimary.withValues(alpha: 0.88)
                                : pack.textSecondary.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => state.deleteMemory(m.id),
                              icon: Icon(Icons.delete_outline_rounded, size: 15, color: Colors.redAccent.shade100),
                              label: Text('删除', style: TextStyle(fontSize: 12, color: Colors.redAccent.shade100)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Reply Inspiration bottom sheet (`luna.reply-inspiration`).
Future<void> showReplyInspirationSheet({
  required BuildContext context,
  required ValueChanged<String> onFillInput,
  required ValueChanged<String> onSendImmediately,
}) async {
  final state = context.read<AppState>();
  if (state.replySuggestions.isEmpty && !state.isGeneratingSuggestions) {
    state.generateReplySuggestions();
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Consumer<AppState>(
        builder: (ctx, st, _) {
          final pack = st.activeTheme;
          final suggestions = st.replySuggestions;
          final loading = st.isGeneratingSuggestions;

          return _GlassSheetShell(
            themePack: pack,
            title: '灵感回复助手',
            subtitle: '结合当前氛围为你构思 3 种不同推进方向',
            trailing: TextButton.icon(
              onPressed: loading ? null : () => st.generateReplySuggestions(),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('换一批'),
            ),
            child: loading
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 34),
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: pack.accent, strokeWidth: 2.4),
                        const SizedBox(height: 12),
                        Text('正在捕捉剧情灵感...', style: TextStyle(color: pack.textSecondary)),
                      ],
                    ),
                  )
                : suggestions.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Column(
                          children: [
                            Text('暂时没有生成灵感，请检查模型连接后重试', style: TextStyle(color: pack.textSecondary)),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () => st.generateReplySuggestions(),
                              child: const Text('重新生成'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: suggestions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final text = suggestions[idx];
                          final styleLabels = ['温柔推进', '机智试探', '戏剧转折'];
                          final badge = idx < styleLabels.length ? styleLabels[idx] : '灵感 ${idx + 1}';

                          return GlassCard(
                            themePack: pack,
                            blur: 10,
                            borderRadius: BorderRadius.circular(16),
                            padding: const EdgeInsets.all(13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: pack.accent.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    badge,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: pack.accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  text,
                                  style: TextStyle(
                                    fontSize: 13.8,
                                    height: 1.52,
                                    color: pack.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        onFillInput(text);
                                      },
                                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                                      label: const Text('填入编辑'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        textStyle: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton.icon(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        onSendImmediately(text);
                                      },
                                      icon: const Icon(Icons.send_rounded, size: 15),
                                      label: const Text('直接发送'),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        textStyle: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          );
        },
      );
    },
  );
}

/// Character Dossier & Linked World Info Sheet.
Future<void> showCharacterInfoSheet({
  required BuildContext context,
  required LunaCharacter character,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final state = ctx.watch<AppState>();
      final pack = state.activeTheme;
      final session = state.activeSession;
      final linkedIds = <String>{...character.worldBookIds, ...?session?.worldBookIds};
      final books = state.worldBooks.where((b) => linkedIds.contains(b.id)).toList();

      return _GlassSheetShell(
        themePack: pack,
        title: character.name,
        subtitle: character.tagline ?? (character.category ?? '角色档案'),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.65),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PortraitImage(
                      source: character.displayCover,
                      fallbackLabel: character.name,
                      width: 82,
                      height: 112,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (character.category != null && character.category!.isNotEmpty)
                                _MiniBadge(label: character.category!, color: pack.accent),
                              ...character.tags.take(5).map(
                                    (t) => _MiniBadge(
                                      label: '#$t',
                                      color: pack.accentSecondary,
                                    ),
                                  ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (character.creator.isNotEmpty)
                            Text(
                              '创作者：${character.creator}',
                              style: TextStyle(fontSize: 12, color: pack.textSecondary),
                            ),
                          Text(
                            '开场白：${character.allGreetings.length} 个 · 世界书：${books.length} 本',
                            style: TextStyle(fontSize: 12, color: pack.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (character.description.trim().isNotEmpty)
                  _InfoSection(title: '角色设定', body: character.description, pack: pack),
                if (character.personality.trim().isNotEmpty)
                  _InfoSection(title: '性格特征', body: character.personality, pack: pack),
                if (character.scenario.trim().isNotEmpty)
                  _InfoSection(title: '故事场景', body: character.scenario, pack: pack),
                if (character.creatorNotes.trim().isNotEmpty)
                  _InfoSection(title: '作者说明', body: character.creatorNotes, pack: pack),
                if (books.isNotEmpty || character.characterBook != null) ...[
                  Text(
                    '关联世界书 (Lorebook)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: pack.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...books.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        themePack: pack,
                        blur: 8,
                        borderRadius: BorderRadius.circular(14),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.menu_book_rounded, size: 16, color: pack.accent),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    b.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                      color: pack.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${b.entries.length} 词条',
                                  style: TextStyle(fontSize: 11.5, color: pack.textSecondary),
                                ),
                              ],
                            ),
                            if (b.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                b.description,
                                style: TextStyle(fontSize: 12, color: pack.textSecondary, height: 1.45),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (character.characterBook != null)
                    GlassCard(
                      themePack: pack,
                      blur: 8,
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.auto_stories_rounded, size: 16, color: pack.accentSecondary),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              character.characterBook!.name ?? '角色内置设定书',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                color: pack.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${character.characterBook!.entries.length} 词条',
                            style: TextStyle(fontSize: 11.5, color: pack.textSecondary),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Message Context Action Sheet (Edit, Regenerate, Branch, Rewind, Copy, Delete + Plugin slots).
Future<void> showMessageActionsSheet({
  required BuildContext context,
  required ChatMessage message,
  required bool isLatestAssistant,
  required List<PluginSlotRegistration> pluginSlots,
  required void Function(PluginSlotRegistration slot, ChatMessage message) onPluginAction,
}) async {
  final state = context.read<AppState>();
  final pack = state.activeTheme;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return _GlassSheetShell(
        themePack: pack,
        title: message.role == 'user' ? '我的消息操作' : '角色消息操作',
        subtitle: '编辑内容、创建剧情分支或回溯时间线',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionTile(
              icon: Icons.edit_rounded,
              label: '编辑消息',
              pack: pack,
              onTap: () {
                Navigator.pop(ctx);
                _showEditMessageDialog(context, state, message);
              },
            ),
            if (message.role == 'assistant' && isLatestAssistant)
              _ActionTile(
                icon: Icons.refresh_rounded,
                label: '重新生成一条回复',
                pack: pack,
                onTap: () {
                  Navigator.pop(ctx);
                  state.regenerateLastResponse();
                },
              ),
            _ActionTile(
              icon: Icons.account_tree_rounded,
              label: '从此楼层创建剧情分支',
              pack: pack,
              onTap: () async {
                Navigator.pop(ctx);
                final branched = await state.branchFromMessage(message.id);
                if (branched != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('已创建并切换至分支「${branched.title}」')),
                  );
                }
              },
            ),
            _ActionTile(
              icon: Icons.history_rounded,
              label: '回溯至此楼层（删除后续对话）',
              pack: pack,
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    title: const Text('确认回溯时间线？'),
                    content: const Text('将保留此楼层及之前的消息，移除后续所有对话内容。如需保留原线，请先创建分支。'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('取消')),
                      FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('确认回溯')),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await state.rewindToMessage(message.id);
                }
              },
            ),
            _ActionTile(
              icon: Icons.copy_rounded,
              label: '复制全文',
              pack: pack,
              onTap: () async {
                Navigator.pop(ctx);
                await Clipboard.setData(ClipboardData(text: message.activeContent));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已复制到剪贴板')),
                  );
                }
              },
            ),
            ...pluginSlots.map(
              (slot) => _ActionTile(
                icon: resolvePluginSlotIcon(slot.icon),
                label: slot.title,
                subtitle: slot.description,
                pack: pack,
                accentColor: pack.accentSecondary,
                onTap: () {
                  Navigator.pop(ctx);
                  onPluginAction(slot, message);
                },
              ),
            ),
            _ActionTile(
              icon: Icons.delete_outline_rounded,
              label: '删除此条消息',
              pack: pack,
              accentColor: Colors.redAccent.shade100,
              onTap: () async {
                Navigator.pop(ctx);
                await state.deleteMessage(message.id);
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showEditMessageDialog(
  BuildContext context,
  AppState state,
  ChatMessage message,
) async {
  final controller = TextEditingController(text: message.activeContent);
  final saved = await showDialog<String>(
    context: context,
    builder: (dCtx) => AlertDialog(
      title: const Text('编辑消息'),
      content: SizedBox(
        width: double.maxFinite,
        child: TextField(
          controller: controller,
          maxLines: 10,
          minLines: 4,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入修改后的消息内容...'),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('取消')),
        FilledButton(
          onPressed: () => Navigator.pop(dCtx, controller.text),
          child: const Text('保存修改'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (saved != null && saved.trim().isNotEmpty) {
    await state.editMessage(message.id, saved);
  }
}

Future<void> _showAddMemoryDialog(
  BuildContext context,
  AppState state,
  LunaCharacter character,
) async {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();
  double importance = 7;

  final ok = await showDialog<bool>(
    context: context,
    builder: (dCtx) => StatefulBuilder(
      builder: (dCtx, setState) => AlertDialog(
        title: const Text('手动记录剧情记忆'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: '记忆标题', hintText: '例如：寒竹峰雪夜约定'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentCtrl,
                maxLines: 5,
                minLines: 3,
                decoration: const InputDecoration(
                  labelText: '记忆内容',
                  hintText: '描述重要事件、约定、道具或关系变化...',
                ),
              ),
              const SizedBox(height: 12),
              Text('注入优先级：${importance.round()} / 10', style: const TextStyle(fontSize: 12.5)),
              Slider(
                value: importance,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => setState(() => importance = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, true),
            child: const Text('保存记忆'),
          ),
        ],
      ),
    ),
  );

  if (ok == true && contentCtrl.text.trim().isNotEmpty) {
    final now = DateTime.now().millisecondsSinceEpoch;
    await state.saveMemory(
      StoryMemoryEntry(
        id: 'mem_${const Uuid().v4()}',
        characterId: character.id,
        sessionId: state.activeSession?.id,
        title: titleCtrl.text.trim().isEmpty ? '${character.name} · 手动记忆' : titleCtrl.text.trim(),
        content: contentCtrl.text.trim(),
        tags: const ['手动记录'],
        enabled: true,
        importance: importance.round(),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
  titleCtrl.dispose();
  contentCtrl.dispose();
}

Future<void> _showRenameSessionDialog(
  BuildContext context,
  AppState state,
  ChatSession session,
) async {
  final ctrl = TextEditingController(text: session.title);
  final next = await showDialog<String>(
    context: context,
    builder: (dCtx) => AlertDialog(
      title: const Text('重命名篇章'),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: const InputDecoration(hintText: '输入新篇章名称'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('取消')),
        FilledButton(onPressed: () => Navigator.pop(dCtx, ctrl.text), child: const Text('保存')),
      ],
    ),
  );
  ctrl.dispose();
  if (next != null && next.trim().isNotEmpty) {
    await state.renameSession(session.id, next);
  }
}

Future<int?> _pickGreetingIndexIfMultiple(
  BuildContext context,
  LunaCharacter character,
  ThemePack pack,
) async {
  final greetings = character.allGreetings;
  if (greetings.length <= 1) return 0;

  return showDialog<int>(
    context: context,
    builder: (dCtx) => AlertDialog(
      title: const Text('选择开场白'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: greetings.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, idx) {
            final preview = greetings[idx]
                .replaceAll(RegExp(r'```[\s\S]*?```'), '')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pop(dCtx, idx),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: pack.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pack.accent.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      idx == 0 ? '默认开场白' : '备用开场白 #${idx + 1}',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: pack.accent),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: pack.textSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('取消')),
      ],
    ),
  );
}

Future<void> _shareOrCopyExport(BuildContext context, String data, String filename) async {
  try {
    await Share.share(data, subject: filename);
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: data));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已复制 $filename 内容到剪贴板')),
      );
    }
  }
}

class _GlassSheetShell extends StatelessWidget {
  final ThemePack themePack;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const _GlassSheetShell({
    required this.themePack,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              color: themePack.bgSurface.withValues(alpha: themePack.isDark ? 0.90 : 0.95),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: LunaTheme.glassBorderColor(themePack, alpha: 0.22)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: themePack.textSecondary.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w700,
                                color: themePack.textPrimary,
                              ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: TextStyle(fontSize: 12, color: themePack.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final ThemePack pack;
  final Color? accentColor;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.pack,
    this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = accentColor ?? pack.textPrimary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon, color: c, size: 21),
      title: Text(label, style: TextStyle(color: c, fontSize: 14.5, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null && subtitle!.isNotEmpty
          ? Text(subtitle!, style: TextStyle(fontSize: 11.5, color: pack.textSecondary))
          : null,
      onTap: onTap,
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _MiniBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final String body;
  final ThemePack pack;
  const _InfoSection({required this.title, required this.body, required this.pack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: pack.accent,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: TextStyle(
              fontSize: 13.2,
              height: 1.55,
              color: pack.textPrimary.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}
