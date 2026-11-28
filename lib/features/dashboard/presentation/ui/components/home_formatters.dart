import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';

/// Texts of the employee home.
class HomeFormatters {
  const HomeFormatters._();

  static const List<String> _months = <String>[
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  /// Clock time "08:52", or "--:--" when there is no punch.
  static String time(DateTime? value) {
    if (value == null) return '--:--';
    return '${_two(value.hour)}:${_two(value.minute)}';
  }

  /// Duration as "5 h 12 min", "45 min" or "0 min".
  static String duration(Duration value) {
    final int hours = value.inHours;
    final int minutes = value.inMinutes.remainder(60);
    if (hours == 0) return '$minutes min';
    if (minutes == 0) return '$hours h';
    return '$hours h $minutes min';
  }

  /// Decimal number without trailing zeros: "12", "12.5".
  static String number(double value) => value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  /// "1 día" or "N días".
  static String days(double value) => value == 1 ? '1 día' : '${number(value)} días';

  /// Hours as "139.8 h".
  static String hours(double value) => '${number(value)} h';

  /// "Usaste 12 de 24.5 días".
  static String vacationUsage(VacationSummary vacation) {
    return 'Usaste ${number(vacation.usedDays)} de ${days(vacation.accruedDays)}';
  }

  /// "Sin tardanzas", "1 tardanza" or "N tardanzas".
  static String lateness(int count) {
    if (count == 0) return 'Sin tardanzas este mes';
    return count == 1 ? '1 tardanza este mes' : '$count tardanzas este mes';
  }

  /// "+3.5 h extra" or "Sin horas extra".
  static String overtime(double value) => value <= 0 ? 'Sin horas extra' : '+${hours(value)} extra';

  /// "3 pendientes · 1 en revisión", leaving out the parts that are zero.
  static String openRequests(MyRequestsSummary requests) {
    final List<String> parts = <String>[
      if (requests.pendingCount > 0)
        requests.pendingCount == 1 ? '1 pendiente' : '${requests.pendingCount} pendientes',
      if (requests.underReviewCount > 0) '${requests.underReviewCount} en revisión',
    ];
    return parts.isEmpty ? 'Ninguna en curso' : parts.join(' · ');
  }

  /// Period of a request: "17/11 · 2 horas", "27/10 · 1 día" or "23/11 al 27/11 · 5 días".
  static String requestPeriod(HomeRequest request) {
    final DateTime? start = request.startDate;
    final DateTime? end = request.endDate;
    final double? requestHours = request.hours;
    if (start == null) return 'Sin fecha';
    if (requestHours != null) {
      return '${shortDate(start)} · ${requestHours == 1 ? '1 hora' : '${number(requestHours)} horas'}';
    }
    final String amount = request.days == 1 ? '1 día' : '${request.days} días';
    if (end == null || _sameDay(start, end)) return '${shortDate(start)} · $amount';
    return '${shortDate(start)} al ${shortDate(end)} · $amount';
  }

  /// Label of a request status.
  static String requestStatus(HomeRequestStatus status) => switch (status) {
        HomeRequestStatus.pending => 'Pendiente',
        HomeRequestStatus.underReview => 'En revisión',
        HomeRequestStatus.approved => 'Aprobada',
        HomeRequestStatus.rejected => 'Rechazada',
        HomeRequestStatus.cancelled => 'Cancelada',
      };

  /// "Boleta de octubre 2026".
  static String payslipTitle(LatestPayslip payslip) {
    final String name = _months[payslip.month - 1];
    return 'Boleta de $name ${payslip.year}';
  }

  /// "Publicada el 05/11 · Pagada".
  static String payslipDetail(LatestPayslip payslip) {
    final DateTime? published = payslip.publishedAt;
    final String status = switch (payslip.paymentStatus) {
      HomePaymentStatus.pending => 'Pago pendiente',
      HomePaymentStatus.paid => 'Pagada',
      HomePaymentStatus.observed => 'Pago observado',
    };
    return published == null ? status : 'Publicada el ${shortDate(published)} · $status';
  }

  /// Text of an alert of the home.
  static String alert(HomeAlert alert) {
    switch (alert.kind) {
      case HomeAlertKind.requestNeedsInformation:
        final String? title = alert.title;
        if (alert.count == 1 && title != null) return '$title: te pidieron más información';
        return '${alert.count} solicitudes necesitan más información';
      case HomeAlertKind.attendanceToJustify:
        return alert.count == 1 ? 'Tienes 1 día por justificar' : 'Tienes ${alert.count} días por justificar';
      case HomeAlertKind.newPayslip:
        final LatestPayslip? payslip = alert.payslip;
        if (payslip == null) return 'Tienes una boleta nueva';
        return 'Ya está disponible tu ${payslipTitle(payslip).toLowerCase()}';
      case HomeAlertKind.vacationToTake:
        return 'Tienes ${days(alert.days ?? 0)} de vacaciones por gozar';
    }
  }

  /// Date "dd/MM".
  static String shortDate(DateTime date) => '${_two(date.day)}/${_two(date.month)}';

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static String _two(int value) => value.toString().padLeft(2, '0');
}
