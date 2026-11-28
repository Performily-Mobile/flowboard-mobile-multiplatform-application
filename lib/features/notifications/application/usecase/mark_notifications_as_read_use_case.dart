import 'package:flowboard/features/notifications/domain/repository/notification_read_store.dart';

/// Marks notices as read on this device.
class MarkNotificationsAsReadUseCase {
  /// Creates the use case.
  const MarkNotificationsAsReadUseCase({required this.readStore});

  final NotificationReadStore readStore;

  /// Marks [ids] as read; an empty list does nothing.
  Future<void> execute(Iterable<String> ids) async {
    if (ids.isEmpty) return;
    await readStore.markAsRead(ids);
  }
}
