import 'package:flowboard/features/notifications/domain/valueobject/notification_category.dart';
import 'package:flowboard/features/notifications/domain/valueobject/notification_target.dart';

/// One notice of the inbox. It is built from data that already exists (requests, payslips and
/// benefits), so the backend needs no notifications endpoint.
class AppNotification {
  /// Creates the notice.
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.occurredAt,
    required this.target,
    this.isRead = false,
  });

  /// Stable identifier: the same event always gives the same id, so "read" survives reloads.
  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final DateTime occurredAt;
  final NotificationTarget target;
  final bool isRead;

  /// Copy marked as read or unread.
  AppNotification withRead(bool read) => AppNotification(
        id: id,
        category: category,
        title: title,
        message: message,
        occurredAt: occurredAt,
        target: target,
        isRead: read,
      );
}
