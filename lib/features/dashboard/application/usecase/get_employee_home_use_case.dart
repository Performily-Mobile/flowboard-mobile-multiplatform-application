import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/domain/repository/employee_home_repository.dart';
import 'package:flowboard/core/time/business_clock.dart';

/// Assembles the employee home by querying every source in parallel.
///
/// If one source fails, only its section is left empty and the rest is still shown.
class GetEmployeeHomeUseCase {
  /// Creates the use case.
  const GetEmployeeHomeUseCase({required this.repository});

  final EmployeeHomeRepository repository;

  /// Builds the home; [today] is the reference date of the workday and the month. Sections that
  /// failed are null.
  Future<EmployeeHome> execute({DateTime? today}) async {
    final DateTime day = today ?? BusinessClock.now();

    final Future<String?> firstName = _attempt(repository.getFirstName);
    final Future<HomeAttendance?> attendance = _attempt(() => repository.getAttendance(day));
    final Future<VacationSummary?> vacation = _attempt(repository.getVacation);
    final Future<MyRequestsSummary?> requests = _attempt(repository.getRequests);
    final Future<PayslipSummary?> payslips = _attempt(() => _latestPayslip(day.year));
    final Future<BenefitsSummary?> benefits = _attempt(() => repository.getBenefits(day));

    return EmployeeHome(
      firstName: await firstName,
      attendance: await attendance,
      vacation: await vacation,
      requests: await requests,
      payslips: await payslips,
      benefits: await benefits,
      loadedAt: BusinessClock.now(),
    );
  }

  /// Newest payslip of [year]; at the start of the year it falls back to the previous one.
  Future<PayslipSummary> _latestPayslip(int year) async {
    final LatestPayslip? latest = await repository.getLatestPayslip(year) ?? await repository.getLatestPayslip(year - 1);
    return PayslipSummary(latest: latest);
  }

  static Future<T?> _attempt<T>(Future<T> Function() block) async {
    try {
      return await block();
    } catch (_) {
      return null;
    }
  }
}
