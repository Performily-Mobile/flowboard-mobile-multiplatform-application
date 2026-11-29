import 'package:flowboard/core/domain/file_reference.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_page.dart';
import 'package:flowboard/features/request/domain/entity/request_person.dart';
import 'package:flowboard/features/request/domain/repository/request_employee_directory.dart';
import 'package:flowboard/features/request/domain/repository/request_repository.dart';
import 'package:flowboard/features/request/domain/valueobject/approver_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_period.dart';
import 'package:flowboard/features/request/domain/valueobject/request_sort_order.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';

/// Request with default data, used as input of the tests.
Request buildRequest({
  int id = 1,
  int requesterId = 10,
  RequestStatus status = RequestStatus.inProgress,
  int? approverEmployeeId = 20,
  RequestPeriod? period,
  List<RequestFieldValue> fieldValues = const <RequestFieldValue>[],
  List<RequestHistoryEntry> history = const <RequestHistoryEntry>[],
}) {
  return Request(
    id: id,
    requesterId: requesterId,
    requestTypeId: 1,
    requestTypeName: 'Vacaciones',
    status: status,
    period: period,
    requestedDays: period?.days ?? 0,
    approverType: ApproverType.directManager,
    approverEmployeeId: approverEmployeeId,
    submittedAt: DateTime(2026, 11, 20),
    fieldValues: fieldValues,
    attachments: const <FileReference>[],
    history: history,
  );
}

/// Attachment already stored, used by the requests that need a document.
FileReference buildAttachment() {
  return FileReference(
    fileName: 'certificado.pdf',
    contentType: 'application/pdf',
    sizeInBytes: 2048,
    storageUrl: 'file:///data/user/0/flowboard/certificado.pdf',
  );
}

/// Request repository that keeps the calls it receives instead of calling the API.
class FakeRequestRepository implements RequestRepository {
  /// Names of the operations called, in order.
  final List<String> calls = <String>[];

  int? lastRequestId;
  int? lastActorId;
  String? lastComment;
  int? lastRequesterId;
  int? lastRequestTypeId;
  RequestPeriod? lastPeriod;
  List<RequestFieldValue>? lastFieldValues;
  List<FileReference>? lastAttachments;

  @override
  Future<Request> submit({
    required int requesterId,
    required int requestTypeId,
    required RequestPeriod? period,
    required List<RequestFieldValue> fieldValues,
    required List<FileReference> attachments,
  }) async {
    calls.add('submit');
    lastRequesterId = requesterId;
    lastRequestTypeId = requestTypeId;
    lastPeriod = period;
    lastFieldValues = fieldValues;
    lastAttachments = attachments;
    return buildRequest(id: 99, requesterId: requesterId, period: period, fieldValues: fieldValues);
  }

  @override
  Future<Request> approve(int requestId, int actorId) async {
    _record('approve', requestId, actorId, null);
    return buildRequest(id: requestId, status: RequestStatus.approved);
  }

  @override
  Future<Request> reject(int requestId, int actorId, String reason) async {
    _record('reject', requestId, actorId, reason);
    return buildRequest(id: requestId, status: RequestStatus.rejected);
  }

  @override
  Future<Request> returnForReview(int requestId, int actorId, String comment) async {
    _record('returnForReview', requestId, actorId, comment);
    return buildRequest(id: requestId, status: RequestStatus.underReview);
  }

  @override
  Future<Request> resubmit({
    required int requestId,
    required int actorId,
    required List<RequestFieldValue> fieldValues,
    required List<FileReference> attachments,
    required String? comment,
  }) async {
    _record('resubmit', requestId, actorId, comment);
    lastFieldValues = fieldValues;
    lastAttachments = attachments;
    return buildRequest(id: requestId, status: RequestStatus.inProgress, fieldValues: fieldValues);
  }

  @override
  Future<Request> cancel(int requestId, int actorId) async {
    _record('cancel', requestId, actorId, null);
    return buildRequest(id: requestId, status: RequestStatus.cancelled);
  }

  @override
  Future<RequestPage> getAll({
    List<RequestStatus> statuses = const <RequestStatus>[],
    int? approverId,
    int page = 0,
    int size = RequestPage.defaultSize,
  }) =>
      throw UnimplementedError();

  @override
  Future<RequestPage> getRequestsOf(
    int requesterId, {
    RequestStatus? status,
    int page = 0,
    int size = RequestPage.defaultSize,
  }) =>
      throw UnimplementedError();

  @override
  Future<RequestPage> getPendingForApprover(
    int approverId, {
    int? requestTypeId,
    RequestSortOrder sort = RequestSortOrder.oldestFirst,
    int page = 0,
    int size = RequestPage.defaultSize,
  }) =>
      throw UnimplementedError();

  @override
  Future<RequestPage> getPendingForHrStaff({
    int? requestTypeId,
    RequestSortOrder sort = RequestSortOrder.oldestFirst,
    int page = 0,
    int size = RequestPage.defaultSize,
  }) =>
      throw UnimplementedError();

  @override
  Future<Request> getRequest(int requestId) => throw UnimplementedError();

  void _record(String operation, int requestId, int actorId, String? comment) {
    calls.add(operation);
    lastRequestId = requestId;
    lastActorId = actorId;
    lastComment = comment;
  }
}

/// Directory of Workspace with fixed people; it can be set to fail like a lost connection.
class FakeRequestEmployeeDirectory implements RequestEmployeeDirectory {
  /// Creates the directory with [people].
  FakeRequestEmployeeDirectory(this.people, {this.fails = false});

  final List<RequestPerson> people;
  final bool fails;

  /// Times that the whole list of people was read.
  int reads = 0;

  @override
  Future<List<RequestPerson>> getPeople() async {
    reads++;
    if (fails) throw Exception('Workspace no responde');
    return people;
  }

  @override
  Future<RequestPerson> getPerson(int employeeId) async {
    return people.firstWhere((RequestPerson person) => person.id == employeeId);
  }
}
