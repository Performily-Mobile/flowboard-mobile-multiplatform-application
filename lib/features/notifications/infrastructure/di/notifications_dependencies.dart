import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/feature_route_registry.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_benefits_use_case.dart';
import 'package:flowboard/features/notifications/application/service/unread_notifications_tracker.dart';
import 'package:flowboard/features/notifications/application/usecase/get_notifications_use_case.dart';
import 'package:flowboard/features/notifications/application/usecase/mark_notifications_as_read_use_case.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_read_store.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_source_repository.dart';
import 'package:flowboard/features/notifications/infrastructure/local/secure_notification_read_store.dart';
import 'package:flowboard/features/notifications/infrastructure/repository/notification_source_repository_impl.dart';
import 'package:flowboard/features/notifications/presentation/ui/navigation/notifications_navigation.dart';
import 'package:flowboard/features/notifications/presentation/viewmodel/notifications_view_model.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslips_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_my_requests_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_pending_approvals_use_case.dart';

/// Registers the notifications context. It must run after Request, Payroll and Benefits, whose use
/// cases feed the notices.
void setupNotificationsDependencies() {
  getIt
    ..registerLazySingleton<NotificationSourceRepository>(() => NotificationSourceRepositoryImpl(
          getMyRequests: getIt<GetMyRequestsUseCase>(),
          getPendingApprovals: getIt<GetPendingApprovalsUseCase>(),
          getMyPayslips: getIt<GetMyPayslipsUseCase>(),
          getMyBenefits: getIt<GetMyBenefitsUseCase>(),
          currentEmployeeProvider: getIt<CurrentEmployeeProvider>(),
        ))
    ..registerLazySingleton<NotificationReadStore>(() => SecureNotificationReadStore(
          storage: const FlutterSecureStorage(),
          currentEmployeeProvider: getIt<CurrentEmployeeProvider>(),
        ))
    ..registerLazySingleton<GetNotificationsUseCase>(() => GetNotificationsUseCase(
          sources: getIt<NotificationSourceRepository>(),
          readStore: getIt<NotificationReadStore>(),
        ))
    ..registerLazySingleton<MarkNotificationsAsReadUseCase>(
        () => MarkNotificationsAsReadUseCase(readStore: getIt<NotificationReadStore>()))
    ..registerLazySingleton<UnreadNotificationsTracker>(
        () => UnreadNotificationsTracker(getNotifications: getIt<GetNotificationsUseCase>()))
    ..registerFactory<NotificationsViewModel>(() => NotificationsViewModel(
          getNotifications: getIt<GetNotificationsUseCase>(),
          markAsRead: getIt<MarkNotificationsAsReadUseCase>(),
          unreadTracker: getIt<UnreadNotificationsTracker>(),
        ));

  getIt<FeatureRouteRegistry>().register(NotificationsNavigation.pageFor);
}
