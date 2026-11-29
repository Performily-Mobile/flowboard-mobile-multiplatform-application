import 'package:flowboard/features/request/application/usecase/request_people_resolver.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_page.dart';
import 'package:flowboard/features/request/domain/entity/request_person.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/request_fakes.dart';

/// Tests of how the requests get the names of their people from Workspace.
void main() {
  const List<RequestPerson> people = <RequestPerson>[
    RequestPerson(id: 10, name: 'Ana Torres', jobDescription: 'Analista · Finanzas', directManagerId: 20),
    RequestPerson(id: 20, name: 'Luis Rojas', jobDescription: 'Jefe · Finanzas', directManagerId: null),
  ];

  final Request withHistory = buildRequest(
    history: <RequestHistoryEntry>[
      RequestHistoryEntry(
        id: 1,
        previousStatus: null,
        newStatus: RequestStatus.inProgress,
        actorId: 10,
        actorName: null,
        comment: null,
        occurredAt: DateTime(2026, 11, 20),
      ),
      RequestHistoryEntry(
        id: 2,
        previousStatus: RequestStatus.inProgress,
        newStatus: RequestStatus.underReview,
        actorId: 20,
        actorName: null,
        comment: 'Corrige las fechas.',
        occurredAt: DateTime(2026, 11, 21),
      ),
    ],
  );

  test('completes the requester, the approver and the history actors', () async {
    final RequestPeopleResolver resolver = RequestPeopleResolver(directory: FakeRequestEmployeeDirectory(people));

    final Request resolved = await resolver.resolve(withHistory);

    expect(resolved.requesterName, 'Ana Torres');
    expect(resolved.approverName, 'Luis Rojas');
    expect(resolved.history.map((RequestHistoryEntry entry) => entry.actorName), <String>['Ana Torres', 'Luis Rojas']);
  });

  test('keeps the default names when Workspace fails', () async {
    final RequestPeopleResolver resolver =
        RequestPeopleResolver(directory: FakeRequestEmployeeDirectory(people, fails: true));

    final Request resolved = await resolver.resolve(withHistory);

    expect(resolved.requesterName, 'Colaborador #10');
    expect(resolved.approverName, 'Jefe directo');
    expect(resolved.history.first.actorName, isNull);
  });

  test('does not call Workspace for an empty list', () async {
    final FakeRequestEmployeeDirectory directory = FakeRequestEmployeeDirectory(people);

    final List<Request> resolved = await RequestPeopleResolver(directory: directory).resolveAll(<Request>[]);

    expect(resolved, isEmpty);
    expect(directory.reads, 0);
  });

  test('reads Workspace once for a whole page and keeps the page data', () async {
    final FakeRequestEmployeeDirectory directory = FakeRequestEmployeeDirectory(people);
    final RequestPage page = RequestPage(
      items: <Request>[buildRequest(id: 1), buildRequest(id: 2)],
      page: 1,
      size: 20,
      totalItems: 22,
      totalPages: 2,
      hasNext: false,
    );

    final RequestPage resolved = await RequestPeopleResolver(directory: directory).resolvePage(page);

    expect(directory.reads, 1);
    expect(resolved.page, 1);
    expect(resolved.totalItems, 22);
    expect(resolved.items.map((Request request) => request.requesterName), <String>['Ana Torres', 'Ana Torres']);
  });
}
