import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../models/reading.dart';
import '../../state/app_state.dart';
import 'reading_text.dart';
import 'stream_text_buffer.dart';

/// MaoBox-inspired AVG Visual Novel bottom stage that keeps the upper portrait
/// completely unobstructed while displaying the active turn in a clean novel box.
class AvgStageView extends StatefulWidget {
  final List<ChatMessage> messages;
  final bool isStreaming;
  final ProcessedMessageDisplay? streamingDisplay;
  final ProcessedMessageDisplay Function(ChatMessage msg, int depth)
  processMessage;
  final Reading reading;
  final bool reduced;
  final ThemePack themePack;
  final LunaCharacter character;
  final String userName;
  final Color characterAccent;
  final VoidCallback onExitAvg;
  final VoidCallback? onRegenerate;
  final VoidCallback? onDirectedRegenerate;
  final VoidCallback? onContinue;
  final void Function(ChatMessage msg)? onEdit;
  final void Function(ChatMessage msg, int delta)? onSwipe;

  const AvgStageView({
    super.key,
    required this.messages,
    required this.isStreaming,
    required this.streamingDisplay,
    required this.processMessage,
    required this.reading,
    required this.reduced,
    required this.themePack,
    required this.character,
    required this.userName,
    required this.characterAccent,
    required this.onExitAvg,
    this.onRegenerate,
    this.onDirectedRegenerate,
    this.onContinue,
    this.onEdit,
    this.onSwipe,
  });

  @override
  State<AvgStageView> createState() => _AvgStageViewState();
}

class _AvgStageViewState extends State<AvgStageView> {
  int? _pinnedIndex;

