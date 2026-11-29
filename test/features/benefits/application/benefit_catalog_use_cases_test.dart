import 'package:flowboard/features/benefits/application/usecase/change_benefit_type_status_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/create_benefit_type_use_case.dart';
import 'package:flowboard/features/benefits/application/usecase/get_benefit_types_use_case.dart';
import 'package:flowboard/features/benefits/domain/entity/benefit_type.dart';
import 'package:flowboard/features/benefits/domain/valueobject/benefit_unit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/benefits_fakes.dart';

/// Tests of the benefit catalog: create, activate or deactivate and list the types (US37).
void main() {
  late FakeBenefitTypeRepository repository;

  setUp(() {
    repository = FakeBenefitTypeRepository();
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('CreateBenefitTypeUseCase', () {
    late CreateBenefitTypeUseCase useCase;

    setUp(() {
      useCase = CreateBenefitTypeUseCase(repository: repository);
    });

    test('creates the type with its name and description without extra spaces', () async {
      final BenefitType created = await useCase.execute(
        '  Bono de alimentos  ',
        BenefitUnit.money,
        false,
        description: '  Entrega mensual  ',
      );

      expect(repository.calls, <String>['createBenefitType']);
      expect(repository.lastName, 'Bono de alimentos');
      expect(repository.lastDescription, 'Entrega mensual');
      expect(repository.lastUnit, BenefitUnit.money);
      expect(repository.lastHasBalance, isFalse);
      expect(created.active, isTrue);
    });

    test('does not send a description left blank', () async {
      await useCase.execute('Días libres', BenefitUnit.days, true, description: '   ');

      expect(repository.lastDescription, isNull);
      expect(repository.lastHasBalance, isTrue);
    });

    test('blocks a type without a name', () {
      expect(() => useCase.execute('   ', BenefitUnit.units, false), throwsMessage('Ingresa el nombre del beneficio.'));
      expect(repository.calls, isEmpty);
    });

    test('blocks a name longer than 80 characters', () {
      expect(() => useCase.execute('a' * 81, BenefitUnit.units, false), throwsMessage('El nombre admite hasta 80 caracteres.'));
      expect(repository.calls, isEmpty);
    });

    test('accepts a name of exactly 80 characters', () async {
      await useCase.execute('a' * 80, BenefitUnit.units, false);

      expect(repository.calls, <String>['createBenefitType']);
    });
  });

  group('ChangeBenefitTypeStatusUseCase', () {
    late ChangeBenefitTypeStatusUseCase useCase;

    setUp(() {
      useCase = ChangeBenefitTypeStatusUseCase(repository: repository);
    });

    test('deactivates an active type', () async {
      final BenefitType changed = await useCase.execute(buildBenefitType(id: 4, active: true));

      expect(repository.calls, <String>['deactivate']);
      expect(repository.lastBenefitTypeId, 4);
      expect(changed.active, isFalse);
    });

    test('activates an inactive type', () async {
      final BenefitType changed = await useCase.execute(buildBenefitType(id: 4, active: false));

      expect(repository.calls, <String>['activate']);
      expect(changed.active, isTrue);
    });
  });

  group('GetBenefitTypesUseCase', () {
    test('lists the catalog sorted by name without minding capital letters', () async {
      repository.types = <BenefitType>[
        buildBenefitType(id: 1, name: 'Seguro médico'),
        buildBenefitType(id: 2, name: 'bono de alimentos'),
        buildBenefitType(id: 3, name: 'Movilidad'),
      ];

      final List<BenefitType> types = await GetBenefitTypesUseCase(repository: repository).execute();

      expect(types.map((BenefitType type) => type.id), <int>[2, 3, 1]);
    });
  });
}
