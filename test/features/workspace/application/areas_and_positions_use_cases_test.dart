import 'package:flowboard/core/domain/money.dart';
import 'package:flowboard/features/workspace/application/usecase/create_area_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/create_position_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/deactivate_area_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_areas_use_case.dart';
import 'package:flowboard/features/workspace/application/usecase/get_positions_use_case.dart';
import 'package:flowboard/features/workspace/domain/entity/area.dart';
import 'package:flowboard/features/workspace/domain/entity/position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/workspace_builders.dart';
import '../../../support/workspace_fakes.dart';

/// Tests of the flows of the catalog of areas and positions (US09 and US10).
void main() {
  Matcher throwsArgument(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));
  Matcher throwsState(String message) =>
      throwsA(isA<StateError>().having((StateError e) => e.message, 'message', message));

  group('CreateAreaUseCase', () {
    late FakeAreaRepository repository;
    late CreateAreaUseCase useCase;

    setUp(() {
      repository = FakeAreaRepository();
      useCase = CreateAreaUseCase(repository: repository);
    });

    test('creates the area with the name and description without extra spaces', () async {
      final Area area = await useCase.execute('  Finanzas  ', '  Gestión contable  ');

      expect(repository.calls, <String>['createArea']);
      expect(repository.lastName, 'Finanzas');
      expect(repository.lastDescription, 'Gestión contable');
      expect(area.name, 'Finanzas');
    });

    test('sends no description when it is left blank', () async {
      await useCase.execute('Finanzas', '   ');

      expect(repository.lastDescription, isNull);
    });

    test('blocks an area without name or with a name longer than 80 characters', () {
      expect(() => useCase.execute('  ', null), throwsArgument('El nombre del área es obligatorio.'));
      expect(() => useCase.execute('a' * 81, null), throwsArgument('El nombre admite hasta 80 caracteres.'));
      expect(repository.calls, isEmpty);
    });
  });

  group('DeactivateAreaUseCase', () {
    late FakeAreaRepository repository;
    late DeactivateAreaUseCase useCase;

    setUp(() {
      repository = FakeAreaRepository();
      useCase = DeactivateAreaUseCase(repository: repository);
    });

    test('deactivates an active area without active employees', () async {
      final Area area = await useCase.execute(buildArea(id: 3));

      expect(repository.calls, <String>['deactivateArea']);
      expect(repository.lastAreaId, 3);
      expect(area.active, isFalse);
    });

    test('blocks an area that is already inactive', () {
      expect(() => useCase.execute(buildArea(active: false)), throwsState('El área ya está desactivada.'));
      expect(repository.calls, isEmpty);
    });

    test('blocks an area that still has active employees', () {
      expect(
        () => useCase.execute(buildArea(activeEmployees: 4)),
        throwsState('El área tiene colaboradores activos. Reasígnalos antes de desactivarla.'),
      );
      expect(repository.calls, isEmpty);
    });
  });

  group('GetAreasUseCase', () {
    final FakeAreaRepository repository = FakeAreaRepository(<Area>[
      buildArea(id: 1, name: 'ventas'),
      buildArea(id: 2, name: 'Finanzas', active: false),
      buildArea(id: 3, name: 'Logística'),
    ]);

    test('lists the areas sorted by name without caring about uppercase', () async {
      final List<Area> areas = await GetAreasUseCase(repository: repository).execute();

      expect(areas.map((Area area) => area.name), <String>['Finanzas', 'Logística', 'ventas']);
    });

    test('lists only the active areas when asked', () async {
      final List<Area> areas = await GetAreasUseCase(repository: repository).execute(onlyActive: true);

      expect(areas.map((Area area) => area.id), <int>[3, 1]);
    });
  });

  group('CreatePositionUseCase', () {
    late FakePositionRepository repository;
    late CreatePositionUseCase useCase;

    setUp(() {
      repository = FakePositionRepository();
      useCase = CreatePositionUseCase(repository: repository);
    });

    test('creates the position in its area with the title without extra spaces', () async {
      final Position position = await useCase.execute('  Analista contable ', 1, Money(amount: 3500));

      expect(repository.calls, <String>['createPosition']);
      expect(repository.lastTitle, 'Analista contable');
      expect(repository.lastAreaId, 1);
      expect(position.referenceSalary.amount, 3500);
    });

    test('blocks a position without title or with a title longer than 80 characters', () {
      expect(() => useCase.execute('', 1, Money(amount: 3500)), throwsArgument('El nombre de la posición es obligatorio.'));
      expect(
        () => useCase.execute('a' * 81, 1, Money(amount: 3500)),
        throwsArgument('El nombre admite hasta 80 caracteres.'),
      );
      expect(repository.calls, isEmpty);
    });
  });

  group('GetPositionsUseCase', () {
    Position position(int id, String title, {bool active = true}) {
      return Position(
        id: id,
        title: title,
        areaId: 1,
        areaName: 'Finanzas',
        referenceSalary: Money(amount: 3000),
        active: active,
      );
    }

    test('lists the positions of an area sorted by title', () async {
      final FakePositionRepository repository = FakePositionRepository(<Position>[
        position(1, 'Tesorero'),
        position(2, 'analista'),
        position(3, 'Contador', active: false),
      ]);

      final List<Position> all = await GetPositionsUseCase(repository: repository).execute(areaId: 1);
      final List<Position> active = await GetPositionsUseCase(repository: repository).execute(onlyActive: true);

      expect(repository.lastAreaId, isNull);
      expect(all.map((Position item) => item.title), <String>['analista', 'Contador', 'Tesorero']);
      expect(active.map((Position item) => item.title), <String>['analista', 'Tesorero']);
    });
  });
}
