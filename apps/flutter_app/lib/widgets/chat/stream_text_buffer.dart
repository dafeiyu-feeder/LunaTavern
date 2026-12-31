import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/reading.dart';
import 'reading_text.dart';

/// Smooth frame-paced typewriter buffer inspired by MaoBox `StreamTextWriter`.
/// Absorbs bursty SSE network chunks and reveals characters evenly at display refresh rate,
/// falling back immediately to direct rendering when streaming ends or [enabled] is false.
class SmoothStreamText extends StatefulWidget {
  final String text;
  final Reading reading;
  final bool dark;
  final bool live;
  final bool enabled;
  final double scale;
  final int? previewLines;
  final VoidCallback? onExpand;
  final VoidCallback? onCollapse;

  const SmoothStreamText(
    this.text,
    this.reading,
    this.dark, {
    super.key,
    this.live = false,
    this.enabled = true,
    this.scale = 1,
    this.previewLines,
    this.onExpand,
    this.onCollapse,
  });

  @override
  State<SmoothStreamText> createState() => SmoothStreamTextState();
}

class SmoothStreamTextState extends State<SmoothStreamText>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  int _shownRunes = 0;
  List<int> _targetRunes = const [];

  bool get _shouldSmooth => widget.live && widget.enabled;

  @override
  void initState() {
    super.initState();
    _syncTarget(initial: true);
  }

  @override
  void didUpdateWidget(SmoothStreamText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.live != widget.live ||
        oldWidget.enabled != widget.enabled) {
      _syncTarget(initial: false);
    }
  }

  /// Immediately flushes all buffered text to screen (e.g. when user taps bubble).
  void flush() {
    if (_shownRunes == _targetRunes.length) return;
    setState(() => _shownRunes = _targetRunes.length);
    _stopTicker();
  }

  void _syncTarget({required bool initial}) {
    final nextRunes = widget.text.runes.toList(growable: false);
    _targetRunes = nextRunes;

    if (!_shouldSmooth) {
      _shownRunes = nextRunes.length;
      _stopTicker();
      return;
    }

    if (initial || _shownRunes > nextRunes.length) {
      // Reveal a small opening slice immediately so the first frame isn't blank.
      _shownRunes = math.min(nextRunes.length, 4);
    }

    if (_shownRunes < nextRunes.length) {
      _startTicker();
    } else {
      _stopTicker();
    }
  }

  void _startTicker() {
    _ticker ??= createTicker(_onTick);
    if (!_ticker!.isActive) {
      _ticker!.start();
    }
  }

  void _stopTicker() {
    if (_ticker != null && _ticker!.isActive) {
      _ticker!.stop();
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted) {
      _stopTicker();
      return;
    }
    final backlog = _targetRunes.length - _shownRunes;
    if (backlog <= 0) {
      _stopTicker();
      return;
    }
    // Adaptive pacing: 1 char/frame when nearly caught up, accelerating smoothly on large bursts.
    final step = backlog <= 6
        ? 1
        : backlog <= 24
            ? 2
            : (backlog / 8).ceil().clamp(3, 24);
    setState(() {
      _shownRunes = math.min(_targetRunes.length, _shownRunes + step);
    });
    if (_shownRunes >= _targetRunes.length) {
      _stopTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final visibleText = (!_shouldSmooth || disableAnim || _shownRunes >= _targetRunes.length)
        ? widget.text
        : String.fromCharCodes(_targetRunes.take(_shownRunes));

    final child = ReadingText(
      visibleText,
      widget.reading,
      widget.dark,
      live: widget.live,
      scale: widget.scale,
      previewLines: widget.previewLines,
      onExpand: widget.onExpand,
      onCollapse: widget.onCollapse,
    );

    if (!_shouldSmooth || disableAnim) return child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: flush,
      child: child,
    );
  }
}
