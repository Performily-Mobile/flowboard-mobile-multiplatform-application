import 'package:flowboard/features/benefits/application/usecase/get_my_benefits_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/get_my_vacation_balance_use_case.dart';
import 'package:flowboard/features/benefits/domain/entity/employee_benefits.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/benefits_fakes.dart';
import '../../../support/fake_session.dart';

/// Tests of the own queries of the employee: benefits (US40) and vacation balance (US41).
void main() {
  group('GetMyBenefitsUseCase', () {
    late FakeBenefitAssignmentRepository repository;

    setUp(() {
      repository = FakeBenefitAssignmentRepository();
    });

    test('reads only the benefits of the employee of the session', () async {
      final GetMyBenefitsUseCase useCase =
          GetMyBenefitsUseCase(repository: repository, currentEmployeeProvider: await signedInAs(10));

      final EmployeeBenefits benefits = await useCase.execute();

      expect(repository.calls, <String>['getEmployeeBenefits']);
      expect(repository.lastEmployeeId, 10);
      expect(benefits.employeeId, 10);
    });

    test('fails when nobody signed in and does not read any benefit', () {
      final GetMyBenefitsUseCase useCase =
          GetMyBenefitsUseCase(repository: repository, currentEmployeeProvider: signedOut());

      expect(useCase.execute, throwsStateError);
      expect(repository.calls, isEmpty);
    });
  });

  group('GetMyVacationBalanceUseCase', () {
    late FakeVacationBalanceRepository repository;

    setUp(() {
      repository = FakeVacationBalanceRepository();
    });

    test('reads only the balance of the employee of the session', () async {
      final GetMyVacationBalanceUseCase useCase =
          GetMyVacationBalanceUseCase(repository: repository, currentEmployeeProvider: await signedInAs(10));

      final SyncedVacationBalance synced = await useCase.execute();

      expect(repository.calls, <String>['getMyBalance']);
      expect(repository.lastEmployeeId, 10);
      expect(synced.balance.availableDays, 10);
    });

    test('fails when nobody signed in and does not read any balance', () {
      final GetMyVacationBalanceUseCase useCase =
          GetMyVacationBalanceUseCase(repository: repository, currentEmployeeProvider: signedOut());

      expect(useCase.execute, throwsStateError);
      expect(repository.calls, isEmpty);
    });
  });
}
