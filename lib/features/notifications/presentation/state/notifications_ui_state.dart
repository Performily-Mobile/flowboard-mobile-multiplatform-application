import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';

const Object _keep = Object();

/// Filter of the inbox.
enum NotificationFilter {
  all('Todas'),
  unread('No leídas');

  const NotificationFilter(this.label);

  final String label;
}

/// State of the notifications screen.
class NotificationsUiState {
  /// Creates the state.
  const NotificationsUiState({
    this.notifications = const <AppNotification>[],
    this.filter = NotificationFilter.all,
    this.isLoading = true,
    this.isRefreshing = false,
    this.errorMessage,
    this.hasMissingSources = false,
  });

  final List<AppNotification> notifications;
  final NotificationFilter filter;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final bool hasMissingSources;

  /// Number of notices not read yet.
  int get unreadCount => notifications.where((AppNotification n) => !n.isRead).length;

  /// Notices shown with the current filter.
  List<AppNotification> get visibleNotifications => switch (filter) {
        NotificationFilter.all => notifications,
        NotificationFilter.unread => notifications.where((AppNotification n) => !n.isRead).toList(),
      };

  NotificationsUiState copyWith({
    List<AppNotification>? notifications,
    NotificationFilter? filter,
    bool? isLoading,
    bool? isRefreshing,
    Object? errorMessage = _keep,
    bool? hasMissingSources,
  }) {
    return NotificationsUiState(
      notifications: notifications ?? this.notifications,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      hasMissingSources: hasMissingSources ?? this.hasMissingSources,
    );
  }
}
