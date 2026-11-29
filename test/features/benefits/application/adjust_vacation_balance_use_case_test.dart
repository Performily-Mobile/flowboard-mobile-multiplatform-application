import 'package:flowboard/features/benefits/application/usecase/adjust_vacation_balance_use_case.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flowboard/features/benefits/domain/valueobject/adjustment_operation.dart';
import 'package:flowboard/features/iam/domain/valueobject/account_role.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/benefits_fakes.dart';
import '../../../support/fake_session.dart';

/// Tests of the manual adjustment of a vacation balance by HR (US42).
void main() {
  late FakeVacationBalanceRepository repository;
  late AdjustVacationBalanceUseCase useCase;
  late VacationBalance balance;

  setUp(() async {
    repository = FakeVacationBalanceRepository();
    useCase = AdjustVacationBalanceUseCase(
      repository: repository,
      currentEmployeeProvider: await signedInAs(3, role: AccountRole.humanResources),
    );
    balance = buildVacationBalance(employeeId: 10, accruedDays: 15, usedDays: 5);
  });

  Matcher throwsAdjustment(AdjustmentField field, String message) => throwsA(
        isA<AdjustmentValidationError>()
            .having((AdjustmentValidationError e) => e.field, 'field', field)
            .having((AdjustmentValidationError e) => e.message, 'message', message),
      );

  test('adds days with the reason without extra spaces and the HR staff as author', () async {
    await useCase.execute(balance, AdjustmentOperation.add, 2.5, '  Corrección del devengo de octubre  ');

    expect(repository.calls, <String>['adjust']);
    expect(repository.lastEmployeeId, 10);
    expect(repository.lastOperation, AdjustmentOperation.add);
    expect(repository.lastDays, 2.5);
    expect(repository.lastReason, 'Corrección del devengo de octubre');
    expect(repository.lastAuthorId, 3);
  });

  test('deducts exactly the available days', () async {
    await useCase.execute(balance, AdjustmentOperation.deduct, 10, 'Vacaciones tomadas sin solicitud');

    expect(repository.calls, <String>['adjust']);
    expect(repository.lastOperation, AdjustmentOperation.deduct);
  });

  test('blocks an adjustment without a reason', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, 1, '   '),
      throwsAdjustment(AdjustmentField.reason, 'Ingresa el motivo del ajuste.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a reason longer than 250 characters', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, 1, 'a' * 251),
      throwsAdjustment(AdjustmentField.reason, 'El motivo admite hasta 250 caracteres.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a quantity that is zero or negative', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, 0, 'Corrección'),
      throwsAdjustment(AdjustmentField.days, 'Ingresa una cantidad mayor que cero.'),
    );
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, -1, 'Corrección'),
      throwsAdjustment(AdjustmentField.days, 'Ingresa una cantidad mayor que cero.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a quantity with more than 2 decimals', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, 1.255, 'Corrección'),
      throwsAdjustment(AdjustmentField.days, 'Usa como máximo 2 decimales.'),
    );
  });

  test('blocks a quantity with more than 4 integer digits', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.add, 10000, 'Corrección'),
      throwsAdjustment(AdjustmentField.days, 'La cantidad admite hasta 4 dígitos enteros.'),
    );
  });

  test('blocks a deduction that would leave the balance negative', () {
    expect(
      () => useCase.execute(balance, AdjustmentOperation.deduct, 10.5, 'Corrección'),
      throwsAdjustment(AdjustmentField.days, 'No puede descontar más de los días disponibles.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('fails when nobody signed in and does not adjust the balance', () {
    final AdjustVacationBalanceUseCase withoutSession =
        AdjustVacationBalanceUseCase(repository: repository, currentEmployeeProvider: signedOut());

    expect(() => withoutSession.execute(balance, AdjustmentOperation.add, 1, 'Corrección'), throwsStateError);
    expect(repository.calls, isEmpty);
  });
}
