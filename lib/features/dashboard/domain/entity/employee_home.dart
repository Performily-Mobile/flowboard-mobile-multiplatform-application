/// Home of the employee: today's workday, attendance of the month, vacation, requests and the
/// latest payslip.
///
/// Every section is loaded independently: a null value means that section could not be obtained.
class EmployeeHome {
  /// Creates the home.
  const EmployeeHome({
    required this.firstName,
    required this.attendance,
    required this.vacation,
    required this.requests,
    required this.payslips,
    this.benefits,
    required this.loadedAt,
  });

  /// Unused vacation days from which the employee is reminded to take them.
  static const int vacationToTakeDays = 30;

  /// Days during which a published payslip is announced as new.
  static const int newPayslipDays = 10;

  /// Maximum number of alerts shown at the top of the home.
  static const int maxAlerts = 3;

  /// First name of the signed-in employee, used in the greeting.
  final String? firstName;

  /// Today's workday and the attendance of the current month.
  final HomeAttendance? attendance;

  /// Vacation balance of the employee.
  final VacationSummary? vacation;

  /// Requests of the employee that are still open and the most recent ones.
  final MyRequestsSummary? requests;

  /// Latest payslip published to the employee.
  final PayslipSummary? payslips;

  /// Current and delivered benefits; null when they could not be read.
  final BenefitsSummary? benefits;

  /// Moment the home was assembled.
  final DateTime loadedAt;

  /// True when every section failed to load, so there is nothing to show.
  bool get hasNoData =>
      firstName == null &&
      attendance == null &&
      vacation == null &&
      requests == null &&
      payslips == null &&
      benefits == null;

  /// Things that need the employee, most urgent first, up to [maxAlerts].
  ///
  /// [now] decides whether the latest payslip is still new.
  List<HomeAlert> alerts(DateTime now) {
    final List<HomeAlert> result = <HomeAlert>[];

    final List<HomeRequest> needingInformation = requests?.needingInformation ?? const <HomeRequest>[];
    if (needingInformation.length == 1) {
      result.add(HomeAlert(
        kind: HomeAlertKind.requestNeedsInformation,
        count: 1,
        requestId: needingInformation.first.id,
        title: needingInformation.first.typeName,
      ));
    } else if (needingInformation.length > 1) {
      result.add(HomeAlert(kind: HomeAlertKind.requestNeedsInformation, count: needingInformation.length));
    }

    final int toJustify = attendance?.month.toJustify ?? 0;
    if (toJustify > 0) result.add(HomeAlert(kind: HomeAlertKind.attendanceToJustify, count: toJustify));

    final LatestPayslip? payslip = payslips?.latest;
    final DateTime? publishedAt = payslip?.publishedAt;
    if (payslip != null && publishedAt != null && now.difference(publishedAt).inDays < newPayslipDays) {
      result.add(HomeAlert(kind: HomeAlertKind.newPayslip, payslip: payslip));
    }

    final double available = vacation?.availableDays ?? 0;
    if (available >= vacationToTakeDays) {
      result.add(HomeAlert(kind: HomeAlertKind.vacationToTake, days: available));
    }

    return result.take(maxAlerts).toList();
  }
}

/// Kind of thing that needs the attention of the employee.
enum HomeAlertKind {
  /// A request was sent back asking for more information.
  requestNeedsInformation,

  /// Days of the month with a lateness, an absence or a missing check-out to justify.
  attendanceToJustify,

  /// A payslip was published a few days ago.
  newPayslip,

  /// The vacation balance reached the reminder threshold.
  vacationToTake,
}

/// Something the employee should act on, shown at the top of the home.
class HomeAlert {
  /// Creates the alert.
  const HomeAlert({required this.kind, this.count = 0, this.requestId, this.title, this.payslip, this.days});

  final HomeAlertKind kind;

  /// Number of items behind the alert, for example days to justify.
  final int count;

  /// Request to open when the alert is about a single request.
  final int? requestId;

  /// Name of the request type when the alert is about a single request.
  final String? title;

  /// Payslip announced by a [HomeAlertKind.newPayslip] alert.
  final LatestPayslip? payslip;

  /// Vacation days announced by a [HomeAlertKind.vacationToTake] alert.
  final double? days;
}

/// Today's workday and the totals of the current month.
class HomeAttendance {
  /// Creates the value.
  const HomeAttendance({required this.today, required this.month});

  final Workday today;
  final MonthAttendance month;
}

/// Punch the employee can register next.
enum WorkdayPunch { checkIn, checkOut }

/// Check-in and check-out of today.
class Workday {
  /// Creates the workday.
  const Workday({required this.date, required this.checkIn, required this.checkOut, required this.workedHours});

  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;

