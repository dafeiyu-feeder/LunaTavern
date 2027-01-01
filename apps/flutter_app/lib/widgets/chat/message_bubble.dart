import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../models/reading.dart';
import '../../state/app_state.dart';
import '../../theme/glass_widgets.dart';
import '../../theme/luna_motion.dart';
import 'reading_text.dart';
import 'story_chrome.dart';
import 'stream_text_buffer.dart';

/// A story paragraph with optional reasoning, narration strip, edited badge,
/// multi-select checkbox, and latest-reply compact action capsule.
class MessageBubble extends StatelessWidget {
  final Reading reading;
  final bool reduced;
  final String avatar;
  final ChatMessage? message;
  final ProcessedMessageDisplay display;
  final ThemePack themePack;
  final String characterName;
  final String userName;
  final Color? characterAccent;
  final bool isUser;
  final bool isFirstGreeting;
  final VoidCallback? onExpandGreeting;
  final VoidCallback? onCollapseGreeting;
  final bool isLatestAssistant;
  final bool isStreaming;
  final bool autoCollapseReasoning;
  final bool selectionMode;
  final bool selected;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onRegenerate;
  final VoidCallback? onDirectedRegenerate;
  final VoidCallback? onContinue;
  final VoidCallback? onEdit;
  final VoidCallback? onBranch;
  final VoidCallback? onOpenMenu;

