import 'package:material_ui/material_ui.dart';

/// Unified motion tokens combining MaoBox asymmetric snappy curves and Xingye elastic settles.
/// All animations automatically degrade when [reduced] or system reduce-motion is active.
class LunaMotion {
  LunaMotion._();

  // MaoBox asymmetric snappy timings
  static const Duration panelEnter = Duration(milliseconds: 200);
  static const Duration panelExit = Duration(milliseconds: 150);
  static const Curve panelCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  static const Duration drawerDuration = Duration(milliseconds: 260);
  static const Curve drawerCurve = Cubic(0.0, 0.4, 0.2, 1.0);

  static const Duration toastFadeIn = Duration(milliseconds: 210);
  static const Duration toastScaleIn = Duration(milliseconds: 420);
  static const Duration toastExit = Duration(milliseconds: 120);

  // Xingye spring-settle timings for major sheets and transitions
  static const Duration sheetSpringIn = Duration(milliseconds: 233);
  static const Duration sheetExit = Duration(milliseconds: 167);
  static const Curve sheetSpringCurve = Curves.easeOutBack;

  // Chat screen route transition (replaces Duration.zero hard cut)
  static const Duration chatRouteEnter = Duration(milliseconds: 240);
  static const Duration chatRouteExit = Duration(milliseconds: 180);

  // IM <-> AVG pure opacity cross-fade
  static const Duration avgCrossFade = Duration(milliseconds: 500);

  // Micro button press feedback
  static const Duration pressFeedback = Duration(milliseconds: 90);

  /// Returns an effective duration that collapses cleanly when [reduced] is active.
  static Duration adapt(
    BuildContext context,
    Duration normal, {
    bool reduced = false,
    Duration? reducedFallback,
  }) {
    if (reduced || MediaQuery.disableAnimationsOf(context)) {
      return reducedFallback ?? const Duration(milliseconds: 90);
    }
    return normal;
  }

  /// Smooth fade + gentle scale route for entering/leaving [ChatScreen].
  static PageRoute<T> chatRoute<T>({required WidgetBuilder builder}) {
    return PageRouteBuilder<T>(
      transitionDuration: chatRouteEnter,
      reverseTransitionDuration: chatRouteExit,
      pageBuilder: (context, _, _) => builder(context),
      transitionsBuilder: (context, animation, _, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: panelCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

/// Subtle MaoBox-style press-scale tactile feedback wrapper (90ms, 0.95 scale).
class LunaPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  const LunaPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.95,
  });

  @override
  State<LunaPressable> createState() => _LunaPressableState();
}

class _LunaPressableState extends State<LunaPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: LunaMotion.pressFeedback,
        curve: LunaMotion.panelCurve,
        child: widget.child,
      ),
    );
  }
}
