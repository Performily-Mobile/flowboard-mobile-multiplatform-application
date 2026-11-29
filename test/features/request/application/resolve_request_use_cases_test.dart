import 'package:flowboard/features/iam/domain/valueobject/account_role.dart';
import 'package:flowboard/features/request/application/usecase/approve_request_use_case.dart';
import 'package:flowboard/features/request/application/usecase/reject_request_use_case.dart';
import 'package:flowboard/features/request/application/usecase/return_request_for_review_use_case.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_session.dart';
import '../../../support/request_fakes.dart';

/// Tests of the flows of the approver: approve, reject and return for review (US33, US34 and US35).
void main() {
  late FakeRequestRepository repository;
  late Request pending;

  setUp(() {
    repository = FakeRequestRepository();
    pending = buildRequest(id: 7, requesterId: 10, approverEmployeeId: 20);
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('ApproveRequestUseCase', () {
    test('approves the request as the employee of the session', () async {
      final ApproveRequestUseCase useCase = ApproveRequestUseCase(
        repository: repository,
        currentEmployeeProvider: await signedInAs(20),
      );

      final Request approved = await useCase.execute(pending);

      expect(repository.calls, <String>['approve']);
      expect(repository.lastRequestId, 7);
      expect(repository.lastActorId, 20);
      expect(approved.status, RequestStatus.approved);
    });

    test('the HR staff approves with its own identifier', () async {
      final ApproveRequestUseCase useCase = ApproveRequestUseCase(
        repository: repository,
        currentEmployeeProvider: await signedInAs(3, role: AccountRole.humanResources),
      );

      await useCase.execute(pending);

      expect(repository.lastActorId, 3);
    });
  });

  group('RejectRequestUseCase', () {
    late RejectRequestUseCase useCase;

    setUp(() async {
      useCase = RejectRequestUseCase(repository: repository, currentEmployeeProvider: await signedInAs(20));
    });

    test('rejects the request with the reason without extra spaces', () async {
      final Request rejected = await useCase.execute(pending, '  No hay personal disponible esa semana.  ');

      expect(repository.calls, <String>['reject']);
      expect(repository.lastComment, 'No hay personal disponible esa semana.');
      expect(rejected.status, RequestStatus.rejected);
    });

    test('blocks a rejection without reason', () {
      expect(() => useCase.execute(pending, '   '), throwsMessage('Ingresa el motivo para rechazar la solicitud.'));
      expect(repository.calls, isEmpty);
    });

    test('accepts a reason of 500 characters and blocks a longer one', () async {
      await useCase.execute(pending, 'a' * 500);
      expect(repository.calls, <String>['reject']);

      expect(() => useCase.execute(pending, 'a' * 501), throwsMessage('El motivo admite hasta 500 caracteres.'));
      expect(repository.calls, <String>['reject']);
    });
  });

  group('ReturnRequestForReviewUseCase', () {
    late ReturnRequestForReviewUseCase useCase;

    setUp(() async {
      useCase = ReturnRequestForReviewUseCase(repository: repository, currentEmployeeProvider: await signedInAs(20));
    });

    test('returns the request with the comment for the employee', () async {
      final Request returned = await useCase.execute(pending, ' Adjunta el certificado médico. ');

      expect(repository.calls, <String>['returnForReview']);
      expect(repository.lastComment, 'Adjunta el certificado médico.');
      expect(returned.isUnderReview, isTrue);
    });

    test('blocks a return without comment', () {
      expect(() => useCase.execute(pending, ''), throwsMessage('Ingresa un comentario para el colaborador.'));
      expect(repository.calls, isEmpty);
    });

    test('blocks a comment longer than 500 characters', () {
      expect(() => useCase.execute(pending, 'a' * 501), throwsMessage('El comentario admite hasta 500 caracteres.'));
    });
  });
}
