import 'package:flutter/material.dart';

/// Page transition used while the motion effects are on.
///
/// The new page slides in a little from the right while it grows and fades in; the page below
/// moves slightly to the left and shrinks, which gives depth without long movements. When the
/// phone asks to reduce animations it falls back to a plain fade.
class MotionPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates the builder.
  const MotionPageTransitionsBuilder();

  static final Animatable<Offset> _enterSlide =
      Tween<Offset>(begin: const Offset(0.12, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic));
  static final Animatable<double> _enterScale =
      Tween<double>(begin: 0.965, end: 1).chain(CurveTween(curve: Curves.easeOutCubic));
  static final Animatable<double> _enterFade = CurveTween(curve: const Interval(0, 0.7, curve: Curves.easeOut));
  static final Animatable<Offset> _exitSlide =
      Tween<Offset>(begin: Offset.zero, end: const Offset(-0.06, 0)).chain(CurveTween(curve: Curves.easeOutCubic));
  static final Animatable<double> _exitScale =
      Tween<double>(begin: 1, end: 0.97).chain(CurveTween(curve: Curves.easeOutCubic));

  /// [theme] with this transition on every platform when [enabled]; otherwise [theme] unchanged.
  static ThemeData apply(ThemeData theme, {required bool enabled}) {
    if (!enabled) return theme;
    return theme.copyWith(
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          for (final TargetPlatform platform in TargetPlatform.values) platform: const MotionPageTransitionsBuilder(),
        },
      ),
    );
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return SlideTransition(
      position: secondaryAnimation.drive(_exitSlide),
      child: ScaleTransition(
        scale: secondaryAnimation.drive(_exitScale),
        child: SlideTransition(
          position: animation.drive(_enterSlide),
          child: ScaleTransition(
            scale: animation.drive(_enterScale),
            child: FadeTransition(opacity: animation.drive(_enterFade), child: child),
          ),
        ),
      ),
    );
  }
}
