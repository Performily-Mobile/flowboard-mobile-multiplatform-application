import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/features/notifications/application/service/unread_notifications_tracker.dart';

/// Bell of the home with the number of unread notices ("9+" from ten); it opens the inbox.
///
/// It refreshes the count when it appears, and listens to the shared tracker, so the badge clears
/// as soon as the notices are read.
class NotificationsBell extends StatefulWidget {
  /// Creates the bell.
  const NotificationsBell({super.key});

  @override
  State<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends State<NotificationsBell> {
  final UnreadNotificationsTracker _tracker = getIt<UnreadNotificationsTracker>();

  @override
  void initState() {
    super.initState();
    _tracker.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _tracker.count,
      builder: (BuildContext context, int unread, Widget? child) {
        final String label = unread == 0
            ? 'Notificaciones'
            : 'Notificaciones, $unread sin leer';
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        return IconButton(
          tooltip: label,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          padding: EdgeInsets.zero,
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 9 ? '9+' : '$unread'),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Icon(FlowboardIcons.notifications, size: 22, color: scheme.onSurface),
            ),
          ),
        );
      },
    );
  }
}

/// Small count badge for a menu row, hidden when there is nothing unread.
class UnreadNotificationsCount extends StatelessWidget {
  /// Creates the badge.
  const UnreadNotificationsCount({super.key});

  @override
  Widget build(BuildContext context) {
    final UnreadNotificationsTracker tracker = getIt<UnreadNotificationsTracker>();
    return ValueListenableBuilder<int>(
      valueListenable: tracker.count,
      builder: (BuildContext context, int unread, Widget? child) {
        if (unread == 0) return const SizedBox.shrink();
        return Badge(label: Text(unread > 9 ? '9+' : '$unread'));
      },
    );
  }
}
