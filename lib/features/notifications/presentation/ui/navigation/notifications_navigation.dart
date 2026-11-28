import 'package:flutter/widgets.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/features/notifications/presentation/ui/screens/notifications_screen.dart';

/// Screens of the notifications context.
class NotificationsNavigation {
  const NotificationsNavigation._();

  /// Page of [settings], or null when the route belongs to another context.
  static Widget? pageFor(RouteSettings settings) {
    if (settings.name == AppRoutes.notifications) return const NotificationsScreen();
    return null;
  }
}
