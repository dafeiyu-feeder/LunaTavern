import '../../data/catalog.dart';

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
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 36,
                          color: pack.textSecondary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '尚未配置任何模型连接',
                          style: TextStyle(color: pack.textSecondary),
                        ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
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
                              Icon(
                                Icons.check_circle_rounded,
                                color: pack.accent,
                                size: 20,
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
            title: '平行存档位与剧情分支',
            subtitle: '${character.name} · 共 ${sessions.length} 个无限免费存档位',
            trailing: retired(character)
                ? null
                : FilledButton.icon(
                    onPressed: () async {
                      final greetingIdx = await _pickGreetingIndexIfMultiple(
                        ctx,
                        character,
                        pack,
                      );
                      if (greetingIdx == null) return;
                      await state.createNewSession(
                        character.id,
                        greetingIndex: greetingIdx,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('新篇章'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.activeSession?.characterId == character.id &&
                    state.activeMessages.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            final saved = await showCreateSlotDialog(
                              context: ctx,
                              character: character,
                              switchToNew: false,
                            );
                            if (saved != null && ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text('已将当前进度存为平行存档「${saved.title}」'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.bookmark_add_outlined,
                            size: 17,
                          ),
                          label: const Text('存平行存档'),
                        ),
                      ),
                      if (!retired(character)) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () async {
                              final res = await showChatBreakDialog(
                                context: ctx,
                                character: character,
                              );
                              if (res != null && ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      res.summaryMemory != null
                                          ? '已归档旧线并写入终章记忆，开启「${res.session.title}」'
                                          : '已保留全局记忆并开启干净新篇章「${res.session.title}」',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.auto_stories_rounded,
                              size: 17,
                            ),
                            label: const Text('软重置新篇章'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                // Export bar for active session
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final data = await state.exportActiveChatJsonl();
                          if (data == null || !ctx.mounted) return;
                          await _shareOrCopyExport(
                            ctx,
                            data,
                            '${character.name}_chat.jsonl',
                          );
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
                          await _shareOrCopyExport(
                            ctx,
                            data,
                            '${character.name}_chat.txt',
                          );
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
                    child: Text(
                      '暂无历史篇章',
                      style: TextStyle(color: pack.textSecondary),
                    ),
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
                        final isChatBreak =
                            s.extra['chatBreakFromSessionId'] != null;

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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          onTap: () async {
                            await state.selectSession(s.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Row(
                            children: [
                              Icon(
                                isBranch
                                    ? Icons.account_tree_rounded
                                    : Icons.forum_rounded,
                                size: 19,
                                color: selected
                                    ? pack.accent
                                    : pack.textSecondary,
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
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: pack.accentSecondary
                                                  .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              s.extra['inheritSessionMemories'] ==
                                                      false
                                                  ? '干净支线'
                                                  : '平行档',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: pack.accentSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ] else if (isChatBreak) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF10B981)
                                                  .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: const Text(
                                              '软重置续章',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Color(0xFF10B981),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (s.messageCount != null) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            '${s.messageCount}条',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: pack.textSecondary
                                                  .withValues(alpha: 0.8),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (s.slotNote != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        '备注：${s.slotNote!}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: pack.accent.withValues(
                                            alpha: 0.9,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (s.lastMessagePreview != null &&
                                        s.lastMessagePreview!.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        s.lastMessagePreview!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: pack.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: '重命名',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 17,
                                  color: pack.textSecondary,
                                ),
                                onPressed: () =>
                                    _showRenameSessionDialog(ctx, state, s),
                              ),
                              IconButton(
                                tooltip: '删除篇章',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.redAccent.shade100,
                                ),
                                onPressed: () async {
                                  await state.deleteSession(s.id);
                                  if (state.activeSession == null &&
                                      state
                                          .sessionsForCharacter(character.id)
                                          .isEmpty) {
                                    if (retired(character)) {
                                      if (ctx.mounted) {
                                        Navigator.of(ctx)
                                            .popUntil((r) => r.isFirst);
                                      }
                                      return;
                                    }
                                    await state.createNewSession(character.id);
                                  } else if (state.activeSession == null) {
                                    await state.selectSession(
                                      state
                                          .sessionsForCharacter(character.id)
                                          .first
                                          .id,
                                    );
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
    final activeSessionId = state.activeSession?.id;
    final memories = state.memoriesForSession(
      widget.character.id,
      activeSessionId,
    );
    final auxLabel = state.isUsingAuxiliaryProfile
        ? '副模型：${state.effectiveAuxiliaryProfile!.name}'
        : '主模型：${state.effectiveAuxiliaryProfile?.name ?? "未配置"}';

    return _GlassSheetShell(
      themePack: pack,
      title: '剧情记忆本',
      subtitle:
          '本线生效 ${memories.where((m) => m.enabled).length} / ${memories.length} 条 · $auxLabel',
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_summarizing)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        _summarizing
                            ? '正在总结剧情...'
                            : (state.isUsingAuxiliaryProfile
                                  ? '用副模型总结当前剧情写入全局记忆'
                                  : 'AI 总结当前剧情写入全局记忆'),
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
                  Icon(
                    Icons.auto_stories_outlined,
                    size: 36,
                    color: pack.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '还没有记录剧情记忆\n点击上方一键 AI 总结，或右上角手动添加关键约定',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: pack.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.46,
              ),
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
                                  color: m.enabled
                                      ? pack.textPrimary
                                      : pack.textSecondary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: pack.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '权重 ${m.importance}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: pack.accent,
                                  fontWeight: FontWeight.w600,
                                ),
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
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => state.setMemoryGlobalScope(
                                m.id,
                                isGlobal: !m.isGlobal,
                                sessionId: activeSessionId,
                              ),
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (m.isGlobal
                                              ? const Color(0xFF10B981)
                                              : pack.accent)
                                          .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  m.isGlobal ? '全篇章共享' : '仅当前线',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: m.isGlobal
                                        ? const Color(0xFF10B981)
                                        : pack.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            if (m.tags.contains('事件羁绊'))
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: pack.accentSecondary.withValues(
                                    alpha: 0.18,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '事件羁绊',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: pack.accentSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () async {
                                final book = await state
                                    .promoteMemoryToWorldInfo(
                                      m,
                                      keywords: m.tags
                                          .where(
                                            (t) =>
                                                t != '事件羁绊' &&
                                                t != 'AI摘要' &&
                                                t != '手动记录',
                                          )
                                          .toList(),
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('已写入世界书「${book.name}」并绑定角色'),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.menu_book_outlined,
                                size: 15,
                                color: pack.accent,
                              ),
                              label: Text(
                                '写入世界书',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: pack.accent,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => state.deleteMemory(m.id),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 15,
                                color: Colors.redAccent.shade100,
                              ),
                              label: Text(
                                '删除',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.redAccent.shade100,
                                ),
                              ),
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
      final linkedIds = <String>{
        ...character.worldBookIds,
        ...?session?.worldBookIds,
      };
      final books = state.worldBooks
          .where((b) => linkedIds.contains(b.id))
          .toList();

      return _GlassSheetShell(
        themePack: pack,
        title: character.name,
        subtitle: character.tagline ?? (character.category ?? '角色档案'),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.65,
          ),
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
                              if (character.category != null &&
                                  character.category!.isNotEmpty)
                                _MiniBadge(
                                  label: character.category!,
                                  color: pack.accent,
                                ),
                              ...character.tags
                                  .take(5)
                                  .map(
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
                              style: TextStyle(
                                fontSize: 12,
                                color: pack.textSecondary,
                              ),
                            ),
                          Text(
                            '开场白：${character.allGreetings.length} 个 · 世界书：${books.length} 本',
                            style: TextStyle(
                              fontSize: 12,
                              color: pack.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (innerCtx) {
                    final overlay = state.overlayForCharacter(character.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: GlassCard(
                        themePack: pack,
                        blur: 0,
                        borderRadius: BorderRadius.circular(14),
                        color: overlay.isActive
                            ? pack.accent.withValues(alpha: 0.14)
                            : LunaTheme.glassFillColor(pack, alpha: 0.45),
                        borderColor: overlay.isActive
                            ? pack.accent.withValues(alpha: 0.55)
                            : LunaTheme.glassBorderColor(pack),
                        padding: const EdgeInsets.all(12),
                        onTap: () => showCustomOverlaySheet(
                          context: innerCtx,
                          character: character,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.layers_outlined,
                              size: 18,
                              color: overlay.isActive
                                  ? pack.accent
                                  : pack.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '我的专属设定（无损覆盖）',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: pack.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    overlay.isActive
                                        ? overlay.text
                                        : '未启用 · 仅对自己生效，绝不修改原作者角色卡',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: pack.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: pack.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (character.publicIntro.isNotEmpty)
                  _InfoSection(
                    title: '公开简介',
                    body: character.publicIntro,
                    pack: pack,
                  ),
                if (character.description.trim().isNotEmpty)
                  _InfoSection(
                    title: '角色设定',
                    body: character.description,
                    pack: pack,
                  ),
                if (character.personality.trim().isNotEmpty)
                  _InfoSection(
                    title: '性格特征',
                    body: character.personality,
                    pack: pack,
                  ),
                if (character.scenario.trim().isNotEmpty)
                  _InfoSection(
                    title: '故事场景',
                    body: character.scenario,
                    pack: pack,
                  ),
                if (character.creatorNotes.trim().isNotEmpty)
                  _InfoSection(
                    title: '作者说明',
                    body: character.creatorNotes,
                    pack: pack,
                  ),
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
                                Icon(
                                  Icons.menu_book_rounded,
                                  size: 16,
                                  color: pack.accent,
                                ),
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
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: pack.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            if (b.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                b.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: pack.textSecondary,
                                  height: 1.45,
                                ),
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
                          Icon(
                            Icons.auto_stories_rounded,
                            size: 16,
                            color: pack.accentSecondary,
                          ),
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
                            style: TextStyle(
                              fontSize: 11.5,
                              color: pack.textSecondary,
                            ),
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

/// Message Context Action Sheet (Edit, Regenerate, Branch, Bond Select, Rewind, Copy, Delete + Plugin slots).
Future<void> showMessageActionsSheet({
  required BuildContext context,
  required ChatMessage message,
  required bool isLatestAssistant,
  required List<PluginSlotRegistration> pluginSlots,
  required void Function(PluginSlotRegistration slot, ChatMessage message)
  onPluginAction,
  VoidCallback? onStartBondSelect,
}) async {
  final state = context.read<AppState>();
  final pack = state.activeTheme;
  final activeChar = state.activeCharacter;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return _GlassSheetShell(
        themePack: pack,
        title: message.isNarration
            ? '旁白消息操作'
            : (message.role == 'user' ? '我的消息操作' : '角色消息操作'),
        subtitle: '编辑内容、创建平行存档、记入事件羁绊或回溯时间线',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionTile(
              icon: Icons.edit_rounded,
              label: '编辑消息',
              pack: pack,
              onTap: () {
                Navigator.pop(ctx);
                showEditMessageDialog(context, state, message);
              },
            ),
            if (message.role == 'assistant' && isLatestAssistant) ...[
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
                icon: Icons.auto_fix_high_rounded,
                label: '带要求重说（Directed Reroll）',
                subtitle: '输入一句临时导演要求重生成，用完即弃不污染上下文',
                pack: pack,
                accentColor: pack.accent,
                onTap: () async {
                  Navigator.pop(ctx);
                  final directive = await showDirectedRerollDialog(
                    context: context,
                    characterName: activeChar?.name ?? '角色',
                  );
                  if (directive != null && directive.trim().isNotEmpty) {
                    await state.regenerateLastResponse(directive: directive);
                  }
                },
              ),
            ],
            if (onStartBondSelect != null)
              _ActionTile(
                icon: Icons.bookmark_added_outlined,
                label: '多选对话记入「事件羁绊」',
                subtitle: '勾选几轮精彩剧情一键沉淀进长期记忆 / 世界书',
                pack: pack,
                accentColor: pack.accent,
                onTap: () {
                  Navigator.pop(ctx);
                  onStartBondSelect();
                },
              ),
            _ActionTile(
              icon: Icons.account_tree_rounded,
              label: '从此楼层创建剧情分支',
              subtitle: '无损另存为命名平行存档位',
              pack: pack,
              onTap: () async {
                Navigator.pop(ctx);
                if (activeChar != null) {
                  final branched = await showCreateSlotDialog(
                    context: context,
                    character: activeChar,
                    messageId: message.id,
                    switchToNew: true,
                  );
                  if (branched != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('已创建并切换至平行存档「${branched.title}」')),
                    );
                  }
                } else {
                  final branched = await state.branchFromMessage(message.id);
                  if (branched != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('已创建并切换至分支「${branched.title}」')),
                    );
                  }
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
                    content: const Text(
                      '将保留此楼层及之前的消息，移除后续所有对话内容。如需保留原线，请先创建分支。',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx, false),
                        child: const Text('取消'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dCtx, true),
                        child: const Text('确认回溯'),
                      ),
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
                await Clipboard.setData(
                  ClipboardData(text: message.activeContent),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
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

Future<void> showEditMessageDialog(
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
        TextButton(
          onPressed: () => Navigator.pop(dCtx),
          child: const Text('取消'),
        ),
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

/// MaoBox-inspired non-destructive personal character overlay editor.
Future<void> showCustomOverlaySheet({
  required BuildContext context,
  required LunaCharacter character,
}) async {
  final state = context.read<AppState>();
  final current = state.overlayForCharacter(character.id);
  final textCtrl = TextEditingController(text: current.text);
  bool enabled = current.enabled;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final pack = ctx.watch<AppState>().activeTheme;
          return _GlassSheetShell(
            themePack: pack,
            title: '我的专属设定 · ${character.name}',
            subtitle: '仅对自己生效，绝不修改原作者角色卡或 V2 导出内容',
            trailing: Switch.adaptive(
              value: enabled,
              onChanged: (v) => setModalState(() => enabled = v),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: textCtrl,
                  minLines: 4,
                  maxLines: 8,
                  style: TextStyle(
                    color: pack.textPrimary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  decoration: const InputDecoration(
                    hintText: '例如：补充你和她的过往约定、对你的专属称呼、说话风格偏好（支持 {{char}} 与 {{user}}）...',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(
                      onPressed: () async {
                        textCtrl.clear();
                        await state.saveCharacterOverlay(
                          character.id,
                          text: '',
                          enabled: false,
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('已清空专属补充设定')),
                          );
                        }
                      },
                      child: Text(
                        '清空',
                        style: TextStyle(color: Colors.redAccent.shade100),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        await state.saveCharacterOverlay(
                          character.id,
                          text: textCtrl.text,
                          enabled: enabled,
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                textCtrl.text.trim().isEmpty
                                    ? '已清空专属设定'
                                    : (enabled
                                          ? '已保存并启用专属设定'
                                          : '已保存专属设定（当前暂停）'),
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text('保存生效'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
  textCtrl.dispose();
}

/// Dialog to prompt a one-shot director instruction for Directed Reroll.
Future<String?> showDirectedRerollDialog({
  required BuildContext context,
  required String characterName,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DirectedRerollDialog(characterName: characterName),
  );
}

class _DirectedRerollDialog extends StatefulWidget {
  final String characterName;
  const _DirectedRerollDialog({required this.characterName});

  @override
  State<_DirectedRerollDialog> createState() => _DirectedRerollDialogState();
}

class _DirectedRerollDialogState extends State<_DirectedRerollDialog> {
  static const _quickChips = [
    '别替我做动作或说话',
    '语气更冷淡克制一些',
    '多写一点神态与环境细节',
    '直接推进到下一幕转折',
  ];

  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('带要求重说 · ${widget.characterName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '输入一句临时导演要求，仅对这次重生成生效，生成完毕后自动丢弃、绝不污染后续对话。',
              style: TextStyle(fontSize: 12.5, height: 1.45),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: '本轮重说要求',
                hintText: '例如：别替我做决定，重点描写她的犹豫',
              ),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) Navigator.pop(context, v.trim());
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickChips.map((chip) {
                return ActionChip(
                  label: Text(chip, style: const TextStyle(fontSize: 11.5)),
                  onPressed: () {
                    final cur = _ctrl.text.trim();
                    final next = cur.isEmpty ? chip : '$cur；$chip';
                    setState(() {
                      _ctrl.text = next;
                      _ctrl.selection = TextSelection.collapsed(
                        offset: next.length,
                      );
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton.icon(
          onPressed: () {
            final text = _ctrl.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(context, text);
          },
          icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
          label: const Text('按要求重说'),
        ),
      ],
    );
  }
}

/// Dialog to soft-reset the current chat into a clean new chapter (`Chat Break`).
Future<({ChatSession session, StoryMemoryEntry? summaryMemory})?>
showChatBreakDialog({
  required BuildContext context,
  required LunaCharacter character,
}) {
  return showDialog<({ChatSession session, StoryMemoryEntry? summaryMemory})>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ChatBreakDialog(character: character),
  );
}

class _ChatBreakDialog extends StatefulWidget {
  final LunaCharacter character;
  const _ChatBreakDialog({required this.character});

  @override
  State<_ChatBreakDialog> createState() => _ChatBreakDialogState();
}

class _ChatBreakDialogState extends State<_ChatBreakDialog> {
  late final TextEditingController _openingCtrl;
  late final TextEditingController _titleCtrl;
  late bool _canSummarize;
  late bool _summarize;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final aux = state.effectiveAuxiliaryProfile;
    _canSummarize =
        aux != null &&
        aux.hasApiKey &&
        state.activeMessages.any(
          (m) =>
              m.role == 'user' ||
              (m.role == 'assistant' && m.extra['isGreeting'] != true),
        );
    _summarize = _canSummarize;
    _openingCtrl = TextEditingController();
    _titleCtrl = TextEditingController(
      text:
          '${widget.character.name} · 新篇章 #${state.sessionsForCharacter(widget.character.id).length + 1}',
    );
  }

  @override
  void dispose() {
    _openingCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final aux = state.effectiveAuxiliaryProfile;
    return AlertDialog(
      title: const Text('软重置新篇章（保记忆）'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '当前对话会完整归档保留在历史中；新篇章将清空复读或跑偏的短期对话，但自动保留全部全局记忆、专属设定与世界书。',
              style: TextStyle(fontSize: 12.5, height: 1.45),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              enabled: !_running,
              decoration: const InputDecoration(labelText: '新篇章标题'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _openingCtrl,
              enabled: !_running,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '新篇章开场白（可选）',
                hintText: '留空则沿用角色默认开场白；也可以自己写一段续篇过渡开场',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('先提炼本篇终章摘要入记忆', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                _canSummarize && aux != null
                    ? (state.isUsingAuxiliaryProfile
                          ? '将由轻量副模型「${aux.name}」自动总结并写入全局记忆'
                          : '将由「${aux.name}」总结并写入全局记忆')
                    : '暂无可总结的新对话或未配置 API Key',
                style: const TextStyle(fontSize: 11.5),
              ),
              value: _summarize,
              onChanged: (!_canSummarize || _running)
                  ? null
                  : (v) => setState(() => _summarize = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _running ? null : () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton.icon(
          onPressed: _running
              ? null
              : () async {
                  setState(() => _running = true);
                  final created = await state.softResetToNewChapter(
                    characterId: widget.character.id,
                    summarizeBeforeReset: _summarize,
                    customOpening: _openingCtrl.text,
                    title: _titleCtrl.text,
                  );
                  if (context.mounted) Navigator.pop(context, created);
                },
          icon: _running
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.auto_stories_rounded, size: 17),
          label: Text(_running ? '正在归档并开启...' : '开启干净新篇章'),
        ),
      ],
    );
  }
}

/// Dialog to create a named parallel save slot (`ChatSlot`) from a specific message or current progress.
Future<ChatSession?> showCreateSlotDialog({
  required BuildContext context,
  required LunaCharacter character,
  String? messageId,
  bool switchToNew = true,
}) async {
  final state = context.read<AppState>();
  final existingCount = state.sessionsForCharacter(character.id).length;
  final titleCtrl = TextEditingController(
    text: '${character.name} · 平行存档 #${existingCount + 1}',
  );
  final noteCtrl = TextEditingController();
  bool inheritMemories = true;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dCtx) => StatefulBuilder(
      builder: (dCtx, setDialogState) => AlertDialog(
        title: Text(messageId == null ? '保存当前平行存档' : '从此楼层创建平行存档'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: '存档位名称',
                  hintText: '例如：答应私奔线 / 拒绝契约线',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: '分支备注（可选）',
                  hintText: '记录关键选择，方便以后切回重玩',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('继承当前线专属记忆', style: TextStyle(fontSize: 13)),
                subtitle: const Text(
                  '关闭则开启干净支线，仅共享角色全局记忆',
                  style: TextStyle(fontSize: 11.5),
                ),
                value: inheritMemories,
                onChanged: (v) => setDialogState(() => inheritMemories = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, true),
            child: Text(switchToNew ? '创建并切换' : '保存存档'),
          ),
        ],
      ),
    ),
  );

  final title = titleCtrl.text.trim();
  final note = noteCtrl.text.trim();
  titleCtrl.dispose();
  noteCtrl.dispose();
  if (confirmed != true) return null;

  if (messageId != null) {
    return state.branchFromMessage(
      messageId,
      title: title,
      note: note,
      switchToNew: switchToNew,
      inheritSessionMemories: inheritMemories,
    );
  }
  return state.saveCurrentAsSlot(
    title: title.isEmpty ? '${character.name} · 平行存档' : title,
    note: note,
    switchToNew: switchToNew,
    inheritSessionMemories: inheritMemories,
  );
}

/// Xingye-inspired Event Bond sheet for distilling selected chat messages into Story Memory & WorldInfo.
Future<bool> showEventBondSheet({
  required BuildContext context,
  required LunaCharacter character,
  required List<ChatMessage> selectedMessages,
}) async {
  final state = context.read<AppState>();
  final userName = state.activePersona.name;
  final rawExcerpt = selectedMessages
      .map((m) {
        final speaker = m.role == 'user'
            ? userName
            : (m.isNarration ? '旁白' : character.name);
        final text = m.activeContent.replaceAll(RegExp(r'\s+'), ' ').trim();
        final clipped = text.length > 90 ? '${text.substring(0, 90)}…' : text;
        return '$speaker：$clipped';
      })
      .join('\n');

  final titleCtrl = TextEditingController(
    text: '${character.name} · 事件羁绊 (${selectedMessages.length}段)',
  );
  final contentCtrl = TextEditingController(text: rawExcerpt);
  final keywordsCtrl = TextEditingController();
  bool syncWorldInfo = true;
  bool isGlobal = true;
  bool distilling = false;
  bool saved = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final pack = ctx.watch<AppState>().activeTheme;
          final hasApi = state.effectiveAuxiliaryProfile?.hasApiKey == true;
          return _GlassSheetShell(
            themePack: pack,
            title: '沉淀「事件羁绊」',
            subtitle: '已选 ${selectedMessages.length} 条对话 · 永久记住这段共同经历',
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: (!hasApi || distilling)
                        ? null
                        : () async {
                            setModalState(() => distilling = true);
                            final res = await state.distillEventBond(
                              selectedMessages,
                            );
                            if (!ctx.mounted) return;
                            setModalState(() {
                              distilling = false;
                              if (res != null) {
                                titleCtrl.text = res.title;
                                contentCtrl.text = res.content;
                                if (res.keywords.isNotEmpty) {
                                  keywordsCtrl.text = res.keywords.join('，');
                                }
                              }
                            });
                          },
                    icon: distilling
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded, size: 17),
                    label: Text(
                      distilling
                          ? '正在 AI 提炼精简羁绊...'
                          : (hasApi
                                ? 'AI 提炼为 1~2 句精炼羁绊（可选）'
                                : '未配置 API Key，可直接手动编辑保存'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: '羁绊标题',
                      hintText: '例如：雨夜灯塔的约定',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentCtrl,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: '记忆正文（会长期注入后续对话）',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: keywordsCtrl,
                    decoration: const InputDecoration(
                      labelText: '世界书触发关键词（可选，逗号分隔；留空则常驻生效）',
                      hintText: '例如：灯塔，约定，银戒',
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('全篇章共享（软重置与新分支自动保留）'),
                    subtitle: const Text('关闭则仅对当前剧情线生效'),
                    value: isGlobal,
                    onChanged: (v) => setModalState(() => isGlobal = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('同步写入角色世界书 (WorldInfo)'),
                    subtitle: const Text('支持 SillyTavern 标准世界书管理与导出'),
                    value: syncWorldInfo,
                    onChanged: (v) => setModalState(() => syncWorldInfo = v),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('取消'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () async {
                          if (contentCtrl.text.trim().isEmpty) return;
                          final keys = keywordsCtrl.text
                              .split(RegExp(r'[,，、\s]+'))
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();
                          await state.addEventBond(
                            characterId: character.id,
                            title: titleCtrl.text,
                            content: contentCtrl.text,
                            keywords: keys,
                            alsoSaveToWorldInfo: syncWorldInfo,
                            isGlobal: isGlobal,
                          );
                          saved = true;
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        icon: const Icon(
                          Icons.bookmark_added_rounded,
                          size: 17,
                        ),
                        label: const Text('永久记入羁绊'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  titleCtrl.dispose();
  contentCtrl.dispose();
  keywordsCtrl.dispose();
  return saved;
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
                decoration: const InputDecoration(
                  labelText: '记忆标题',
                  hintText: '例如：寒竹峰雪夜约定',
                ),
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
              Text(
                '注入优先级：${importance.round()} / 10',
                style: const TextStyle(fontSize: 12.5),
              ),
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
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: const Text('取消'),
          ),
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
        title: titleCtrl.text.trim().isEmpty
            ? '${character.name} · 手动记忆'
            : titleCtrl.text.trim(),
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
        TextButton(
          onPressed: () => Navigator.pop(dCtx),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dCtx, ctrl.text),
          child: const Text('保存'),
        ),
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
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: pack.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: pack.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dCtx),
          child: const Text('取消'),
        ),
      ],
    ),
  );
}

Future<void> _shareOrCopyExport(
  BuildContext context,
  String data,
  String filename,
) async {
  try {
    await Share.share(data, subject: filename);
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: data));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已复制 $filename 内容到剪贴板')));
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
              color: themePack.bgSurface.withValues(
                alpha: themePack.isDark ? 0.90 : 0.95,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(
                top: BorderSide(
                  color: LunaTheme.glassBorderColor(themePack, alpha: 0.22),
                ),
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
                                style: TextStyle(
                                  fontSize: 12,
                                  color: themePack.textSecondary,
                                ),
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
      title: Text(
        label,
        style: TextStyle(color: c, fontSize: 14.5, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null && subtitle!.isNotEmpty
          ? Text(
              subtitle!,
              style: TextStyle(fontSize: 11.5, color: pack.textSecondary),
            )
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
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final String body;
  final ThemePack pack;
  const _InfoSection({
    required this.title,
    required this.body,
    required this.pack,
  });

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
