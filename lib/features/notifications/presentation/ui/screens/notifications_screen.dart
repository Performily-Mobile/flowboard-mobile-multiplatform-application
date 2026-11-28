import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_tabs.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/navigation/tab_switcher.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/core/session/user_role.dart';
import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/valueobject/notification_target.dart';
import 'package:flowboard/features/notifications/presentation/state/notifications_ui_state.dart';
import 'package:flowboard/features/notifications/presentation/ui/components/notification_formatters.dart';
import 'package:flowboard/features/notifications/presentation/ui/components/notification_item.dart';
import 'package:flowboard/features/notifications/presentation/viewmodel/notifications_view_model.dart';

/// Inbox of the signed-in user, grouped by day, with the "Todas / No leídas" filter and "Marcar
/// leídas".
///
/// An employee sees the changes of their requests, approvals waiting for them, payslips and
/// benefits. HR sees a feed about requests: the ones waiting in its inbox, each opening its review
/// screen, and the changes of its own requests.
class NotificationsScreen extends StatefulWidget {
  /// Creates the screen.
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsViewModel _viewModel = getIt<NotificationsViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Opens the screen of [notification]. Payslips go through the Boletas tab so the payslip
  /// protection still applies; pending approvals go to the Solicitudes tab; a request of the HR
  /// inbox opens its review screen and the inbox is reloaded when coming back, since it may have
  /// been resolved.
  void _open(AppNotification notification) {
    _viewModel.onOpened(notification);
    final NavigatorState navigator = Navigator.of(context);
    switch (notification.target) {
      case RequestNotificationTarget(:final int requestId):
        navigator.pushNamed(AppRoutes.requestDetail, arguments: requestId);
      case ReviewRequestNotificationTarget(:final int requestId):
        navigator.pushNamed(AppRoutes.reviewRequest, arguments: requestId).then((Object? _) {
          if (mounted) _viewModel.refresh();
        });
      case PendingApprovalsNotificationTarget():
        navigator.maybePop();
        getIt<TabSwitcher>().switchTo(AppRoutes.requests);
      case PayslipNotificationTarget():
        navigator.maybePop();
        getIt<TabSwitcher>().switchTo(AppRoutes.payslips);
      case MyBenefitsNotificationTarget():
        navigator.pushNamed(AppRoutes.myBenefits);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final NotificationsUiState state = _viewModel.state;
        final ThemeData theme = Theme.of(context);
        return Scaffold(
          body: Column(
            children: <Widget>[
              FlowboardTopBar(
                title: 'Notificaciones',
                onBack: () => Navigator.of(context).maybePop(),
                actions: <Widget>[
                  TextButton(
                    onPressed: state.unreadCount == 0 ? null : _viewModel.markAllAsRead,
                    child: const Text('Marcar leídas'),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  0,
                  AppSpacing.screenHorizontal,
                  AppSpacing.m,
                ),
                child: FlowboardTabs<NotificationFilter>(
                  options: NotificationFilter.values,
                  selected: state.filter,
                  onSelect: _viewModel.selectFilter,
                  labelOf: (NotificationFilter filter) => filter == NotificationFilter.unread && state.unreadCount > 0
                      ? '${filter.label} (${state.unreadCount})'
                      : filter.label,
                ),
              ),
              Expanded(
                child: state.isLoading
                    ? const IgnorePointer(child: SkeletonList(itemCount: 6))
                    : RefreshIndicator(onRefresh: _viewModel.refresh, child: _content(state, theme)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(NotificationsUiState state, ThemeData theme) {
    final EdgeInsets padding = EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      0,
      AppSpacing.screenHorizontal,
      AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
    );
    final String? error = state.errorMessage;
    if (error != null) {
      return ListView(
        padding: padding,
        children: <Widget>[
          _MessageState(
            icon: FlowboardIcons.warning,
            title: 'No se pudieron cargar tus notificaciones',
            message: error,
            action: FilledButton.tonal(onPressed: _viewModel.refresh, child: const Text('Reintentar')),
          ),
        ],
      );
    }
    final List<AppNotification> visible = state.visibleNotifications;
    if (visible.isEmpty) {
      final bool unreadFilter = state.filter == NotificationFilter.unread;
      final bool isHr = getIt<CurrentEmployeeProvider>().currentRole() == UserRole.humanResources;
      return ListView(
        padding: padding,
        children: <Widget>[
          _MessageState(
            icon: unreadFilter ? FlowboardIcons.checkCircle : FlowboardIcons.notifications,
            title: unreadFilter ? 'Estás al día' : 'Sin notificaciones',
            message: unreadFilter
                ? 'No tienes notificaciones sin leer.'
                : isHr
                    ? 'Aquí verás las solicitudes por aprobar y los cambios de tus solicitudes.'
                    : 'Aquí verás los cambios de tus solicitudes, tus boletas y tus beneficios.',
          ),
        ],
      );
    }

    final DateTime now = BusinessClock.now();
    final Map<String, List<AppNotification>> groups = <String, List<AppNotification>>{};
    for (final AppNotification notification in visible) {
      groups.putIfAbsent(NotificationFormatters.group(notification.occurredAt, now), () => <AppNotification>[])
          .add(notification);
    }
    return ListView(
      padding: padding,
      children: <Widget>[
        if (state.hasMissingSources)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.m),
            child: GlassCard(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Row(
                spacing: AppSpacing.s,
                children: <Widget>[
                  Icon(FlowboardIcons.info, size: 18, color: theme.colorScheme.onSurfaceVariant),
                  Expanded(
                    child: Text(
                      'Algunas notificaciones no se pudieron cargar. Desliza hacia abajo para reintentar.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        for (final MapEntry<String, List<AppNotification>> group in groups.entries) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.s, 0, AppSpacing.s),
            child: Semantics(
              header: true,
              child: Text(
                group.key,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          GlassCard(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < group.value.length; i++) ...<Widget>[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 68),
                        child: Divider(height: 1, color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                      ),
                    NotificationItem(
                      key: ValueKey<String>(group.value[i].id),
                      notification: group.value[i],
                      time: NotificationFormatters.relativeTime(group.value[i].occurredAt, now),
                      onTap: () => _open(group.value[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
        ],
      ],
    );
  }
}

/// Centered message for the empty and error states.
class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.title, required this.message, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 72),
      child: Column(
        spacing: AppSpacing.s,
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primaryContainer),
            child: Icon(icon, size: 28, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...<Widget>[const SizedBox(height: AppSpacing.s), action!],
        ],
      ),
    );
  }
}