  @override
  void didUpdateWidget(AvgStageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Snap back to the newest turn whenever a new reply arrives or starts streaming.
    if (widget.isStreaming ||
        widget.messages.length != oldWidget.messages.length) {
      _pinnedIndex = null;
    } else if (_pinnedIndex != null &&
        _pinnedIndex! >= widget.messages.length) {
      _pinnedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.messages.length;
    final showingStream = widget.isStreaming && _pinnedIndex == null;
    final activeIdx = total == 0
        ? -1
        : (_pinnedIndex ?? (total - 1)).clamp(0, total - 1);
    final activeMsg = (!showingStream && activeIdx >= 0)
        ? widget.messages[activeIdx]
        : null;

    final display = showingStream
        ? (widget.streamingDisplay ?? const ProcessedMessageDisplay(text: ''))
        : (activeMsg != null
              ? widget.processMessage(activeMsg, (total - 1) - activeIdx)
              : const ProcessedMessageDisplay(text: ''));

    final isUser = activeMsg?.role == 'user';
    final isNarration = activeMsg?.isNarration == true;
    final speaker = isNarration
        ? '旁白'
        : isUser
        ? widget.userName
        : widget.character.name;
    final isLatestAssistant =
        !showingStream &&
        activeMsg != null &&
        activeMsg.role == 'assistant' &&
        activeIdx == total - 1 &&
        activeMsg.extra['isGreeting'] != true;

    final night = widget.reading.isNight(widget.themePack.isDark);
    final scale = widget.themePack.fontScale.clamp(0.85, 1.35);
    final boxColor = (night ? const Color(0xFF121826) : const Color(0xFFFDFDFF))
        .withValues(
          alpha: (widget.reading.number('opacity') / 100).clamp(0.76, 0.96),
        );
    final subtleTextColor = night
        ? Colors.white.withValues(alpha: 0.65)
        : const Color(0xFF4B5B72);
    final maxBoxHeight = (MediaQuery.sizeOf(context).height * 0.34).clamp(
      130.0,
      320.0,
    );

    final canPrev = !showingStream && activeIdx > 0;
    final canNext = !showingStream && activeIdx >= 0 && activeIdx < total - 1;
    final swipeCount = activeMsg?.swipes.length ?? 1;
    final swipeIndex = activeMsg?.swipeId ?? 0;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Speaker nameplate & turn stepper
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isNarration
                        ? const Color(0xCC181C26)
                        : widget.characterAccent.withValues(alpha: 0.88),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        speaker,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (showingStream) ...[
                        const SizedBox(width: 6),
                        const SizedBox(
                          width: 9,
                          height: 9,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                if (total > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x88000000),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StepButton(
                          icon: Icons.chevron_left_rounded,
                          enabled: canPrev,
                          tooltip: '上一句',
                          onTap: canPrev
                              ? () =>
                                    setState(() => _pinnedIndex = activeIdx - 1)
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            showingStream ? '演绎中' : '${activeIdx + 1} / $total',
                            style: const TextStyle(
                              color: Color(0xE6FFFFFF),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _StepButton(
                          icon: Icons.chevron_right_rounded,
                          enabled: canNext,
                          tooltip: '下一句',
                          onTap: canNext
                              ? () => setState(
                                  () =>
                                      _pinnedIndex = activeIdx + 1 >= total - 1
                                      ? null
                                      : activeIdx + 1,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // Dialogue content box
            Container(
              constraints: BoxConstraints(maxHeight: maxBoxHeight),
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
              decoration: BoxDecoration(
                color: boxColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border.all(
                  color: night
                      ? Colors.white.withValues(alpha: 0.14)
                      : Colors.black.withValues(alpha: 0.08),
                  width: 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: display.text.trim().isEmpty
                          ? Text(
                              showingStream ? '正在构思回应…' : '轻触下方输入框开始对话',
                              style: TextStyle(
                                fontSize: 15 * scale,
                                color: subtleTextColor,
                              ),
                            )
                          : showingStream
                          ? SmoothStreamText(
                              display.text,
                              widget.reading,
                              night,
                              live: true,
                              enabled:
                                  !widget.reduced &&
                                  widget.reading.on('smoothStream'),
                              scale: scale,
                            )
                          : ReadingText(
                              display.text,
                              widget.reading,
                              night,
                              scale: scale,
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (activeMsg?.isEdited == true)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            '✎ 已被改写',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: subtleTextColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      if (!showingStream &&
                          activeMsg != null &&
                          activeMsg.role == 'assistant' &&
                          (swipeCount > 1 || isLatestAssistant)) ...[
                        _AvgActionChip(
                          icon: Icons.chevron_left_rounded,
                          enabled: swipeIndex > 0,
                          onTap: swipeIndex > 0
                              ? () => widget.onSwipe?.call(activeMsg, -1)
                              : null,
                          color: subtleTextColor,
                        ),
                        Text(
                          '${swipeIndex + 1}/$swipeCount',
                          style: TextStyle(
                            fontSize: 11,
                            color: subtleTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        _AvgActionChip(
                          icon:
                              swipeIndex == swipeCount - 1 && isLatestAssistant
                              ? Icons.auto_awesome_rounded
                              : Icons.chevron_right_rounded,
                          enabled:
                              swipeIndex < swipeCount - 1 || isLatestAssistant,
                          onTap:
                              (swipeIndex < swipeCount - 1 || isLatestAssistant)
                              ? () => widget.onSwipe?.call(activeMsg, 1)
                              : null,
                          color: widget.characterAccent,
                        ),
                      ],
                      const Spacer(),
                      if (isLatestAssistant && widget.onRegenerate != null)
                        _AvgActionChip(
                          icon: Icons.refresh_rounded,
                          label: '重说',
                          enabled: true,
                          onTap: widget.onRegenerate,
                          color: subtleTextColor,
                        ),
                      if (isLatestAssistant &&
                          widget.onDirectedRegenerate != null)
                        _AvgActionChip(
                          icon: Icons.auto_fix_high_rounded,
                          label: '定向',
                          enabled: true,
                          onTap: widget.onDirectedRegenerate,
                          color: widget.characterAccent,
                        ),
                      if (isLatestAssistant && widget.onContinue != null)
                        _AvgActionChip(
                          icon: Icons.fast_forward_rounded,
                          label: '续写',
                          enabled: true,
                          onTap: widget.onContinue,
                          color: subtleTextColor,
                        ),
                      if (!showingStream &&
                          activeMsg != null &&
                          widget.onEdit != null)
                        _AvgActionChip(
                          icon: Icons.edit_outlined,
                          enabled: true,
                          onTap: () => widget.onEdit!(activeMsg),
                          color: subtleTextColor,
                        ),
                      _AvgActionChip(
                        icon: Icons.forum_outlined,
                        label: '切回列表',
                        enabled: true,
                        onTap: widget.onExitAvg,
                        color: widget.characterAccent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback? onTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? const Color(0xE6FFFFFF)
                : Colors.white.withValues(alpha: 0.28),
          ),
        ),
      ),
    );
  }
}

class _AvgActionChip extends StatelessWidget {
  final IconData icon;
  final String? label;
  final bool enabled;
  final Color color;
  final VoidCallback? onTap;

  const _AvgActionChip({
    required this.icon,
    this.label,
    required this.enabled,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = enabled ? color : color.withValues(alpha: 0.3);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: effectiveColor),
            if (label != null) ...[
              const SizedBox(width: 2),
              Text(
                label!,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: effectiveColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
