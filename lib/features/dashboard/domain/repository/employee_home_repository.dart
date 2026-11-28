import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';

/// Data the employee home takes from other bounded contexts.
///
/// The home owns no data of its own: it only reads and summarizes. Every method throws when its
/// source fails, and the use case decides what to do with each failure.
abstract class EmployeeHomeRepository {
  /// First name of the signed-in employee.
  Future<String> getFirstName();

  /// Today's workday and the attendance of the month that contains [today].
  Future<HomeAttendance> getAttendance(DateTime today);

  /// Vacation balance of the signed-in employee.
  Future<VacationSummary> getVacation();

  /// Open requests of the signed-in employee and the most recent ones.
  Future<MyRequestsSummary> getRequests();

  /// Newest payslip of [year], or null when the year has none.
  Future<LatestPayslip?> getLatestPayslip(int year);

  /// Current and delivered benefits of the employee.
  Future<BenefitsSummary> getBenefits(DateTime today);

  /// Registers the check-in or the check-out of today.
  Future<void> registerPunch(WorkdayPunch punch);
}