  const MessageBubble({
    super.key,
    this.reading = const Reading(),
    this.reduced = false,
    this.avatar = '',
    this.message,
    required this.display,
    required this.themePack,
    required this.characterName,
    required this.userName,
    this.characterAccent,
    required this.isUser,
    this.isFirstGreeting = false,
    this.onExpandGreeting,
    this.onCollapseGreeting,
    this.isLatestAssistant = false,
    this.isStreaming = false,
    this.autoCollapseReasoning = true,
    this.selectionMode = false,
    this.selected = false,
    this.onToggleSelect,
    this.onSwipeLeft,
    this.onSwipeRight,
    this.onRegenerate,
    this.onDirectedRegenerate,
    this.onContinue,
    this.onEdit,
    this.onBranch,
    this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    if (!isStreaming &&
        display.text.trim().isEmpty &&
        (display.reasoning ?? '').trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final accent = characterAccent ?? themePack.accent;
    final scale = themePack.fontScale.clamp(0.85, 1.35);

    // Xingye-style centered narration beat (`/旁白`) with left/right 0.5dp hairlines.
    if (message?.isNarration == true) {
      return _wrapSelection(
        accent: accent,
        child: GestureDetector(
          onTap: selectionMode ? onToggleSelect : null,
          onLongPress: isStreaming ? null : onOpenMenu,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 0.5,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                Flexible(
                  flex: 5,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x88101420),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      display.text.trim(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 13.5 * scale,
                        height: 1.5,
                        color: const Color(0xE6FFFFFF),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 0.5,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final radius = themePack.bubbleRadius.clamp(10.0, 28.0);
    final sigma = reduced ? 0.0 : reading.number('blur');
    final maxBubbleWidth =
        MediaQuery.sizeOf(context).width * reading.number('width') / 100;

    final night = reading.isNight(themePack.isDark);
    final bubbleRadius = BorderRadius.circular(radius * .76);
    final fillColor =
        (night
                ? (isUser ? const Color(0xff253956) : const Color(0xff151f31))
                : (isUser ? const Color(0xffdcecff) : const Color(0xfffdfdff)))
            .withValues(alpha: reading.number('opacity') / 100);
    // Xingye 90% soft white in dark mode reduces eye glare during long reading.
    final primaryTextColor = night
        ? const Color(0xE6FFFFFF)
        : const Color(0xff24354a);
    final swipeCount = message?.swipes.length ?? 1;
    final swipeIndex = message?.swipeId ?? 0;
    final isEdited = message?.isEdited == true;
    final showGreetingBar =
        !selectionMode &&
        !isUser &&
        !isStreaming &&
        isFirstGreeting &&
        swipeCount > 1;
    final showActionCapsule =
        !selectionMode &&
        !isUser &&
        !isStreaming &&
        !isFirstGreeting &&
        (swipeCount > 1 || isLatestAssistant);

    final bubbleBody = Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (reading.on('avatar') || reading.on('name') || isStreaming)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (reading.on('avatar'))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ClipOval(
                            child: PortraitImage(
                              source: avatar,
                              fallbackLabel: isUser ? userName : characterName,
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ),
                      if (reading.on('name'))
                        Flexible(
                          child: Text(
                            isUser ? userName : characterName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              shadows: [Shadow(blurRadius: 6)],
                            ),
                          ),
                        ),
                      if (isStreaming) _StreamingBadge(accent: accent),
                    ],
                  ),
                ),

              // Collapsible Reasoning Card (MaoBox 2dp vertical accent bar, zero real-time blur)
              if (!isUser &&
                  display.reasoning != null &&
                  display.reasoning!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: _ReasoningFoldCard(
                    reasoning: display.reasoning!,
                    isThinking: isStreaming && !display.reasoningClosed,
                    initiallyExpanded:
                        !autoCollapseReasoning ||
                        (isStreaming && display.text.trim().isEmpty),
                    accent: accent,
                    themePack: themePack,
                  ),
                ),

              // Main Message Bubble (zero blur by default for 120Hz scrolling)
              if (display.text.trim().isNotEmpty || isStreaming)
                GestureDetector(
                  onTap: selectionMode ? onToggleSelect : null,
                  onLongPress: isStreaming || selectionMode ? null : onOpenMenu,
                  child: ClipRRect(
                    borderRadius: bubbleRadius,
                    child: BackdropFilter(
                      enabled: sigma > 0,
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: fillColor,
                          border: selectionMode && selected
                              ? Border.all(
                                  color: accent.withValues(alpha: 0.9),
                                  width: 1.6,
                                )
                              : null,
                          borderRadius: bubbleRadius,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (display.text.trim().isEmpty && isStreaming)
                              _TypingDots(
                                color: primaryTextColor.withValues(alpha: 0.8),
                              )
                            else if (message?.role == 'system')
                              Text(
                                display.text,
                                style: TextStyle(color: primaryTextColor),
                              )
                            else if (isStreaming)
                              SmoothStreamText(
                                display.text,
                                reading,
                                night,
                                live: true,
                                enabled: !reduced && reading.on('smoothStream'),
                                scale: scale,
                              )
                            else
                              ReadingText(
                                display.text,
                                reading,
                                night,
                                previewLines: onExpandGreeting == null
                                    ? null
                                    : openingLines(context),
                                onExpand: onExpandGreeting,
                                onCollapse: onCollapseGreeting,
                                live: false,
                                scale: scale,
                              ),
                            if (isEdited && !isStreaming)
                              Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.edit_note_rounded,
                                      size: 13,
                                      color: primaryTextColor.withValues(
                                        alpha: 0.48,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '已被改写',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: primaryTextColor.withValues(
                                          alpha: 0.48,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Alternate Greeting Switcher or Xingye Compact Action Capsule (latest AI only)
              if (showGreetingBar)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: _ActionCapsuleBar(
                    label: '开场白 ${swipeIndex + 1} / $swipeCount',
                    canLeft: swipeIndex > 0,
                    canRight: swipeIndex < swipeCount - 1,
                    onLeft: onSwipeLeft,
                    onRight: onSwipeRight,
                    accent: accent,
                  ),
                )
              else if (showActionCapsule)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: _ActionCapsuleBar(
                    label: '${swipeIndex + 1} / $swipeCount',
                    canLeft: swipeIndex > 0,
                    canRight: swipeIndex < swipeCount - 1 || isLatestAssistant,
                    isGenerateNext:
                        swipeIndex == swipeCount - 1 && isLatestAssistant,
                    onLeft: onSwipeLeft,
                    onRight: onSwipeRight,
                    onRegenerate: isLatestAssistant ? onRegenerate : null,
                    onDirectedRegenerate: isLatestAssistant
                        ? onDirectedRegenerate
                        : null,
                    onContinue: isLatestAssistant ? onContinue : null,
                    onEdit: isLatestAssistant ? onEdit : null,
                    onBranch: isLatestAssistant ? onBranch : null,
                    accent: accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return _wrapSelection(accent: accent, child: bubbleBody);
  }

  Widget _wrapSelection({required Color accent, required Widget child}) {
    if (!selectionMode) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: onToggleSelect,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AnimatedContainer(
              duration: LunaMotion.pressFeedback,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? accent : const Color(0x66000000),
                border: Border.all(
                  color: selected
                      ? accent
                      : Colors.white.withValues(alpha: 0.55),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// MaoBox-inspired lightweight reasoning fold card with a 2dp vertical accent bar
/// and zero real-time BackdropFilter for smooth 120Hz scrolling.
class _ReasoningFoldCard extends StatefulWidget {
  final String reasoning;
  final bool isThinking;
  final bool initiallyExpanded;
  final Color accent;
  final ThemePack themePack;

  const _ReasoningFoldCard({
    required this.reasoning,
    required this.isThinking,
    required this.initiallyExpanded,
    required this.accent,
    required this.themePack,
  });

  @override
  State<_ReasoningFoldCard> createState() => _ReasoningFoldCardState();
}

class _ReasoningFoldCardState extends State<_ReasoningFoldCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.themePack.fontScale.clamp(0.88, 1.25);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xAA10131C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: widget.isThinking ? 0.22 : 0.1),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isThinking)
                    SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: widget.accent,
                      ),
                    )
                  else
                    Icon(
                      Icons.psychology_alt_rounded,
                      size: 15,
                      color: widget.accent,
                    ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      widget.isThinking ? '内心独白 · 思考中...' : '内心独白 · 思考过程',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xCCFFFFFF),
                      ),
                    ),
                  ),
                  Text(
                    '${widget.reasoning.length}字',
                    style: TextStyle(
                      fontSize: 10.5 * scale,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 17,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: LunaMotion.panelEnter,
            reverseDuration: LunaMotion.panelExit,
            sizeCurve: LunaMotion.panelCurve,
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 0.5,
                  ),
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 2,
                      margin: const EdgeInsets.only(right: 9),
                      decoration: BoxDecoration(
                        color: widget.accent.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.reasoning.trim(),
                        style: TextStyle(
                          fontSize: 13.5 * scale,
                          height: 1.55,
                          color: Colors.white.withValues(alpha: 0.66),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Xingye-style 40% dark 20dp-radius compact floating action capsule under the latest AI reply.
/// Zero BackdropFilter keeps list scrolling locked at 120Hz.
class _ActionCapsuleBar extends StatelessWidget {
  final String label;
  final bool canLeft;
  final bool canRight;
  final bool isGenerateNext;
  final VoidCallback? onLeft;
  final VoidCallback? onRight;
  final VoidCallback? onRegenerate;
  final VoidCallback? onDirectedRegenerate;
  final VoidCallback? onContinue;
  final VoidCallback? onEdit;
  final VoidCallback? onBranch;
  final Color accent;

  const _ActionCapsuleBar({
    required this.label,
    required this.canLeft,
    required this.canRight,
    this.isGenerateNext = false,
    this.onLeft,
    this.onRight,
    this.onRegenerate,
    this.onDirectedRegenerate,
    this.onContinue,
    this.onEdit,
    this.onBranch,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final hasExtraActions =
        onRegenerate != null ||
        onDirectedRegenerate != null ||
        onContinue != null ||
        onEdit != null ||
        onBranch != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0x66000000),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.6,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniIconBtn(
            icon: Icons.chevron_left_rounded,
            tooltip: '上一条版本',
            enabled: canLeft,
            onTap: canLeft ? onLeft : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xD9FFFFFF),
              ),
            ),
          ),
          _MiniIconBtn(
            icon: isGenerateNext
                ? Icons.auto_awesome_rounded
                : Icons.chevron_right_rounded,
            tooltip: isGenerateNext ? '生成新版本' : '下一条版本',
            enabled: canRight,
            color: isGenerateNext ? accent : null,
            onTap: canRight ? onRight : null,
          ),
          if (hasExtraActions)
            Container(
              width: 0.8,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: Colors.white.withValues(alpha: 0.2),
            ),
          if (onRegenerate != null)
            _MiniIconBtn(
              icon: Icons.refresh_rounded,
              tooltip: '重说（长按带要求重说）',
              enabled: true,
              color: const Color(0xDDFFFFFF),
              onTap: onRegenerate,
              onLongPress: onDirectedRegenerate,
            ),
          if (onDirectedRegenerate != null)
            _MiniIconBtn(
              icon: Icons.auto_fix_high_rounded,
              tooltip: '带要求重说',
              enabled: true,
              color: accent,
              onTap: onDirectedRegenerate,
            ),
          if (onContinue != null)
            _MiniIconBtn(
              icon: Icons.fast_forward_rounded,
              tooltip: '续写',
              enabled: true,
              color: const Color(0xDDFFFFFF),
              onTap: onContinue,
            ),
          if (onEdit != null)
            _MiniIconBtn(
              icon: Icons.edit_outlined,
              tooltip: '编辑',
              enabled: true,
              color: const Color(0xDDFFFFFF),
              onTap: onEdit,
            ),
          if (onBranch != null)
            _MiniIconBtn(
              icon: Icons.account_tree_outlined,
              tooltip: '平行存档',
              enabled: true,
              color: const Color(0xDDFFFFFF),
              onTap: onBranch,
            ),
        ],
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final bool enabled;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _MiniIconBtn({
    required this.icon,
    this.tooltip,
    required this.enabled,
    this.color,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn = InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: enabled ? onTap : null,
      onLongPress: enabled ? onLongPress : null,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? (color ?? const Color(0xE6FFFFFF))
              : Colors.white.withValues(alpha: 0.28),
        ),
      ),
    );
    if (tooltip != null) {
      btn = Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

class _StreamingBadge extends StatelessWidget {
  final Color accent;
  const _StreamingBadge({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 8,
            height: 8,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 5),
          Text(
            '演绎中',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  final Color color;
  const _TypingDots({required this.color});

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = ((_controller.value * 3) - i) % 3;
            final alpha = phase < 1
                ? (0.35 + 0.65 * (1 - (phase - 0.5).abs() * 2)).clamp(0.3, 1.0)
                : 0.3;
            return Container(
              width: 7,
              height: 7,
              margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: alpha),
              ),
            );
          }),
        );
      },
    );
  }
}
