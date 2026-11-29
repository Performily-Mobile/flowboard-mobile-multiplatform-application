import 'package:flowboard/core/domain/file_reference.dart';
import 'package:flowboard/features/request/application/usecase/cancel_request_use_case.dart';
import 'package:flowboard/features/request/application/usecase/resubmit_request_use_case.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_type.dart';
import 'package:flowboard/features/request/domain/valueobject/balance_deduction.dart';
import 'package:flowboard/features/request/domain/valueobject/field_data_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_session.dart';
import '../../../support/request_fakes.dart';

/// Tests of the flows of the requester: cancel and resubmit a request (US31 and US35).
void main() {
  late FakeRequestRepository repository;

  setUp(() {
    repository = FakeRequestRepository();
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('CancelRequestUseCase', () {
    late CancelRequestUseCase useCase;

    setUp(() async {
      useCase = CancelRequestUseCase(repository: repository, currentEmployeeProvider: await signedInAs(10));
    });

    test('cancels a request that is still in progress', () async {
      final Request cancelled = await useCase.execute(buildRequest(id: 5));

      expect(repository.calls, <String>['cancel']);
      expect(repository.lastRequestId, 5);
      expect(repository.lastActorId, 10);
      expect(cancelled.status, RequestStatus.cancelled);
    });

    test('cancels a request that was returned for review', () async {
      await useCase.execute(buildRequest(status: RequestStatus.underReview));

      expect(repository.calls, <String>['cancel']);
    });

    test('blocks the cancellation of a resolved request', () {
      for (final RequestStatus status in <RequestStatus>[
        RequestStatus.approved,
        RequestStatus.rejected,
        RequestStatus.cancelled,
      ]) {
        expect(
          () => useCase.execute(buildRequest(status: status)),
          throwsMessage('La solicitud ya fue resuelta y no se puede cancelar.'),
        );
      }
      expect(repository.calls, isEmpty);
    });
  });

  group('ResubmitRequestUseCase', () {
    const RequestType medicalLeave = RequestType(
      id: 2,
      name: 'Descanso médico',
      description: null,
      requiresAttachment: true,
      balanceDeduction: BalanceDeduction.none,
      active: true,
      fields: <RequestField>[
        RequestField(
          id: 2,
          key: 'diagnosis',
          label: 'Diagnóstico',
          dataType: FieldDataType.text,
          isRequired: true,
          displayOrder: 1,
        ),
      ],
    );

    late ResubmitRequestUseCase useCase;
    late Request returned;

    setUp(() async {
      useCase = ResubmitRequestUseCase(repository: repository, currentEmployeeProvider: await signedInAs(10));
      returned = buildRequest(
        id: 8,
        status: RequestStatus.underReview,
        fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'diagnosis', value: 'Gripe')],
      );
    });

    test('resubmits a returned request with the new attachment and comment', () async {
      final Request resent = await useCase.execute(
        request: returned,
        type: medicalLeave,
        attachments: <FileReference>[buildAttachment()],
        comment: '  Ya adjunté el certificado.  ',
      );

      expect(repository.calls, <String>['resubmit']);
      expect(repository.lastRequestId, 8);
      expect(repository.lastActorId, 10);
      expect(repository.lastComment, 'Ya adjunté el certificado.');
      expect(repository.lastAttachments, hasLength(1));
      expect(resent.isPending, isTrue);
    });

    test('sends no comment when it is left blank', () async {
      await useCase.execute(
        request: returned,
        type: medicalLeave,
        attachments: <FileReference>[buildAttachment()],
        comment: '   ',
      );

      expect(repository.lastComment, isNull);
    });

    test('checks the rules of the type again before resubmitting', () {
      expect(
        () => useCase.execute(request: returned, type: medicalLeave, attachments: const <FileReference>[]),
        throwsMessage('Adjunta el documento de sustento.'),
      );
      expect(repository.calls, isEmpty);
    });

    test('resubmits without checking the rules when the type is unknown', () async {
      await useCase.execute(request: returned, type: null, attachments: const <FileReference>[]);

      expect(repository.calls, <String>['resubmit']);
    });

    test('blocks a request that was not returned for review', () {
      expect(
        () => useCase.execute(request: buildRequest(), type: null, attachments: const <FileReference>[]),
        throwsMessage('Solo se puede reenviar una solicitud devuelta a revisión.'),
      );
      expect(repository.calls, isEmpty);
    });
  });
}
