import 'package:flowboard/features/notifications/domain/entity/notification_feed.dart';

/// Builds the notices from the data of the other bounded contexts.
abstract class NotificationSourceRepository {
  /// Notices of the signed-in employee; it fails only when no source could be read.
  Future<NotificationFeed> getNotifications();
}
