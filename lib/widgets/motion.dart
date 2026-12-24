import 'package:flutter/material.dart';

/// Motion building blocks. Durations and curves live here so every animation
/// in the app moves the same way, and every one of them is skipped when the
/// phone's "remove animations" setting is on.
abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 700);
  static const enter = Curves.easeOutCubic;

  /// [d], or zero when the user asked for no animation.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

/// Fades a page in with a small rise. Give it a new key per page and it plays
/// each time that page is opened (used for tab changes).
class PageFadeIn extends StatelessWidget {
  final Widget child;
  const PageFadeIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final duration = Motion.of(context, Motion.medium);
    if (duration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Motion.enter,
      child: child,
      builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
              offset: Offset(0, 10 * (1 - t)), child: child)),
    );
  }
}

/// Counts a whole number up from zero the first time it is shown, and between
/// values afterwards.
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle style;
  const CountUp({super.key, required this.value, required this.style});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value),
        duration: Motion.of(context, Motion.slow),
        curve: Motion.enter,
        builder: (context, v, _) => Text('$v', style: style),
      );
}

/// Shrinks its child slightly while a finger is on it, so cards feel pressed.
/// It only listens to raw pointer events, so taps and scrolls still go to the
/// widget inside.
class PressScale extends StatefulWidget {
  final Widget child;
  const PressScale({super.key, required this.child});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down ? .975 : 1,
          duration: Motion.of(context, const Duration(milliseconds: 110)),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}
