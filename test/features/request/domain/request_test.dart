import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_person.dart';
import 'package:flowboard/features/request/domain/valueobject/approver_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the request entity.
void main() {
  RequestHistoryEntry entry(int id, RequestStatus? previous, RequestStatus next, {String? comment}) {
    return RequestHistoryEntry(
      id: id,
      previousStatus: previous,
      newStatus: next,
      actorId: 20,
      actorName: null,
      comment: comment,
      occurredAt: DateTime(2026, 11, id),
    );
  }

  Request request({
    RequestStatus status = RequestStatus.inProgress,
    ApproverType approverType = ApproverType.directManager,
    RequestPerson? requester,
    RequestPerson? approver,
    List<RequestHistoryEntry> history = const <RequestHistoryEntry>[],
    List<RequestFieldValue> fieldValues = const <RequestFieldValue>[],
  }) {
    return Request(
      id: 1,
      requesterId: 10,
      requestTypeId: 3,
      requestTypeName: 'Vacaciones',
      status: status,
      period: null,
      requestedDays: 0,
      approverType: approverType,
      approverEmployeeId: 20,
      submittedAt: DateTime(2026, 11, 2),
      fieldValues: fieldValues,
      attachments: const [],
      history: history,
      requester: requester,
      approver: approver,
    );
  }

  const RequestPerson ana = RequestPerson(
    id: 10,
    name: 'Ana Torres',
    jobDescription: 'Analista · Finanzas',
    directManagerId: 20,
  );
  const RequestPerson luis = RequestPerson(
    id: 20,
    name: 'Luis Rojas',
    jobDescription: 'Jefe · Finanzas',
    directManagerId: null,
  );

  group('Request status', () {
    test('a request in progress is pending and not resolved', () {
      final Request pending = request();

      expect(pending.isPending, isTrue);
      expect(pending.isUnderReview, isFalse);
      expect(pending.isResolved, isFalse);
    });

    test('a request returned for review is under review', () {
      expect(request(status: RequestStatus.underReview).isUnderReview, isTrue);
    });

    test('approved, rejected and cancelled requests are resolved', () {
      expect(request(status: RequestStatus.approved).isResolved, isTrue);
      expect(request(status: RequestStatus.rejected).isResolved, isTrue);
      expect(request(status: RequestStatus.cancelled).isResolved, isTrue);
    });
  });

  group('Request people', () {
    test('the HR staff approver is shown as Recursos Humanos', () {
      expect(request(approverType: ApproverType.hrStaff).approverName, 'Recursos Humanos');
    });

    test('the direct manager is shown by name or with a default text', () {
      expect(request(approver: luis).approverName, 'Luis Rojas');
      expect(request().approverName, 'Jefe directo');
    });

    test('the requester is shown by name or with its identifier', () {
      expect(request(requester: ana).requesterName, 'Ana Torres');
      expect(request().requesterName, 'Colaborador #10');
    });

    test('withPeople keeps the data and completes the names', () {
      final Request original = request(status: RequestStatus.approved);

      final Request completed = original.withPeople(
        requester: ana,
        approver: luis,
        history: <RequestHistoryEntry>[entry(1, null, RequestStatus.inProgress).withActorName('Ana Torres')],
      );

      expect(completed.id, original.id);
      expect(completed.status, RequestStatus.approved);
      expect(completed.requesterName, 'Ana Torres');
      expect(completed.approverName, 'Luis Rojas');
      expect(completed.history.single.actorName, 'Ana Torres');
    });
  });

  group('Request history', () {
    test('reviewComment returns the last time it was returned for review', () {
      final Request returnedTwice = request(
        status: RequestStatus.inProgress,
        history: <RequestHistoryEntry>[
          entry(1, null, RequestStatus.inProgress),
          entry(2, RequestStatus.inProgress, RequestStatus.underReview, comment: 'Adjunta el certificado.'),
          entry(3, RequestStatus.underReview, RequestStatus.inProgress),
          entry(4, RequestStatus.inProgress, RequestStatus.underReview, comment: 'Corrige las fechas.'),
          entry(5, RequestStatus.underReview, RequestStatus.inProgress),
        ],
      );

      expect(returnedTwice.reviewComment?.comment, 'Corrige las fechas.');
    });

    test('reviewComment is null when it was never returned', () {
      expect(request(history: <RequestHistoryEntry>[entry(1, null, RequestStatus.inProgress)]).reviewComment, isNull);
    });

    test('lastChange returns the entry that led to the current status', () {
      final Request approved = request(
        status: RequestStatus.approved,
        history: <RequestHistoryEntry>[
          entry(1, null, RequestStatus.inProgress),
          entry(2, RequestStatus.inProgress, RequestStatus.approved, comment: 'Aprobado.'),
        ],
      );

      expect(approved.lastChange?.id, 2);
      expect(approved.lastChange?.comment, 'Aprobado.');
    });
  });

  group('Request field values', () {
    test('value returns the dynamic field or null', () {
      final Request withFields = request(
        fieldValues: const <RequestFieldValue>[RequestFieldValue(key: 'reason', value: 'Viaje familiar')],
      );

      expect(withFields.value('reason'), 'Viaje familiar');
      expect(withFields.value('destination'), isNull);
    });
  });
}
