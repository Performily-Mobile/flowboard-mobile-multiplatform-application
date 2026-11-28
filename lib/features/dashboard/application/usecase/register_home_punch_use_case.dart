import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/domain/repository/employee_home_repository.dart';

/// Registers the check-in or the check-out from the workday card of the employee home.
class RegisterHomePunchUseCase {
  /// Creates the use case.
  const RegisterHomePunchUseCase({required this.repository});

  final EmployeeHomeRepository repository;

  /// Registers [punch] for the signed-in employee.
  Future<void> execute(WorkdayPunch punch) => repository.registerPunch(punch);
}
