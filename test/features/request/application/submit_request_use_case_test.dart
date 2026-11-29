import 'package:flowboard/core/domain/file_reference.dart';
import 'package:flowboard/features/request/application/usecase/submit_request_use_case.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_type.dart';
import 'package:flowboard/features/request/domain/valueobject/balance_deduction.dart';
import 'package:flowboard/features/request/domain/valueobject/field_data_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_period.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flowboard/features/request/domain/valueobject/request_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_session.dart';
import '../../../support/request_fakes.dart';

/// Tests of the flow to send a new request (US27 and US28).
void main() {
  const RequestType vacation = RequestType(
    id: 1,
    name: 'Vacaciones',
    description: null,
    requiresAttachment: false,
    balanceDeduction: BalanceDeduction.vacationDays,
    active: true,
    fields: <RequestField>[
      RequestField(id: 1, key: 'reason', label: 'Motivo', dataType: FieldDataType.text, isRequired: false, displayOrder: 1),
    ],
  );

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
      RequestField(id: 3, key: 'days', label: 'Días indicados', dataType: FieldDataType.number, isRequired: false, displayOrder: 2),
    ],
  );

  final RequestPeriod threeDays = RequestPeriod(startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 3));

  late FakeRequestRepository repository;
  late SubmitRequestUseCase useCase;

  setUp(() async {
    repository = FakeRequestRepository();
    useCase = SubmitRequestUseCase(repository: repository, currentEmployeeProvider: await signedInAs(10));
  });

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  test('sends a valid request with the employee of the session and clean values', () async {
    final Request sent = await useCase.execute(
      type: vacation,
      period: threeDays,
      fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'reason', value: '  Viaje familiar  ')],
      attachments: const <FileReference>[],
    );

    expect(repository.calls, <String>['submit']);
    expect(repository.lastRequesterId, 10);
    expect(repository.lastRequestTypeId, 1);
    expect(repository.lastPeriod?.days, 3);
    expect(repository.lastFieldValues?.single.value, 'Viaje familiar');
    expect(sent.status, RequestStatus.inProgress);
  });

  test('does not send the optional fields left blank', () async {
    await useCase.execute(
      type: vacation,
      period: threeDays,
      fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'reason', value: '   ')],
      attachments: const <FileReference>[],
    );

    expect(repository.lastFieldValues, isEmpty);
  });

  test('blocks a request with a required field left blank', () {
    expect(
      () => useCase.execute(
        type: medicalLeave,
        period: threeDays,
        fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'diagnosis', value: ' ')],
        attachments: <FileReference>[buildAttachment()],
      ),
      throwsMessage('Completa el campo "Diagnóstico".'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a field with a wrong format', () {
    expect(
      () => useCase.execute(
        type: medicalLeave,
        period: threeDays,
        fieldValues: const <RequestFieldValue>[
          RequestFieldValue(key: 'diagnosis', value: 'Gripe'),
          RequestFieldValue(key: 'days', value: 'tres'),
        ],
        attachments: <FileReference>[buildAttachment()],
      ),
      throwsMessage('Revisa el formato de "Días indicados".'),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a field longer than 500 characters', () {
    expect(
      () => useCase.execute(
        type: vacation,
        period: threeDays,
        fieldValues: <RequestFieldValue>[RequestFieldValue(key: 'reason', value: 'a' * 501)],
        attachments: const <FileReference>[],
      ),
      throwsMessage('"Motivo" admite hasta 500 caracteres.'),
    );
  });

  test('blocks a request that discounts balance without a period of whole days', () {
    final RequestPeriod hourly = RequestPeriod(
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 1),
      startTime: RequestTime(9, 0),
      endTime: RequestTime(13, 0),
    );
    const String message = 'Este tipo de solicitud necesita un periodo de días completos.';

    expect(
      () => useCase.execute(
        type: vacation,
        period: hourly,
        fieldValues: const <RequestFieldValue>[],
        attachments: const <FileReference>[],
      ),
      throwsMessage(message),
    );
    expect(
      () => useCase.execute(
        type: vacation,
        period: null,
        fieldValues: const <RequestFieldValue>[],
        attachments: const <FileReference>[],
      ),
      throwsMessage(message),
    );
    expect(repository.calls, isEmpty);
  });

  test('blocks a request without the required attachment', () {
    expect(
      () => useCase.execute(
        type: medicalLeave,
        period: threeDays,
        fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'diagnosis', value: 'Gripe')],
        attachments: const <FileReference>[],
      ),
      throwsMessage('Adjunta el documento de sustento.'),
    );
    expect(repository.calls, isEmpty);
  });

  test('sends a request with its required attachment', () async {
    await useCase.execute(
      type: medicalLeave,
      period: threeDays,
      fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'diagnosis', value: 'Gripe')],
      attachments: <FileReference>[buildAttachment()],
    );

    expect(repository.calls, <String>['submit']);
    expect(repository.lastAttachments?.single.fileName, 'certificado.pdf');
  });

  test('fails when nobody signed in and does not send the request', () {
    final SubmitRequestUseCase withoutSession =
        SubmitRequestUseCase(repository: repository, currentEmployeeProvider: signedOut());

    expect(
      () => withoutSession.execute(
        type: vacation,
        period: threeDays,
        fieldValues: const <RequestFieldValue>[],
        attachments: const <FileReference>[],
      ),
      throwsStateError,
    );
    expect(repository.calls, isEmpty);
  });
}
