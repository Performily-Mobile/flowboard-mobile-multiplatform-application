import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_benefits_use_case.dart';
import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/entity/notification_feed.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_source_repository.dart';
import 'package:flowboard/features/notifications/infrastructure/mapper/notification_mapper.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslips_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_my_requests_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_pending_approvals_use_case.dart';

/// Reads the own requests, pending approvals, payslips and benefits through the use cases of their
/// bounded contexts, in parallel, and turns them into notices.
///
/// A source that fails is skipped, so the other notices are still shown; the feed fails only when
/// no source could be read.
class NotificationSourceRepositoryImpl implements NotificationSourceRepository {
  /// Creates the repository.
  const NotificationSourceRepositoryImpl({
    required this.getMyRequests,
    required this.getPendingApprovals,
    required this.getMyPayslips,
    required this.getMyBenefits,
  });

  final GetMyRequestsUseCase getMyRequests;
  final GetPendingApprovalsUseCase getPendingApprovals;
  final GetMyPayslipsUseCase getMyPayslips;
  final GetMyBenefitsUseCase getMyBenefits;

  @override
  Future<NotificationFeed> getNotifications() async {
    final DateTime now = BusinessClock.now();
    final List<_SourceResult> results = await Future.wait(<Future<_SourceResult>>[
      _read(() async => NotificationMapper.fromRequests((await getMyRequests.execute()).items, now)),
      _read(() async => NotificationMapper.fromPendingApprovals(await getPendingApprovals.execute())),
      _read(() async => NotificationMapper.fromPayslips(await getMyPayslips.execute(now.year), now)),
      _read(() async => NotificationMapper.fromPayslips(await getMyPayslips.execute(now.year - 1), now)),
      _read(() async => NotificationMapper.fromBenefits(await getMyBenefits.execute(), now)),
    ]);
    final List<_SourceResult> read = results.where((_SourceResult r) => r.error == null).toList();
    if (read.isEmpty) throw results.first.error!;
    final Map<String, AppNotification> unique = <String, AppNotification>{};
    for (final _SourceResult result in read) {
      for (final AppNotification notification in result.notifications) {
        unique.putIfAbsent(notification.id, () => notification);
      }
    }
    return NotificationFeed(
      notifications: unique.values.toList(),
      hasMissingSources: read.length < results.length,
    );
  }

  static Future<_SourceResult> _read(Future<List<AppNotification>> Function() source) async {
    try {
      return _SourceResult(await source());
    } catch (error) {
      return _SourceResult(const <AppNotification>[], error: error);
    }
  }
}

class _SourceResult {
  const _SourceResult(this.notifications, {this.error});

  final List<AppNotification> notifications;
  final Object? error;
}
