import 'package:flutter/foundation.dart';
import 'package:flowboard/features/notifications/application/usecase/get_notifications_use_case.dart';
import 'package:flowboard/features/notifications/domain/entity/notification_feed.dart';

/// Single source of the number of unread notices for the whole app.
///
/// The notifications screen reports every change (load, open, "Marcar leídas") and the bell of the
/// home and the "Más" menu listen to [count], so the badge clears as soon as the notices are read.
class UnreadNotificationsTracker {
  /// Creates the tracker.
  UnreadNotificationsTracker({required this.getNotifications});

  final GetNotificationsUseCase getNotifications;

  /// Number of notices the signed-in employee has not read yet.
  final ValueNotifier<int> count = ValueNotifier<int>(0);

  /// Reads the notices again and updates [count]; a failure keeps the last known value.
  Future<void> refresh() async {
    try {
      final NotificationFeed feed = await getNotifications.execute();
      count.value = feed.unreadCount;
    } catch (_) {
      // The badge keeps its last value; the inbox shows the error when it is opened.
    }
  }

  /// Sets the count from a list that is already loaded.
  void update(int unread) => count.value = unread;
}
