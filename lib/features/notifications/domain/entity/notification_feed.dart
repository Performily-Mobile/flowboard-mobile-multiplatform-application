import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';

/// Notices of the signed-in employee.
class NotificationFeed {
  /// Creates the feed.
  const NotificationFeed({required this.notifications, required this.hasMissingSources});

  /// Notices, newest first.
  final List<AppNotification> notifications;

  /// True when at least one source (requests, payslips, benefits) could not be read.
  final bool hasMissingSources;

  /// Number of notices not read yet.
  int get unreadCount => notifications.where((AppNotification n) => !n.isRead).length;

  /// Copy with other notices.
  NotificationFeed withNotifications(List<AppNotification> notifications) =>
      NotificationFeed(notifications: notifications, hasMissingSources: hasMissingSources);
}
