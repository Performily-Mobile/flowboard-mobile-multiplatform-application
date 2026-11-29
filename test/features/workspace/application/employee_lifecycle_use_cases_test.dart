import 'package:flowboard/core/domain/email_address.dart';
import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/features/workspace/application/usecase/assign_direct_manager_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_current_employee_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_subordinates_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/register_employee_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/reinstate_employee_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/remove_direct_manager_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/terminate_employee_use_case.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/domain/valueobject/address.dart';
import 'package:flowboard/features/workspace/domain/valueobject/birth_date.dart';
import 'package:flowboard/features/workspace/domain/valueobject/contract_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_period.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_status.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/person_name.dart';
import 'package:flowboard/features/workspace/domain/valueobject/phone_number.dart';
import 'package:flowboard/features/workspace/domain/valueobject/termination_details.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_session.dart';
import '../../../support/workspace_builders.dart';
import '../../../support/workspace_fakes.dart';

/// Tests of the flows of the life cycle and hierarchy of an employee (US08, US11, US15, US16 and US19).
void main() {
  late FakeEmployeeRepository repository;

  setUp(() {
    repository = FakeEmployeeRepository();
  });

  group('RegisterEmployeeUseCase', () {
    test('registers the employee with its assignment and direct manager', () async {
      final Employee registered = await RegisterEmployeeUseCase(repository: repository).execute(
        name: PersonName('Carla', 'Mendoza'),
        identityDocument: IdentityDocument(IdentityDocumentType.dni, '87654321'),
        birthDate: BirthDate(DateTime(1998, 8, 15)),
        email: EmailAddress('carla.mendoza@flowboard.pe'),
        phoneNumber: PhoneNumber.of('912 345 678'),
        address: const Address(district: 'Surco', department: 'Lima'),
        contractType: ContractType.fixedTerm,
        employmentPeriod: EmploymentPeriod.of(ContractType.fixedTerm, DateTime(2026, 12, 1), DateTime(2027, 5, 31)),
        areaId: 1,
        positionId: 4,
        directManagerId: EmployeeId(20),
      );

      expect(repository.calls, <String>['registerEmployee']);
      expect(repository.lastAreaId, 1);
      expect(repository.lastPositionId, 4);
      expect(repository.lastManagerId, EmployeeId(20));
      expect(registered.name.fullName, 'Carla Mendoza');
    });
  });

  group('AssignDirectManagerUseCase', () {
    test('assigns the direct manager to the employee', () async {
      final Employee employee =
          await AssignDirectManagerUseCase(repository: repository).execute(EmployeeId(10), EmployeeId(20));

      expect(repository.calls, <String>['assignDirectManager']);
      expect(repository.lastEmployeeId, EmployeeId(10));
      expect(repository.lastManagerId, EmployeeId(20));
      expect(employee.isManagedBy(EmployeeId(20)), isTrue);
    });

    test('blocks an employee as its own direct manager', () {
      expect(
        () => AssignDirectManagerUseCase(repository: repository).execute(EmployeeId(10), EmployeeId(10)),
        throwsA(isA<ArgumentError>().having(
          (ArgumentError e) => e.message,
          'message',
          'Un colaborador no puede ser su propio jefe directo.',
        )),
      );
      expect(repository.calls, isEmpty);
    });
  });

  group('RemoveDirectManagerUseCase', () {
    test('leaves the employee without direct manager', () async {
      final Employee employee = await RemoveDirectManagerUseCase(repository: repository).execute(EmployeeId(10));

      expect(repository.calls, <String>['removeDirectManager']);
      expect(employee.hasDirectManager, isFalse);
    });
  });

  group('GetSubordinatesUseCase', () {
    final FakeEmployeeRepository withTeam = FakeEmployeeRepository(<Employee>[
      buildEmployee(id: 11, firstName: 'Luis', lastName: 'Rojas'),
      buildEmployee(id: 12, firstName: 'Beatriz', lastName: 'Castro'),
      buildEmployee(id: 13, firstName: 'Mario', lastName: 'Alva', status: EmploymentStatus.terminated),
      buildEmployee(id: 14, firstName: 'Sofía', lastName: 'Paredes', status: EmploymentStatus.suspended),
    ]);

    test('lists only the active direct reports sorted by last name', () async {
      final List<Employee> team = await GetSubordinatesUseCase(repository: withTeam).execute(EmployeeId(20));

      expect(withTeam.lastEmployeeId, EmployeeId(20));
      expect(team.map((Employee employee) => employee.name.lastName), <String>['Castro', 'Rojas']);
    });

    test('lists every direct report when asked', () async {
      final List<Employee> team =
          await GetSubordinatesUseCase(repository: withTeam).execute(EmployeeId(20), onlyActive: false);

      expect(team.map((Employee employee) => employee.name.lastName), <String>['Alva', 'Castro', 'Paredes', 'Rojas']);
    });
  });

  group('TerminateEmployeeUseCase and ReinstateEmployeeUseCase', () {
    test('terminates the employee with the reason and the date', () async {
      final TerminationDetails details =
          TerminationDetails(reason: 'Término de contrato', terminationDate: DateTime(2026, 11, 30));

      final Employee employee = await TerminateEmployeeUseCase(repository: repository).execute(EmployeeId(10), details);

      expect(repository.calls, <String>['terminate']);
      expect(repository.lastTermination?.reason, 'Término de contrato');
      expect(employee.isTerminated, isTrue);
    });

    test('reinstates the employee in the chosen area and position', () async {
      final Employee employee = await ReinstateEmployeeUseCase(repository: repository)
          .execute(EmployeeId(10), 2, 7, DateTime(2027, 1, 4));

      expect(repository.calls, <String>['reinstate']);
      expect(repository.lastAreaId, 2);
      expect(repository.lastPositionId, 7);
      expect(employee.isActive, isTrue);
    });
  });

  group('GetCurrentEmployeeUseCase', () {
    test('reads the employee of the current session', () async {
      final GetCurrentEmployeeUseCase useCase = GetCurrentEmployeeUseCase(
        currentEmployeeProvider: await signedInAs(10),
        repository: repository,
      );

      final Employee employee = await useCase.execute();

      expect(repository.lastEmployeeId, EmployeeId(10));
      expect(employee.id, EmployeeId(10));
    });

    test('fails when nobody signed in', () {
      final GetCurrentEmployeeUseCase useCase =
          GetCurrentEmployeeUseCase(currentEmployeeProvider: signedOut(), repository: repository);

      expect(() => useCase.execute(), throwsStateError);
      expect(repository.calls, isEmpty);
    });
  });
}
