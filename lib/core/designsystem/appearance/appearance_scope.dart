import 'package:flutter/widgets.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_settings.dart';

/// Gives the [AppearanceSettings] to every screen and rebuilds them when they change.
class AppearanceScope extends InheritedNotifier<AppearanceSettings> {
  /// Creates the scope.
  const AppearanceScope({super.key, required AppearanceSettings settings, required super.child})
      : super(notifier: settings);

  /// Settings of the app, or null outside the scope (for example in tests).
  static AppearanceSettings? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceScope>()?.notifier;

  /// Settings of the app.
  static AppearanceSettings of(BuildContext context) {
    final AppearanceSettings? settings = maybeOf(context);
    assert(settings != null, 'No AppearanceScope above this widget.');
    return settings!;
  }

  /// True when the motion effects are on and the phone does not ask to reduce animations.
  static bool motionOf(BuildContext context) {
    final AppearanceSettings? settings = maybeOf(context);
    if (settings == null || !settings.motionEffects) return false;
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }
}
