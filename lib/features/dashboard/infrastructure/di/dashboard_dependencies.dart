import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/feature_route_registry.dart';
import 'package:flowboard/core/network/api_client.dart';
import 'package:flowboard/features/attendance/application/usecase/get_my_attendance_use_case.dart';
import 'package:flowboard/features/attendance/application/usecase/register_punch_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_benefits_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_vacation_balance_use_case.dart';
import 'package:flowboard/features/dashboard/application/usecase/get_employee_home_use_case.dart';
import 'package:flowboard/features/dashboard/application/usecase/get_hr_dashboard_use_case.dart';
import 'package:flowboard/features/dashboard/application/usecase/register_home_punch_use_case.dart';
import 'package:flowboard/features/dashboard/domain/repository/employee_home_repository.dart';
import 'package:flowboard/features/dashboard/domain/repository/hr_dashboard_repository.dart';
import 'package:flowboard/features/dashboard/infrastructure/remote/dashboard_attendance_service.dart';
import 'package:flowboard/features/dashboard/infrastructure/remote/dashboard_vacation_service.dart';
import 'package:flowboard/features/dashboard/infrastructure/repository/employee_home_repository_impl.dart';
import 'package:flowboard/features/dashboard/infrastructure/repository/hr_dashboard_repository_impl.dart';
import 'package:flowboard/features/dashboard/presentation/ui/navigation/dashboard_navigation.dart';
import 'package:flowboard/features/dashboard/presentation/viewmodel/employee_home_view_model.dart';
import 'package:flowboard/features/dashboard/presentation/viewmodel/hr_dashboard_view_model.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslips_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_my_requests_use_case.dart';
import 'package:flowboard/features/request/application/usecase/get_pending_approvals_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_areas_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_current_employee_use_case.dart';

/// Registers the dependencies of the Dashboard bounded context.
///
/// It must run after the Workspace, Attendance, Request, Benefits and Payroll setups, because the
/// HR dashboard and the employee home read their use cases.
void setupDashboardDependencies() {
  getIt
    ..registerLazySingleton<DashboardAttendanceService>(() => DashboardAttendanceService(client: getIt<ApiClient>()))
    ..registerLazySingleton<DashboardVacationService>(() => DashboardVacationService(client: getIt<ApiClient>()))
    ..registerLazySingleton<HrDashboardRepository>(() => HrDashboardRepositoryImpl(
          getCurrentEmployee: getIt<GetCurrentEmployeeUseCase>(),
          getAreas: getIt<GetAreasUseCase>(),
          getPendingApprovals: getIt<GetPendingApprovalsUseCase>(),
          attendanceService: getIt<DashboardAttendanceService>(),
          vacationService: getIt<DashboardVacationService>(),
        ))
    ..registerLazySingleton<GetHrDashboardUseCase>(
        () => GetHrDashboardUseCase(repository: getIt<HrDashboardRepository>()))
    ..registerFactory<HrDashboardViewModel>(() => HrDashboardViewModel(getHrDashboard: getIt<GetHrDashboardUseCase>()))
    ..registerLazySingleton<EmployeeHomeRepository>(() => EmployeeHomeRepositoryImpl(
          getCurrentEmployee: getIt<GetCurrentEmployeeUseCase>(),
          getMyAttendance: getIt<GetMyAttendanceUseCase>(),
          registerPunchUseCase: getIt<RegisterPunchUseCase>(),
          getMyVacationBalance: getIt<GetMyVacationBalanceUseCase>(),
          getMyRequests: getIt<GetMyRequestsUseCase>(),
          getMyPayslips: getIt<GetMyPayslipsUseCase>(),
          getMyBenefits: getIt<GetMyBenefitsUseCase>(),
        ))
    ..registerLazySingleton<GetEmployeeHomeUseCase>(
        () => GetEmployeeHomeUseCase(repository: getIt<EmployeeHomeRepository>()))
    ..registerLazySingleton<RegisterHomePunchUseCase>(
        () => RegisterHomePunchUseCase(repository: getIt<EmployeeHomeRepository>()))
    ..registerFactory<EmployeeHomeViewModel>(() => EmployeeHomeViewModel(
          getEmployeeHome: getIt<GetEmployeeHomeUseCase>(),
          registerPunch: getIt<RegisterHomePunchUseCase>(),
        ));

  getIt<FeatureRouteRegistry>().register(DashboardNavigation.pageFor);
}
