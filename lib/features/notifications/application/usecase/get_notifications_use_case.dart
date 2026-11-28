import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/entity/notification_feed.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_read_store.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_source_repository.dart';

/// Gets the notices of the signed-in employee, marks the ones already read and sorts them newest
/// first.
class GetNotificationsUseCase {
  /// Creates the use case.
  const GetNotificationsUseCase({required this.sources, required this.readStore});

  final NotificationSourceRepository sources;
  final NotificationReadStore readStore;

  /// Notices of the signed-in employee.
  Future<NotificationFeed> execute() async {
    final NotificationFeed feed = await sources.getNotifications();
    final Set<String> read = await readStore.readIds();
    final List<AppNotification> notifications = feed.notifications
        .map((AppNotification n) => n.withRead(read.contains(n.id)))
        .toList()
      ..sort((AppNotification a, AppNotification b) => b.occurredAt.compareTo(a.occurredAt));
    return feed.withNotifications(notifications);
  }
}
