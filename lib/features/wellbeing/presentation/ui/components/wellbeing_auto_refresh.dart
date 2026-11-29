import 'dart:async';

import 'package:flutter/widgets.dart';

/// Reloads a screen every [refreshInterval] while it is the visible route and the app is in the
/// foreground, like the Android screens that refresh only while they are started.
///
/// Coming back to the app reloads at once. Nothing is requested while another screen covers this
/// one or the app is in the background.
mixin WellbeingAutoRefresh<T extends StatefulWidget> on State<T> {
  /// Time between two reloads of the indicators.
  static const Duration refreshInterval = Duration(seconds: 30);

  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  bool _foreground = true;

  /// Loads the data of the screen; called on every tick.
  Future<void> onRefresh();

  /// Starts the periodic reload; call it from [State.initState].
  void startAutoRefresh() {
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
    _timer = Timer.periodic(refreshInterval, (_) => _tick());
  }

  /// Stops the periodic reload; call it from [State.dispose].
  void stopAutoRefresh() {
    _timer?.cancel();
    _lifecycle?.dispose();
  }

  void _tick() {
    if (!mounted || !_foreground) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    onRefresh();
  }

  void _onLifecycleChange(AppLifecycleState state) {
    final bool resumed = state == AppLifecycleState.resumed;
    if (resumed && !_foreground) {
      _foreground = true;
      _tick();
    } else if (!resumed) {
      _foreground = false;
    }
  }
}
