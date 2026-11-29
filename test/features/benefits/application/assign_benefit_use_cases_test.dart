import 'package:flowboard/features/benefits/application/usecase/assign_benefit_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/preview_area_assignment_use_case.dart';
import 'package:flowboard/features/benefits/domain/entity/area_assignment_preview.dart';
import 'package:flowboard/features/benefits/domain/entity/assignment_batch.dart';
import 'package:flowboard/features/benefits/domain/valueobject/assignment_target.dart';
import 'package:flowboard/features/benefits/domain/valueobject/benefit_unit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/benefits_fakes.dart';

/// Tests of the assignment of a benefit to one employee or to a whole area (US38).
void main() {
  final DateTime start = DateTime(2026, 12, 1);
  final DateTime end = DateTime(2026, 12, 31);

  late FakeBenefitAssignmentRepository repository;

  setUp(() {
    repository = FakeBenefitAssignmentRepository();
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('AssignBenefitUseCase', () {
    late AssignBenefitUseCase useCase;

    setUp(() {
      useCase = AssignBenefitUseCase(repository: repository);
    });

    test('assigns the benefit to one employee', () async {
      final AssignmentBatch batch = await useCase.execute(buildBenefitType(id: 3), const EmployeeTarget(10), 300, start, end);

      expect(repository.calls, <String>['assign']);
      expect(repository.lastBenefitTypeId, 3);
      expect((repository.lastTarget as EmployeeTarget).employeeId, 10);
      expect(repository.lastQuantity, 300);
      expect(batch.assignedCount, 1);
    });

    test('assigns the benefit to every employee of an area and reports the skipped ones', () async {
      final AssignmentBatch batch = await useCase.execute(buildBenefitType(), const AreaTarget(5), 150.5, start, end);

      expect((repository.lastTarget as AreaTarget).areaId, 5);
      expect(batch.areaId, 5);
      expect(batch.assignedCount, 6);
      expect(batch.skippedCount, 2);
    });

    test('accepts a period of a single day', () async {
      await useCase.execute(buildBenefitType(), const EmployeeTarget(10), 1, start, start);

      expect(repository.calls, <String>['assign']);
    });

    test('blocks an inactive benefit type', () {
      expect(
        () => useCase.execute(buildBenefitType(active: false), const EmployeeTarget(10), 300, start, end),
        throwsMessage('Este beneficio está inactivo y no se puede asignar.'),
      );
      expect(repository.calls, isEmpty);
    });

    test('blocks a quantity that is zero or negative', () {
      expect(
        () => useCase.execute(buildBenefitType(), const EmployeeTarget(10), 0, start, end),
        throwsMessage('La cantidad debe ser mayor que cero.'),
      );
      expect(
        () => useCase.execute(buildBenefitType(), const EmployeeTarget(10), -5, start, end),
        throwsMessage('La cantidad debe ser mayor que cero.'),
      );
      expect(repository.calls, isEmpty);
    });

    test('blocks a quantity with more than 2 decimals', () {
      expect(
        () => useCase.execute(buildBenefitType(), const EmployeeTarget(10), 10.555, start, end),
        throwsMessage('Usa como máximo 2 decimales.'),
      );
    });

    test('blocks a quantity with more than 10 integer digits', () {
      expect(
        () => useCase.execute(buildBenefitType(), const EmployeeTarget(10), 12345678901, start, end),
        throwsMessage('La cantidad admite hasta 10 dígitos enteros.'),
      );
    });

    test('blocks decimals in a benefit measured in units', () {
      expect(
        () => useCase.execute(buildBenefitType(unit: BenefitUnit.units), const EmployeeTarget(10), 1.5, start, end),
        throwsMessage('Las unidades deben ser un número entero.'),
      );
      expect(repository.calls, isEmpty);
    });

    test('blocks an end date before the start date', () {
      expect(
        () => useCase.execute(buildBenefitType(), const EmployeeTarget(10), 300, end, start),
        throwsMessage('La fecha final no puede ser anterior a la inicial.'),
      );
      expect(repository.calls, isEmpty);
    });

    test('tells the field of the first problem so the form can flag it', () {
      expect(AssignBenefitUseCase.validate(buildBenefitType(active: false), 300, start, end)?.field, AssignmentField.type);
      expect(AssignBenefitUseCase.validate(buildBenefitType(), 0, start, end)?.field, AssignmentField.quantity);
      expect(AssignBenefitUseCase.validate(buildBenefitType(), 300, end, start)?.field, AssignmentField.dates);
      expect(AssignBenefitUseCase.validate(buildBenefitType(), 300, start, end), isNull);
    });
  });

  group('PreviewAreaAssignmentUseCase', () {
    late PreviewAreaAssignmentUseCase useCase;

    setUp(() {
      useCase = PreviewAreaAssignmentUseCase(repository: repository);
    });

    test('tells how many employees of the area will receive the benefit', () async {
      final AreaAssignmentPreview preview = await useCase.execute(3, 5, start, end);

      expect(repository.calls, <String>['previewAreaAssignment']);
      expect(repository.lastAreaId, 5);
      expect(preview.toAssign, 6);
      expect(preview.alreadyAssigned, 2);
    });

    test('blocks a preview with an end date before the start date', () {
      expect(() => useCase.execute(3, 5, end, start), throwsMessage('La fecha final no puede ser anterior a la inicial.'));
      expect(repository.calls, isEmpty);
    });
  });
}