  /// Hours computed by the backend once the workday is closed.
  final double workedHours;

  /// True after the check-in and before the check-out.
  bool get isOpen => checkIn != null && checkOut == null;

  /// True when both punches were registered.
  bool get isClosed => checkIn != null && checkOut != null;

  /// Punch that comes next, or null when the workday is closed.
  WorkdayPunch? get nextPunch {
    if (checkIn == null) return WorkdayPunch.checkIn;
    if (checkOut == null) return WorkdayPunch.checkOut;
    return null;
  }

  /// Time worked since the check-in until the check-out, or until [now] while it is open.
  Duration elapsed(DateTime now) {
    final DateTime? start = checkIn;
    if (start == null) return Duration.zero;
    final Duration value = (checkOut ?? now).difference(start);
    return value.isNegative ? Duration.zero : value;
  }
}

/// Attendance totals of the current month.
class MonthAttendance {
  /// Creates the totals.
  const MonthAttendance({
    required this.punctualityPercentage,
    this.onTimeCount = 0,
    required this.lateCount,
    required this.absentCount,
    this.justifiedCount = 0,
    required this.workedHours,
    required this.overtimeHours,
    required this.toJustify,
  });

  /// On-time records over all records, from 0 to 100.
  final int punctualityPercentage;
  final int onTimeCount;
  final int lateCount;
  final int absentCount;
  final int justifiedCount;
  final double workedHours;
  final double overtimeHours;

  /// Past days that can still be justified.
  final int toJustify;
}

/// Vacation balance of the employee.
class VacationSummary {
  /// Creates the summary.
  const VacationSummary({required this.availableDays, required this.usedDays, required this.accruedDays});

  final double availableDays;
  final double usedDays;
  final double accruedDays;

  /// Used days over accrued days, from 0 to 1.
  double get usedRatio => accruedDays <= 0 ? 0 : (usedDays / accruedDays).clamp(0, 1).toDouble();
}

/// Requests of the employee: how many are open and the most recent ones.
class MyRequestsSummary {
  /// Creates the summary.
  const MyRequestsSummary({
    required this.pendingCount,
    required this.underReviewCount,
    required this.recent,
    required this.needingInformation,
  });

  /// Requests waiting for the approver.
  final int pendingCount;

  /// Requests sent back to the employee asking for more information.
  final int underReviewCount;

  /// Most recent requests, newest first.
  final List<HomeRequest> recent;

  /// Requests under review, newest first.
  final List<HomeRequest> needingInformation;

  /// Requests that are not resolved yet.
  int get openCount => pendingCount + underReviewCount;
}

/// Status of a request as the home shows it.
enum HomeRequestStatus { pending, underReview, approved, rejected, cancelled }

/// Request of the employee shown in the home.
class HomeRequest {
  /// Creates the request.
  const HomeRequest({
    required this.id,
    required this.typeName,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.hours,
    required this.days,
    required this.submittedAt,
  });

  final int id;

  /// Name of the request type, for example "Vacaciones".
  final String typeName;
  final HomeRequestStatus status;

  /// First day covered by the request, if it has a period.
  final DateTime? startDate;

  /// Last day covered by the request, if it has a period.
  final DateTime? endDate;

  /// Duration in hours for hourly permissions, null otherwise.
  final double? hours;

  /// Days covered by the request, 0 for hourly permissions.
  final int days;
  final DateTime submittedAt;
}

/// Latest payslip of the employee, or none when nothing was published yet.
class PayslipSummary {
  /// Creates the summary.
  const PayslipSummary({required this.latest});

  final LatestPayslip? latest;
}

/// Payment status of a payslip as the home shows it.
enum HomePaymentStatus { pending, paid, observed }

/// Payslip shown in the home. The amount is left out on purpose: it is only shown after the
/// identity check of the payslips tab.
class LatestPayslip {
  /// Creates the payslip.
  const LatestPayslip({
    required this.id,
    required this.year,
    required this.month,
    required this.publishedAt,
    required this.paymentStatus,
  });

  final int id;
  final int year;

  /// Month of the pay period, from 1 to 12.
  final int month;
  final DateTime? publishedAt;
  final HomePaymentStatus paymentStatus;
}

/// Benefits of the employee for the home card: how many are current, how many were delivered and
/// the one that expires first.
class BenefitsSummary {
  /// Creates the summary.
  const BenefitsSummary({
    required this.currentCount,
    required this.deliveredCount,
    this.nextExpiringName,
    this.nextExpiringOn,
  });

  final int currentCount;
  final int deliveredCount;

  /// Name of the current benefit that ends first; null when there is none.
  final String? nextExpiringName;
  final DateTime? nextExpiringOn;
}
