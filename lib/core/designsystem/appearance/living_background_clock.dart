import 'package:flutter/widgets.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';

/// One slow clock shared by every background of the app.
///
/// It only runs while the motion effects are on, so with them off the backgrounds are painted
/// once and cost nothing. Every screen reads the same value, so the lights stay in place when a
/// page slides over another.
class LivingBackgroundClock extends StatefulWidget {
  /// Creates the clock around the app [child].
  const LivingBackgroundClock({super.key, required this.child});

  final Widget child;

  /// Duration of one full loop of the lights; long, so the movement is barely noticed.
  static const Duration period = Duration(seconds: 40);

  /// Running clock, from 0 to 1, or null when the background is still.
  static Animation<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ClockScope>()?.animation;

  @override
  State<LivingBackgroundClock> createState() => _LivingBackgroundClockState();
}

class _LivingBackgroundClockState extends State<LivingBackgroundClock> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: LivingBackgroundClock.period);
  bool _alive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool alive = AppearanceScope.motionOf(context);
    if (alive == _alive) return;
    _alive = alive;
    if (alive) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ClockScope(animation: _alive ? _controller : null, child: widget.child);
  }
}

class _ClockScope extends InheritedWidget {
  const _ClockScope({required this.animation, required super.child});

  final Animation<double>? animation;

  @override
  bool updateShouldNotify(_ClockScope oldWidget) => oldWidget.animation != animation;
}
