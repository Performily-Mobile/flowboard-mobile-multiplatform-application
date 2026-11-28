import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/notifications/application/service/unread_notifications_tracker.dart';
import 'package:flowboard/features/notifications/application/usecase/get_notifications_use_case.dart';
import 'package:flowboard/features/notifications/application/usecase/mark_notifications_as_read_use_case.dart';
import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/entity/notification_feed.dart';
import 'package:flowboard/features/notifications/presentation/state/notifications_ui_state.dart';

/// Loads the inbox, filters it and marks notices as read, keeping the bell badge in step.
class NotificationsViewModel extends ViewModel<NotificationsUiState> {
  /// Creates the view model.
  NotificationsViewModel({
    required this.getNotifications,
    required this.markAsRead,
    required this.unreadTracker,
  }) : super(const NotificationsUiState());

  final GetNotificationsUseCase getNotifications;
  final MarkNotificationsAsReadUseCase markAsRead;
  final UnreadNotificationsTracker unreadTracker;

  static const String _loadError =
      'No se pudieron cargar tus notificaciones. Revisa tu conexión e inténtalo de nuevo.';

  bool _loading = false;

  /// Loads the inbox when the screen opens.
  Future<void> load() => _fetch(isRefresh: false);

  /// Reloads after a pull-to-refresh or a retry.
  Future<void> refresh() => _fetch(isRefresh: true);

  void selectFilter(NotificationFilter filter) =>
      update((NotificationsUiState s) => s.copyWith(filter: filter));

  /// Marks [notification] as read when it is opened.
  void onOpened(AppNotification notification) {
    if (notification.isRead) return;
    _markRead(<String>{notification.id});
  }

  /// "Marcar leídas": marks every unread notice as read.
  void markAllAsRead() {
    _markRead(state.notifications.where((AppNotification n) => !n.isRead).map((AppNotification n) => n.id).toSet());
  }

  void _markRead(Set<String> ids) {
    if (ids.isEmpty) return;
    markAsRead.execute(ids);
    update((NotificationsUiState s) => s.copyWith(
          notifications: s.notifications
              .map((AppNotification n) => ids.contains(n.id) ? n.withRead(true) : n)
              .toList(),
        ));
    unreadTracker.update(state.unreadCount);
  }

  Future<void> _fetch({required bool isRefresh}) async {
    if (_loading) return;
    _loading = true;
    update((NotificationsUiState s) => s.copyWith(
          isLoading: !isRefresh && s.notifications.isEmpty,
          isRefreshing: isRefresh,
          errorMessage: null,
        ));
    try {
      final NotificationFeed feed = await getNotifications.execute();
      unreadTracker.update(feed.unreadCount);
      update((NotificationsUiState s) => s.copyWith(
            notifications: feed.notifications,
            hasMissingSources: feed.hasMissingSources,
            isLoading: false,
            isRefreshing: false,
          ));
    } catch (_) {
      update((NotificationsUiState s) => s.copyWith(isLoading: false, isRefreshing: false, errorMessage: _loadError));
    } finally {
      _loading = false;
    }
  }
}
