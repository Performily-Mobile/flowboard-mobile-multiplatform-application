import 'package:flowboard/features/attendance/application/usecase/get_my_attendance_use_case.dart';
import 'package:flowboard/features/attendance/application/usecase/register_punch_use_case.dart';
import 'package:flowboard/features/attendance/domain/entity/my_attendance.dart';
import 'package:flowboard/features/attendance/domain/valueobject/attendance_period.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_benefits_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_vacation_balance_use_case.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/domain/repository/employee_home_repository.dart';
import 'package:flowboard/features/dashboard/infrastructure/mapper/employee_home_mapper.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslips_use_case.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip.dart';
import 'package:flowboard/features/request/application/usecase/get_my_requests_use_case.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_page.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flowboard/features/workspace/application/usecase/get_current_employee_use_case.dart';

/// Reads the home of the employee from the use cases of Workspace, Attendance, Benefits, Request
/// and Payroll, so every rule of those contexts still applies.
class EmployeeHomeRepositoryImpl implements EmployeeHomeRepository {
  /// Creates the repository.
  const EmployeeHomeRepositoryImpl({
    required this.getCurrentEmployee,
    required this.getMyAttendance,
    required this.registerPunchUseCase,
    required this.getMyVacationBalance,
    required this.getMyRequests,
    required this.getMyPayslips,
    required this.getMyBenefits,
  });

  static const int _recentRequests = 3;

  final GetCurrentEmployeeUseCase getCurrentEmployee;
  final GetMyAttendanceUseCase getMyAttendance;
  final RegisterPunchUseCase registerPunchUseCase;
  final GetMyVacationBalanceUseCase getMyVacationBalance;
  final GetMyRequestsUseCase getMyRequests;
  final GetMyPayslipsUseCase getMyPayslips;
  final GetMyBenefitsUseCase getMyBenefits;

  @override
  Future<BenefitsSummary> getBenefits(DateTime today) async =>
      EmployeeHomeMapper.toBenefits(await getMyBenefits.execute(), today);

  @override
  Future<String> getFirstName() async => (await getCurrentEmployee.execute()).name.firstName;

  @override
  Future<HomeAttendance> getAttendance(DateTime today) async {
    final MyAttendance attendance = await getMyAttendance.execute(AttendancePeriod.currentMonth(today));
    return HomeAttendance(
      today: EmployeeHomeMapper.toWorkday(attendance, today),
      month: EmployeeHomeMapper.toMonth(attendance, today),
    );
  }

  @override
  Future<VacationSummary> getVacation() async => EmployeeHomeMapper.toVacation(await getMyVacationBalance.execute());

  @override
  Future<MyRequestsSummary> getRequests() async {
    final List<RequestPage> pages = await Future.wait(<Future<RequestPage>>[
      getMyRequests.execute(status: RequestStatus.inProgress),
      getMyRequests.execute(status: RequestStatus.underReview),
      getMyRequests.execute(),
    ]);
    return MyRequestsSummary(
      pendingCount: pages[0].totalItems,
      underReviewCount: pages[1].totalItems,
      needingInformation: _newestFirst(pages[1].items).map(EmployeeHomeMapper.toRequest).toList(),
      recent: _newestFirst(pages[2].items).take(_recentRequests).map(EmployeeHomeMapper.toRequest).toList(),
    );
  }

  @override
  Future<LatestPayslip?> getLatestPayslip(int year) async {
    final List<Payslip> payslips = await getMyPayslips.execute(year);
    if (payslips.isEmpty) return null;
    final Payslip latest = payslips.firstWhere((Payslip payslip) => payslip.isPublished, orElse: () => payslips.first);
    return EmployeeHomeMapper.toPayslip(latest);
  }

  @override
  Future<void> registerPunch(WorkdayPunch punch) async {
    await registerPunchUseCase.execute(EmployeeHomeMapper.toPunchType(punch));
  }

  static List<Request> _newestFirst(List<Request> requests) {
    return <Request>[...requests]..sort((Request a, Request b) => b.submittedAt.compareTo(a.submittedAt));
  }
}
