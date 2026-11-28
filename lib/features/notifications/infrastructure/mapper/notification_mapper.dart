import 'package:flowboard/features/benefits/domain/entity/benefit_assignment.dart';
import 'package:flowboard/features/benefits/domain/entity/employee_benefits.dart';
import 'package:flowboard/features/benefits/domain/valueobject/assignment_status.dart';
import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/valueobject/notification_category.dart';
import 'package:flowboard/features/notifications/domain/valueobject/notification_target.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip.dart';
import 'package:flowboard/features/payroll/domain/valueobject/payment_status.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_page.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';

/// Turns requests, pending approvals, payslips and benefits into notices, with the same rules as
/// the native app: only events of the last [windowDays] days, and benefits that expire within
/// [expiryNoticeDays] days.
class NotificationMapper {
  const NotificationMapper._();

  /// Days back a change still counts as a notice.
  static const int windowDays = 60;

  /// Days before the end date a benefit is announced as about to expire.
  static const int expiryNoticeDays = 15;

  static const List<String> _months = <String>[
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  static String _dayLabel(DateTime date) => '${date.day} de ${_months[date.month - 1]}';

  /// Approved, rejected and returned requests: one notice for the last change of each.
  static List<AppNotification> fromRequests(List<Request> requests, DateTime now) {
    final DateTime since = now.subtract(const Duration(days: windowDays));
    final List<AppNotification> result = <AppNotification>[];
    for (final Request request in requests) {
      final RequestHistoryEntry? change = request.lastChange;
      if (change == null || change.occurredAt.isBefore(since)) continue;
      final String type = '«${request.requestTypeName}»';
      final String actor = (change.actorName?.trim().isNotEmpty ?? false) ? change.actorName!.trim() : request.approverName;
      final String? comment = (change.comment?.trim().isNotEmpty ?? false) ? change.comment!.trim() : null;
      final (String title, String message)? text = switch (request.status) {
        RequestStatus.approved => ('Solicitud aprobada', '$actor aprobó tu solicitud $type.'),
        RequestStatus.rejected => (
            'Solicitud rechazada',
            '$actor rechazó tu solicitud $type.${comment == null ? '' : ' Motivo: $comment'}',
          ),
        RequestStatus.underReview => (
            'Solicitud devuelta',
            '$actor te pidió revisar tu solicitud $type.${comment == null ? '' : ' Comentario: $comment'}',
          ),
        RequestStatus.inProgress || RequestStatus.cancelled => null,
      };
      if (text == null) continue;
      result.add(AppNotification(
        id: 'request-${request.id}-${request.status.name}-${change.id}',
        category: NotificationCategory.request,
        title: text.$1,
        message: text.$2,
        occurredAt: change.occurredAt,
        target: RequestNotificationTarget(request.id),
      ));
    }
    return result;
  }

  /// One notice with the number of requests waiting for the employee's approval.
  static List<AppNotification> fromPendingApprovals(RequestPage page) {
    final int count = page.totalItems;
    if (count <= 0 || page.items.isEmpty) return const <AppNotification>[];
    final Request newest =
        page.items.reduce((Request a, Request b) => a.submittedAt.isAfter(b.submittedAt) ? a : b);
    return <AppNotification>[
      AppNotification(
        id: 'approvals-$count-${newest.id}',
        category: NotificationCategory.approval,
        title: count == 1 ? '1 solicitud por aprobar' : '$count solicitudes por aprobar',
        message: 'La más reciente es de ${newest.requesterName}: «${newest.requestTypeName}».',
        occurredAt: newest.submittedAt,
        target: const PendingApprovalsNotificationTarget(),
      ),
    ];
  }

  /// Most recent requests of the HR inbox that get their own notice.
  static const int hrInboxLimit = 5;

  /// Notices of the HR inbox, which is a request-focused feed: one notice for each of the newest
  /// pending requests, so HR opens each one straight on its review screen, plus a summary with the
  /// total when there are more than [hrInboxLimit] (otherwise the notices already cover them all).
  ///
  /// [page] must be sorted from the newest, as the use case returns it for this.
  static List<AppNotification> fromHrInbox(RequestPage page) {
    final int total = page.totalItems;
    if (total <= 0 || page.items.isEmpty) return const <AppNotification>[];
    final List<Request> newest = List<Request>.of(page.items)
      ..sort((Request a, Request b) => b.submittedAt.compareTo(a.submittedAt));
    final List<AppNotification> result = <AppNotification>[];
    if (total > hrInboxLimit) {
      result.add(AppNotification(
        id: 'review-summary-$total-${newest.first.id}',
        category: NotificationCategory.approval,
        title: '$total solicitudes por aprobar',
        message: 'Aquí se muestran las $hrInboxLimit más recientes; el resto está en Solicitudes.',
        occurredAt: newest.first.submittedAt,
        target: const PendingApprovalsNotificationTarget(),
      ));
    }
    for (final Request request in newest.take(hrInboxLimit)) {
      result.add(AppNotification(
        id: 'review-${request.id}',
        category: NotificationCategory.approval,
        title: 'Nueva solicitud por aprobar',
        message: '${request.requesterName} envió «${request.requestTypeName}».',
        occurredAt: request.submittedAt,
        target: ReviewRequestNotificationTarget(request.id),
      ));
    }
    return result;
  }

  /// Published, paid and observed payslips.
  static List<AppNotification> fromPayslips(List<Payslip> payslips, DateTime today) {
    final DateTime since = _day(today).subtract(const Duration(days: windowDays));
    final List<AppNotification> result = <AppNotification>[];
    for (final Payslip payslip in payslips) {
      final String period = payslip.period.inlineLabel;
      final PayslipNotificationTarget target = PayslipNotificationTarget(payslip.id);
      final DateTime issued = _day(payslip.issueDate);
      final bool recent = !issued.isBefore(since);
      if (recent) {
        result.add(AppNotification(
          id: 'payslip-${payslip.id}-published',
          category: NotificationCategory.payslip,
          title: 'Boleta disponible',
          message: 'Ya puedes ver tu boleta de $period.',
          occurredAt: issued,
          target: target,
        ));
      }
      final DateTime? paidOn = payslip.payment.paidOn;
      if (payslip.payment.status == PaymentStatus.paid && paidOn != null && !_day(paidOn).isBefore(since)) {
        result.add(AppNotification(
          id: 'payslip-${payslip.id}-paid',
          category: NotificationCategory.payslip,
          title: 'Sueldo depositado',
          message: 'Se depositó el neto de tu boleta de $period.',
          occurredAt: _day(paidOn),
          target: target,
        ));
      }
      if (payslip.payment.status == PaymentStatus.observed && recent) {
        final String? reason = payslip.payment.observationReason;
        result.add(AppNotification(
          id: 'payslip-${payslip.id}-observed',
          category: NotificationCategory.payslip,
          title: 'Depósito observado',
          message: 'Hay una observación en el pago de $period${reason == null ? '.' : ': $reason'}',
          occurredAt: issued,
          target: target,
        ));
      }
    }
    return result;
  }

  /// Benefits assigned recently, about to expire or delivered.
  static List<AppNotification> fromBenefits(EmployeeBenefits benefits, DateTime today) {
    final DateTime day = _day(today);
    final DateTime since = day.subtract(const Duration(days: windowDays));
    final List<AppNotification> result = <AppNotification>[];
    for (final BenefitAssignment assignment in benefits.current) {
      final String name = '«${assignment.benefitTypeName}»';
      final DateTime start = _day(assignment.startDate);
      final DateTime end = _day(assignment.endDate);
      final DateTime noticeFrom = end.subtract(const Duration(days: expiryNoticeDays));
      if (assignment.status == AssignmentStatus.assigned && !start.isBefore(since) && !start.isAfter(day)) {
        result.add(AppNotification(
          id: 'benefit-${assignment.id}-assigned',
          category: NotificationCategory.benefit,
          title: 'Nuevo beneficio',
          message: 'Se te asignó $name.',
          occurredAt: start,
          target: const MyBenefitsNotificationTarget(),
        ));
      }
      if (!end.isBefore(day) && !noticeFrom.isAfter(day)) {
        result.add(AppNotification(
          id: 'benefit-${assignment.id}-expiring',
          category: NotificationCategory.benefit,
          title: 'Beneficio por vencer',
          message: '$name vence el ${_dayLabel(end)}.',
          occurredAt: noticeFrom.isAfter(start) ? noticeFrom : start,
          target: const MyBenefitsNotificationTarget(),
        ));
      }
    }
    for (final BenefitAssignment assignment in benefits.delivered) {
      final DateTime? deliveredOn = assignment.delivery?.deliveredOn;
      if (deliveredOn == null || _day(deliveredOn).isBefore(since)) continue;
      result.add(AppNotification(
        id: 'benefit-${assignment.id}-delivered',
        category: NotificationCategory.benefit,
        title: 'Beneficio entregado',
        message: 'Recibiste «${assignment.benefitTypeName}» el ${_dayLabel(deliveredOn)}.',
        occurredAt: _day(deliveredOn),
        target: const MyBenefitsNotificationTarget(),
      ));
    }
    return result;
  }
}
