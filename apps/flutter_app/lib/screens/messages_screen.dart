import '../data/catalog.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/glass_widgets.dart';
import '../theme/luna_theme.dart';

/// Clean MaoBox / Xingye conversation list sorted by latest message.
class MessagesScreen extends StatefulWidget {
  final void Function(String characterId, {String? sessionId}) onOpenChat;
  final VoidCallback? onJumpToDiscover;

  const MessagesScreen({
    super.key,
    required this.onOpenChat,
    this.onJumpToDiscover,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatRelativeTime(int timestampMs) {
    final now = DateTime.now();
    final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24 && now.day == dt.day) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    if (diff.inDays == 1 || (diff.inHours < 48 && now.day - dt.day == 1)) {
      return '昨天';
    }
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${dt.month}/${dt.day}';
  }

  String _cleanPreview(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '轻触继续这段故事…';
    return raw
        .replaceAll(RegExp(r'```[\s\S]*?```'), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('*', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pack = state.activeTheme;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    final charMap = <String, LunaCharacter>{
      for (final c in state.characters) c.id: c,
    };
    final sessionCounts = <String, int>{};
    for (final s in state.sessions) {
      sessionCounts[s.characterId] = (sessionCounts[s.characterId] ?? 0) + 1;
    }

    final sorted = List<ChatSession>.from(state.sessions)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final filtered = sorted.where((s) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      final char = charMap[s.characterId];
      return s.title.toLowerCase().contains(q) ||
          (s.lastMessagePreview ?? '').toLowerCase().contains(q) ||
          (char?.name.toLowerCase().contains(q) ?? false);
    }).toList();

    return Container(
      decoration: BoxDecoration(gradient: LunaTheme.backgroundAmbientGradient(pack)),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18, topPadding + 12, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      '消息',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: pack.textPrimary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: pack.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: pack.accent.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        '${state.sessions.length} 段故事',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: pack.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '搜索历史对话或角色名…',
                    prefixIcon: Icon(Icons.search_rounded, size: 20, color: pack.textSecondary),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState(pack)
                : ListView.separated(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: EdgeInsets.fromLTRB(14, 4, 14, bottomPadding + 104),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final session = filtered[index];
                      final char = charMap[session.characterId];
                      final charName = char?.name ?? '未知角色';
                      final charAccent = LunaTheme.parseHexColor(
                            char?.extensions['luna_theme_accent'],
                          ) ??
                          pack.accent;
                      final count = sessionCounts[session.characterId] ?? 1;
                      final isBranch = session.extra['parentSessionId'] != null;

                      return Dismissible(
                        key: ValueKey('msg_session_${session.id}'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDeleteSession(context, session),
                        onDismissed: (_) => state.deleteSession(session.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 22),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.45)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                              SizedBox(width: 6),
                              Text('删除', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        child: GlassCard(
                          themePack: pack,
                          blur: 14,
                          borderRadius: BorderRadius.circular(20),
                          padding: const EdgeInsets.all(12),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.onOpenChat(session.characterId, sessionId: session.id);
                          },
                          onLongPress: () => _showSessionOptions(context, state, session, char, pack),
                          child: Row(
                            children: [
                              // Rounded Portrait Avatar
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  PortraitImage(
                                    source: char?.displayCover ?? '',
                                    fallbackLabel: charName,
                                    width: 58,
                                    height: 66,
                                    borderRadius: BorderRadius.circular(15),
                                    accentColor: charAccent,
                                  ),
                                  if (count > 1)
                                    Positioned(
                                      right: -4,
                                      bottom: -4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: charAccent,
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(color: pack.bgPrimary, width: 1.5),
                                        ),
                                        child: Text(
                                          '$count线',
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 13),

                              // Conversation Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            charName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                              color: pack.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isBranch) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: pack.accentSecondary.withValues(alpha: 0.18),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              '分支',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: pack.accentSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        Text(
                                          _formatRelativeTime(session.updatedAt),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: pack.textSecondary.withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      session.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: charAccent.withValues(alpha: 0.92),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _cleanPreview(session.lastMessagePreview),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.8,
                                        color: pack.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemePack pack) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pack.accent.withValues(alpha: 0.14),
                border: Border.all(color: pack.accent.withValues(alpha: 0.3)),
              ),
              child: Icon(Icons.forum_outlined, size: 34, color: pack.accent),
            ),
            const SizedBox(height: 16),
            Text(
              _query.isNotEmpty ? '没有找到匹配的对话记录' : '还没有开始任何故事',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: pack.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _query.isNotEmpty
                  ? '试试换一个关键词搜索'
                  : '前往「发现」挑选一位心仪的角色，开启你的第一段沉浸剧情',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: pack.textSecondary, height: 1.5),
            ),
            if (_query.isEmpty && widget.onJumpToDiscover != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: widget.onJumpToDiscover,
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: const Text('去发现角色'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmDeleteSession(BuildContext context, ChatSession session) {
    return showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('删除此对话篇章？'),
        content: Text('确定删除「${session.title}」吗？该操作不可恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dCtx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSessionOptions(
    BuildContext context,
    AppState state,
    ChatSession session,
    LunaCharacter? char,
    ThemePack pack,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: pack.bgSurface.withValues(alpha: 0.94),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: pack.textSecondary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.chat_rounded, color: pack.accent),
                    title: const Text('继续这段对话'),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onOpenChat(session.characterId, sessionId: session.id);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.edit_outlined, color: pack.textPrimary),
                    title: const Text('重命名篇章'),
                    onTap: () async {
                      Navigator.pop(ctx);
                      final ctrl = TextEditingController(text: session.title);
                      final next = await showDialog<String>(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: const Text('重命名篇章'),
                          content: TextField(controller: ctrl, autofocus: true),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('取消')),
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
                    },
                  ),
                  if (char != null && !retired(char))
                    ListTile(
                      leading: Icon(Icons.add_comment_outlined, color: pack.accentSecondary),
                      title: Text('与 ${char.name} 开启新篇章'),
                      onTap: () async {
                        Navigator.pop(ctx);
                        final created = await state.createNewSession(char.id);
                        widget.onOpenChat(char.id, sessionId: created.id);
                      },
                    ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    title: const Text('删除此篇章', style: TextStyle(color: Colors.redAccent)),
                    onTap: () async {
                      Navigator.pop(ctx);
                      final ok = await _confirmDeleteSession(context, session);
                      if (ok == true) {
                        await state.deleteSession(session.id);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
