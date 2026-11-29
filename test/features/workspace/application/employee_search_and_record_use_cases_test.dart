import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/features/workspace/application/usecase/attach_employee_document_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_employees_use_case.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/domain/entity/employee_document.dart';
import 'package:flowboard/features/workspace/domain/valueobject/document_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/document_upload.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/workspace_builders.dart';
import '../../../support/workspace_fakes.dart';

/// Tests of the search of employees and of the employee record (US17 and US20).
void main() {
  group('GetEmployeesUseCase', () {
    late FakeEmployeeRepository repository;

    setUp(() {
      repository = FakeEmployeeRepository(<Employee>[
        buildEmployee(id: 11, firstName: 'Luis', lastName: 'Rojas'),
        buildEmployee(id: 12, firstName: 'ana', lastName: 'torres'),
        buildEmployee(id: 13, firstName: 'Beatriz', lastName: 'Castro'),
      ]);
    });

    test('sorts the employees by last name without caring about uppercase', () async {
      final List<Employee> employees = await GetEmployeesUseCase(repository: repository).execute();

      expect(employees.map((Employee employee) => employee.id.value), <int>[13, 11, 12]);
    });

    test('sends the search without extra spaces and the filters', () async {
      await GetEmployeesUseCase(repository: repository).execute(
        search: '  Rojas ',
        areaId: 1,
        status: EmploymentStatus.active,
        positionId: 4,
      );

      expect(repository.lastSearch, 'Rojas');
      expect(repository.lastAreaId, 1);
      expect(repository.lastStatus, EmploymentStatus.active);
      expect(repository.lastPositionId, 4);
    });

    test('sends no search when it only has spaces', () async {
      await GetEmployeesUseCase(repository: repository).execute(search: '   ');

      expect(repository.lastSearch, isNull);
    });

    test('returns an empty list when nobody matches', () async {
      final List<Employee> employees =
          await GetEmployeesUseCase(repository: FakeEmployeeRepository()).execute(search: 'Zúñiga');

      expect(employees, isEmpty);
    });
  });

  group('AttachEmployeeDocumentUseCase', () {
    final DocumentUpload upload = DocumentUpload(
      sourceUri: '/storage/emulated/0/Download/contrato.pdf',
      fileName: 'contrato.pdf',
      contentType: 'application/pdf',
      sizeInBytes: 4096,
    );

    test('stores the file first and then registers it in the record', () async {
      final FakeDocumentFileStorage storage = FakeDocumentFileStorage();
      final FakeEmployeeRepository repository = FakeEmployeeRepository();

      final EmployeeDocument document = await AttachEmployeeDocumentUseCase(storage: storage, repository: repository)
          .execute(EmployeeId(10), DocumentType.employmentContract, upload);

      expect(storage.lastUpload, same(upload));
      expect(repository.calls, <String>['attachDocument']);
      expect(repository.lastEmployeeId, EmployeeId(10));
      expect(repository.lastDocumentType, DocumentType.employmentContract);
      expect(repository.lastFile?.storageUrl, 'file:///data/user/0/flowboard/documents/contrato.pdf');
      expect(document.file.sizeInBytes, 4096);
    });

    test('does not register the document when the file could not be stored', () async {
      final FakeEmployeeRepository repository = FakeEmployeeRepository();
      final AttachEmployeeDocumentUseCase useCase =
          AttachEmployeeDocumentUseCase(storage: FakeDocumentFileStorage(fails: true), repository: repository);

      await expectLater(useCase.execute(EmployeeId(10), DocumentType.employmentContract, upload), throwsException);
      expect(repository.calls, isEmpty);
    });
  });
}
