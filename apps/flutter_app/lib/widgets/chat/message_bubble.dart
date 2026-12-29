import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'html_status_renderer.dart';

/// MaoBox / Xingye frosted-glass chat message bubble with:
/// - Narrative (`*actions*` / `（心理）`) & Dialogue (`「对话」` / `“对话”`) typography
/// - Collapsible Reasoning / Thinking Card (`luna.reasoning-fold`)
/// - Sandboxed HTML Status Bar cards (`luna.html-status-bar`)
/// - Swipe controls (`< 1 / 3 >` + Regenerate) and Alternate Greeting switcher (`< 开场白 1 / 3 >`)
class MessageBubble extends StatelessWidget {
  final ChatMessage? message;
  final ProcessedMessageDisplay display;
  final ThemePack themePack;
  final String characterName;
  final String userName;
  final Color? characterAccent;
  final bool isUser;
  final bool isFirstGreeting;
  final bool isLatestAssistant;
  final bool isStreaming;
  final bool autoCollapseReasoning;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onRegenerate;
  final VoidCallback? onOpenMenu;

  const MessageBubble({
    super.key,
    this.message,
    required this.display,
    required this.themePack,
    required this.characterName,
    required this.userName,
    this.characterAccent,
    required this.isUser,
    this.isFirstGreeting = false,
    this.isLatestAssistant = false,
    this.isStreaming = false,
    this.autoCollapseReasoning = true,
    this.onSwipeLeft,
    this.onSwipeRight,
    this.onRegenerate,
    this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    final radius = themePack.bubbleRadius.clamp(10.0, 28.0);
    final sigma = (themePack.glassBlur * 0.85).clamp(4.0, 24.0);
    final scale = themePack.fontScale.clamp(0.85, 1.35);
    final accent = characterAccent ?? themePack.accent;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * (isUser ? 0.80 : 0.88);

    final bubbleRadius = BorderRadius.only(
      topLeft: Radius.circular(radius),
      topRight: Radius.circular(radius),
      bottomLeft: Radius.circular(isUser ? radius : 6),
      bottomRight: Radius.circular(isUser ? 6 : radius),
    );

    final fillColor = isUser
        ? themePack.bubbleUser
        : themePack.bubbleChar;
    final borderColor = isUser
        ? Colors.white.withValues(alpha: 0.22)
        : (themePack.isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.black.withValues(alpha: 0.08));

    final primaryTextColor = isUser
        ? Colors.white
        : themePack.textPrimary;
    final narrativeColor = isUser
        ? Colors.white.withValues(alpha: 0.82)
        : (themePack.isDark
            ? const Color(0xFFB8C4DC)
            : const Color(0xFF475569));

    final swipeCount = message?.swipes.length ?? 1;
    final swipeIndex = message?.swipeId ?? 0;
    final showGreetingBar = !isUser && !isStreaming && isFirstGreeting && swipeCount > 1;
    final showSwipeBar = !isUser &&
        !isStreaming &&
        !isFirstGreeting &&
        (swipeCount > 1 || isLatestAssistant);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Sender label + subtle menu button
              Padding(
                padding: const EdgeInsets.only(left: 6, right: 6, bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isUser) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent,
                          boxShadow: [
                            BoxShadow(color: accent.withValues(alpha: 0.65), blurRadius: 6),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      isUser ? userName : characterName,
                      style: TextStyle(
                        fontSize: 11.5 * scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.84),
                        shadows: const [
                          Shadow(color: Color(0xAA000000), blurRadius: 6),
                        ],
                      ),
                    ),
                    if (isStreaming) ...[
                      const SizedBox(width: 8),
                      _StreamingBadge(accent: accent),
                    ],
                    if (!isStreaming && onOpenMenu != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: onOpenMenu,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          child: Icon(
                            Icons.more_horiz_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Collapsible Reasoning Card (if present)
              if (!isUser && display.reasoning != null && display.reasoning!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: _ReasoningFoldCard(
                    reasoning: display.reasoning!,
                    isThinking: isStreaming && !display.reasoningClosed,
                    initiallyExpanded: !autoCollapseReasoning || (isStreaming && display.text.trim().isEmpty),
                    accent: accent,
                    themePack: themePack,
                  ),
                ),

              // Main Frosted Message Bubble
              if (display.text.trim().isNotEmpty || isStreaming)
                GestureDetector(
                  onLongPress: isStreaming ? null : onOpenMenu,
                  child: ClipRRect(
                    borderRadius: bubbleRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: bubbleRadius,
                          border: Border.all(color: borderColor, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: display.text.trim().isEmpty && isStreaming
                            ? _TypingDots(color: primaryTextColor.withValues(alpha: 0.8))
                            : LunaRichText(
                                text: display.text,
                                primaryColor: primaryTextColor,
                                narrativeColor: narrativeColor,
                                accentColor: accent,
                                fontSize: 14.8 * scale,
                                showCursor: isStreaming,
                              ),
                      ),
                    ),
                  ),
                ),

              // Sandboxed HTML Status Cards
              if (!isUser && display.htmlBlocks.isNotEmpty)
                ...display.htmlBlocks.map(
                  (html) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: HtmlStatusRenderer(
                      html: html,
                      themePack: themePack,
                      characterAccent: accent,
                    ),
                  ),
                ),

              // Alternate Greeting Switcher or Swipe Bar
              if (showGreetingBar)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: _SwipePillBar(
                    label: '开场白 ${swipeIndex + 1} / $swipeCount',
                    canLeft: swipeIndex > 0,
                    canRight: swipeIndex < swipeCount - 1,
                    onLeft: onSwipeLeft,
                    onRight: onSwipeRight,
                    accent: accent,
                  ),
                )
              else if (showSwipeBar)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: _SwipePillBar(
                    label: '${swipeIndex + 1} / $swipeCount',
                    canLeft: swipeIndex > 0,
                    canRight: swipeIndex < swipeCount - 1 || isLatestAssistant,
                    isGenerateNext: swipeIndex == swipeCount - 1 && isLatestAssistant,
                    onLeft: onSwipeLeft,
                    onRight: onSwipeRight,
                    onRegenerate: isLatestAssistant ? onRegenerate : null,
                    accent: accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// MaoBox / Xingye rich roleplay typography renderer:
/// - `*actions*` and `（动作/心理）` -> soft italic narrative style
/// - `「dialogue」` / `『dialogue』` / `“dialogue”` / `"dialogue"` -> crisp bright dialogue style
/// - `**bold**` -> bold emphasis
/// - `` `code` `` -> subtle monospace code pill
/// - `> quote` -> left-bordered quote paragraph
class LunaRichText extends StatelessWidget {
  final String text;
  final Color primaryColor;
  final Color narrativeColor;
  final Color accentColor;
  final double fontSize;
  final bool showCursor;

  const LunaRichText({
    super.key,
    required this.text,
    required this.primaryColor,
    required this.narrativeColor,
    required this.accentColor,
    required this.fontSize,
    this.showCursor = false,
  });

  @override
  Widget build(BuildContext context) {
    final paragraphs = text.trim().split(RegExp(r'\n{2,}'));
    final children = <Widget>[];

    for (var i = 0; i < paragraphs.length; i++) {
      final para = paragraphs[i].trim();
      if (para.isEmpty) continue;
      final isLastPara = i == paragraphs.length - 1;

      if (para.startsWith('>')) {
        final quoteText = para
            .split('\n')
            .map((l) => l.replaceFirst(RegExp(r'^>\s?'), ''))
            .join('\n');
        children.add(
          Container(
            margin: EdgeInsets.only(bottom: isLastPara ? 0 : 9),
            padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accentColor.withValues(alpha: 0.75), width: 2.5)),
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: fontSize * 0.94,
                  height: 1.55,
                  color: narrativeColor,
                  fontStyle: FontStyle.italic,
                ),
                children: _parseInlineSpans(quoteText, appendCursor: showCursor && isLastPara),
              ),
            ),
          ),
        );
      } else {
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: isLastPara ? 0 : 9),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1.62,
                  color: primaryColor.withValues(alpha: 0.94),
                ),
                children: _parseInlineSpans(para, appendCursor: showCursor && isLastPara),
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  List<InlineSpan> _parseInlineSpans(String input, {bool appendCursor = false}) {
    final spans = <InlineSpan>[];
    final tokenReg = RegExp(
      r'(\*\*[^*\n]+?\*\*)|' // 1: bold
      r'(`[^`\n]+?`)|' // 2: inline code
      r'(\*[^*\n]+?\*)|' // 3: *narrative action*
      r'(（[^）\n]+?）)|' // 4: （Chinese inner thought/action）
      r'(「[^」]+?」|『[^』]+?』|“[^”]+?”|"[^"\n]+?")', // 5: dialogue quotes
    );

    var cursor = 0;
    for (final match in tokenReg.allMatches(input)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: input.substring(cursor, match.start)));
      }

      if (match.group(1) != null) {
        final raw = match.group(1)!;
        spans.add(
          TextSpan(
            text: raw.substring(2, raw.length - 2),
            style: TextStyle(fontWeight: FontWeight.w700, color: primaryColor),
          ),
        );
      } else if (match.group(2) != null) {
        final raw = match.group(2)!;
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Text(
                raw.substring(1, raw.length - 1),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: fontSize * 0.86,
                  color: Color.lerp(primaryColor, accentColor, 0.35),
                ),
              ),
            ),
          ),
        );
      } else if (match.group(3) != null) {
        final raw = match.group(3)!;
        spans.add(
          TextSpan(
            text: raw.substring(1, raw.length - 1),
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: narrativeColor,
              fontSize: fontSize * 0.96,
            ),
          ),
        );
      } else if (match.group(4) != null) {
        final raw = match.group(4)!;
        spans.add(
          TextSpan(
            text: raw,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: narrativeColor,
              fontSize: fontSize * 0.95,
            ),
          ),
        );
      } else if (match.group(5) != null) {
        final raw = match.group(5)!;
        spans.add(
          TextSpan(
            text: raw,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }

      cursor = match.end;
    }

    if (cursor < input.length) {
      spans.add(TextSpan(text: input.substring(cursor)));
    }

    if (appendCursor) {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            width: 2.2,
            height: fontSize * 1.15,
            margin: const EdgeInsets.only(left: 3),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
    }

    return spans;
  }
}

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.accent.withValues(alpha: widget.isThinking ? 0.52 : 0.24),
              width: 1,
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
                            fontSize: 11.8 * scale,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                      ),
                      Text(
                        '${widget.reasoning.length}字',
                        style: TextStyle(
                          fontSize: 10.5 * scale,
                          color: Colors.white.withValues(alpha: 0.52),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        size: 17,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 200),
                crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: Container(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.reasoning.trim(),
                      style: TextStyle(
                        fontSize: 12 * scale,
                        height: 1.55,
                        color: Colors.white.withValues(alpha: 0.72),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwipePillBar extends StatelessWidget {
  final String label;
  final bool canLeft;
  final bool canRight;
  final bool isGenerateNext;
  final VoidCallback? onLeft;
  final VoidCallback? onRight;
  final VoidCallback? onRegenerate;
  final Color accent;

  const _SwipePillBar({
    required this.label,
    required this.canLeft,
    required this.canRight,
    this.isGenerateNext = false,
    this.onLeft,
    this.onRight,
    this.onRegenerate,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniIconBtn(
                icon: Icons.chevron_left_rounded,
                enabled: canLeft,
                onTap: canLeft ? onLeft : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
              _MiniIconBtn(
                icon: isGenerateNext ? Icons.auto_awesome_rounded : Icons.chevron_right_rounded,
                enabled: canRight,
                color: isGenerateNext ? accent : null,
                onTap: canRight ? onRight : null,
              ),
              if (onRegenerate != null) ...[
                Container(
                  width: 1,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                _MiniIconBtn(
                  icon: Icons.refresh_rounded,
                  enabled: true,
                  color: Colors.white.withValues(alpha: 0.86),
                  onTap: onRegenerate,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final Color? color;
  final VoidCallback? onTap;

  const _MiniIconBtn({
    required this.icon,
    required this.enabled,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? (color ?? Colors.white.withValues(alpha: 0.9))
              : Colors.white.withValues(alpha: 0.28),
        ),
      ),
    );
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 8,
            height: 8,
            child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white),
          ),
          const SizedBox(width: 5),
          const Text(
            '演绎中',
            style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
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

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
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
            final alpha = phase < 1 ? (0.35 + 0.65 * (1 - (phase - 0.5).abs() * 2)).clamp(0.3, 1.0) : 0.3;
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
