import 'package:flowboard/features/benefits/application/usecase/register_delivery_use_case.dart';
import 'package:flowboard/features/benefits/domain/entity/benefit_assignment.dart';
import 'package:flowboard/features/benefits/domain/valueobject/assignment_status.dart';
import 'package:flowboard/features/iam/domain/valueobject/account_role.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/benefits_fakes.dart';
import '../../../support/fake_session.dart';

/// Tests of the registration of the delivery of a benefit (US39).
void main() {
  final DateTime today = DateTime(2026, 12, 15);

  late FakeBenefitAssignmentRepository repository;
  late RegisterDeliveryUseCase useCase;
  late BenefitAssignment pending;

  setUp(() async {
    repository = FakeBenefitAssignmentRepository();
    useCase = RegisterDeliveryUseCase(
      repository: repository,
      currentEmployeeProvider: await signedInAs(3, role: AccountRole.humanResources),
    );
    pending = buildAssignment(id: 7, startDate: DateTime(2026, 12, 1));
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  test('registers the delivery as the HR staff of the session with clean notes', () async {
    final BenefitAssignment delivered =
        await useCase.execute(pending, DateTime(2026, 12, 10), '  Entregado en oficina  ', today: today);

    expect(repository.calls, <String>['registerDelivery']);
    expect(repository.lastAssignmentId, 7);
    expect(repository.lastDeliveredOn, DateTime(2026, 12, 10));
    expect(repository.lastRegisteredById, 3);
    expect(repository.lastNotes, 'Entregado en oficina');
    expect(delivered.status, AssignmentStatus.delivered);
  });

  test('does not send notes left blank', () async {
    await useCase.execute(pending, today, '   ', today: today);

    expect(repository.lastNotes, isNull);
  });

  test('accepts today and the first day of the validity as delivery dates', () async {
    await useCase.execute(pending, today, null, today: today);
    await useCase.execute(pending, DateTime(2026, 12, 1), null, today: today);

    expect(repository.calls, <String>['registerDelivery', 'registerDelivery']);
  });

  test('takes only the day of today into account, not its time', () async {
    await useCase.execute(pending, today, null, today: DateTime(2026, 12, 15, 23, 59));

    expect(repository.calls, <String>['registerDelivery']);
  });

  test('blocks a delivery date in the future', () {
    expect(
      () => useCase.execute(pending, DateTime(2026, 12, 16), null, today: today),
      throwsMessage('La fecha de entrega no puede ser futura.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a delivery date before the validity starts', () {
    expect(
      () => useCase.execute(pending, DateTime(2026, 11, 30), null, today: today),
      throwsMessage('La fecha de entrega no puede ser anterior al inicio de la vigencia.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a benefit that was already delivered', () {
    final BenefitAssignment delivered = buildAssignment(status: AssignmentStatus.delivered);

    expect(() => useCase.execute(delivered, today, null, today: today), throwsStateError);
    expect(repository.calls, isEmpty);
  });

  test('blocks a cancelled assignment', () {
    final BenefitAssignment cancelled = buildAssignment(status: AssignmentStatus.cancelled);

    expect(() => useCase.execute(cancelled, today, null, today: today), throwsStateError);
    expect(repository.calls, isEmpty);
  });

  test('fails when nobody signed in and does not register the delivery', () {
    final RegisterDeliveryUseCase withoutSession =
        RegisterDeliveryUseCase(repository: repository, currentEmployeeProvider: signedOut());

    expect(() => withoutSession.execute(pending, today, null, today: today), throwsStateError);
    expect(repository.calls, isEmpty);
  });
}
