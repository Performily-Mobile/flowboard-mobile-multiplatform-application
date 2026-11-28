import 'package:flowboard/features/attendance/domain/entity/attendance_record.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_totals.dart';
import 'package:flowboard/features/attendance/domain/entity/my_attendance.dart';
import 'package:flowboard/features/attendance/domain/valueobject/punch_type.dart';
import 'package:flowboard/features/benefits/domain/entity/benefit_assignment.dart';
import 'package:flowboard/features/benefits/domain/entity/employee_benefits.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip.dart';
import 'package:flowboard/features/payroll/domain/valueobject/payment_status.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/valueobject/request_period.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';

/// Translates the entities of Attendance, Benefits, Request and Payroll into the values of the
/// employee home.
class EmployeeHomeMapper {
  const EmployeeHomeMapper._();

  /// Workday of [today] taken from [attendance]; empty when there is no record yet.
  static Workday toWorkday(MyAttendance attendance, DateTime today) {
    final AttendanceRecord? record = attendance.today;
    return Workday(
      date: DateTime(today.year, today.month, today.day),
      checkIn: record?.checkIn,
      checkOut: record?.checkOut,
      workedHours: record?.workedHours ?? 0,
    );
  }

  /// Totals of the month; today's record is not counted as pending to justify while it is open.
  static MonthAttendance toMonth(MyAttendance attendance, DateTime today) {
    final AttendanceTotals totals = attendance.totals;
    final int toJustify = attendance.records
        .where((AttendanceRecord record) => record.canBeJustified && !record.isOn(today))
        .length;
    return MonthAttendance(
      punctualityPercentage: totals.punctualityPercentage,
      onTimeCount: totals.onTime,
      lateCount: totals.late,
      absentCount: totals.absent,
      justifiedCount: totals.justified,
      workedHours: totals.workedHours,
      overtimeHours: totals.overtimeHours,
      toJustify: toJustify,
    );
  }

  /// Benefits card of the home: current benefits still in force on [today], delivered ones and the
  /// current one that ends first.
  static BenefitsSummary toBenefits(EmployeeBenefits benefits, DateTime today) {
    final DateTime day = DateTime(today.year, today.month, today.day);
    final List<BenefitAssignment> current = benefits.current
        .where((BenefitAssignment a) => !DateTime(a.endDate.year, a.endDate.month, a.endDate.day).isBefore(day))
        .toList()
      ..sort((BenefitAssignment a, BenefitAssignment b) => a.endDate.compareTo(b.endDate));
    final BenefitAssignment? next = current.isEmpty ? null : current.first;
    return BenefitsSummary(
      currentCount: current.length,
      deliveredCount: benefits.delivered.length,
      nextExpiringName: next?.benefitTypeName,
      nextExpiringOn: next?.endDate,
    );
  }

  /// Vacation summary of [synced].
  static VacationSummary toVacation(SyncedVacationBalance synced) {
    final VacationBalance balance = synced.balance;
    return VacationSummary(
      availableDays: balance.availableDays,
      usedDays: balance.usedDays,
      accruedDays: balance.accruedDays,
    );
  }

  /// Request of the home taken from [request].
  static HomeRequest toRequest(Request request) {
    final RequestPeriod? period = request.period;
    return HomeRequest(
      id: request.id,
      typeName: request.requestTypeName,
      status: toRequestStatus(request.status),
      startDate: period?.startDate,
      endDate: period?.endDate,
      hours: period != null && period.hasHours ? period.hours : null,
      days: period?.days ?? 0,
      submittedAt: request.submittedAt,
    );
  }

  /// Status of the home for a request [status].
  static HomeRequestStatus toRequestStatus(RequestStatus status) => switch (status) {
        RequestStatus.inProgress => HomeRequestStatus.pending,
        RequestStatus.underReview => HomeRequestStatus.underReview,
        RequestStatus.approved => HomeRequestStatus.approved,
        RequestStatus.rejected => HomeRequestStatus.rejected,
        RequestStatus.cancelled => HomeRequestStatus.cancelled,
      };

  /// Payslip of the home taken from [payslip], without its amount.
  static LatestPayslip toPayslip(Payslip payslip) {
    return LatestPayslip(
      id: payslip.id,
      year: payslip.period.year,
      month: payslip.period.month,
      publishedAt: payslip.publishedAt,
      paymentStatus: switch (payslip.payment.status) {
        PaymentStatus.pending => HomePaymentStatus.pending,
        PaymentStatus.paid => HomePaymentStatus.paid,
        PaymentStatus.observed => HomePaymentStatus.observed,
      },
    );
  }

  /// Punch type of Attendance for [punch].
  static PunchType toPunchType(WorkdayPunch punch) => switch (punch) {
        WorkdayPunch.checkIn => PunchType.checkIn,
        WorkdayPunch.checkOut => PunchType.checkOut,
      };
}
