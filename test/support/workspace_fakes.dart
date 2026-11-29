import 'package:flowboard/core/domain/email_address.dart';
import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/core/domain/file_reference.dart';
import 'package:flowboard/core/domain/money.dart';
import 'package:flowboard/features/workspace/domain/entity/area.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/domain/entity/employee_document.dart';
import 'package:flowboard/features/workspace/domain/entity/job_assignment.dart';
import 'package:flowboard/features/workspace/domain/entity/position.dart';
import 'package:flowboard/features/workspace/domain/repository/area_repository.dart';
import 'package:flowboard/features/workspace/domain/repository/document_file_storage.dart';
import 'package:flowboard/features/workspace/domain/repository/employee_repository.dart';
import 'package:flowboard/features/workspace/domain/repository/position_repository.dart';
import 'package:flowboard/features/workspace/domain/valueobject/address.dart';
import 'package:flowboard/features/workspace/domain/valueobject/birth_date.dart';
import 'package:flowboard/features/workspace/domain/valueobject/contract_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/document_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/document_upload.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_period.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_status.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document.dart';
import 'package:flowboard/features/workspace/domain/valueobject/organization_chart.dart';
import 'package:flowboard/features/workspace/domain/valueobject/person_name.dart';
import 'package:flowboard/features/workspace/domain/valueobject/phone_number.dart';
import 'package:flowboard/features/workspace/domain/valueobject/termination_details.dart';

import 'workspace_builders.dart';

/// Employee repository with fixed employees that keeps the calls it receives.
class FakeEmployeeRepository implements EmployeeRepository {
  /// Creates the repository with [employees].
  FakeEmployeeRepository([this.employees = const <Employee>[]]);

  final List<Employee> employees;

  /// Names of the operations called, in order.
  final List<String> calls = <String>[];

  String? lastSearch;
  int? lastAreaId;
  EmploymentStatus? lastStatus;
  int? lastPositionId;
  EmployeeId? lastEmployeeId;
  EmployeeId? lastManagerId;
  TerminationDetails? lastTermination;
  DocumentType? lastDocumentType;
  FileReference? lastFile;

  @override
  Future<List<Employee>> getEmployees({String? search, int? areaId, EmploymentStatus? status, int? positionId}) async {
    calls.add('getEmployees');
    lastSearch = search;
    lastAreaId = areaId;
    lastStatus = status;
    lastPositionId = positionId;
    return List<Employee>.of(employees);
  }

  @override
  Future<Employee> getEmployeeById(EmployeeId id) async {
    calls.add('getEmployeeById');
    lastEmployeeId = id;
    return employees.firstWhere((Employee employee) => employee.id == id, orElse: () => buildEmployee(id: id.value));
  }

  @override
  Future<Employee> registerEmployee({
    required PersonName name,
    required IdentityDocument identityDocument,
    required BirthDate birthDate,
    required EmailAddress email,
    required PhoneNumber phoneNumber,
    required Address address,
    required ContractType contractType,
    required EmploymentPeriod employmentPeriod,
    required int areaId,
    required int positionId,
    required EmployeeId? directManagerId,
  }) async {
    calls.add('registerEmployee');
    lastAreaId = areaId;
    lastPositionId = positionId;
    lastManagerId = directManagerId;
    return buildEmployee(
      id: 50,
      firstName: name.firstName,
      lastName: name.lastName,
      directManagerId: directManagerId?.value,
    );
  }

  @override
  Future<Employee> assignDirectManager(EmployeeId id, EmployeeId managerId) async {
    calls.add('assignDirectManager');
    lastEmployeeId = id;
    lastManagerId = managerId;
    return buildEmployee(id: id.value, directManagerId: managerId.value);
  }

  @override
  Future<Employee> removeDirectManager(EmployeeId id) async {
    calls.add('removeDirectManager');
    lastEmployeeId = id;
    return buildEmployee(id: id.value, directManagerId: null);
  }

  @override
  Future<List<Employee>> getSubordinates(EmployeeId id) async {
    calls.add('getSubordinates');
    lastEmployeeId = id;
    return List<Employee>.of(employees);
  }

  @override
  Future<Employee> terminate(EmployeeId id, TerminationDetails termination) async {
    calls.add('terminate');
    lastEmployeeId = id;
    lastTermination = termination;
    return buildEmployee(id: id.value, status: EmploymentStatus.terminated);
  }

  @override
  Future<Employee> reinstate(EmployeeId id, int areaId, int positionId, DateTime reinstatementDate) async {
    calls.add('reinstate');
    lastEmployeeId = id;
    lastAreaId = areaId;
    lastPositionId = positionId;
    return buildEmployee(id: id.value);
  }

  @override
  Future<EmployeeDocument> attachDocument(EmployeeId employeeId, DocumentType documentType, FileReference file) async {
    calls.add('attachDocument');
    lastEmployeeId = employeeId;
    lastDocumentType = documentType;
    lastFile = file;
    return EmployeeDocument(id: 1, documentType: documentType, file: file, uploadedAt: DateTime(2026, 11, 29));
  }

  @override
  Future<Employee> updatePersonalData({
    required EmployeeId id,
    required PersonName name,
    required BirthDate birthDate,
    required EmailAddress email,
    required PhoneNumber phoneNumber,
    required Address address,
  }) =>
      throw UnimplementedError();

  @override
  Future<JobAssignment> assignJob(EmployeeId id, int areaId, int positionId, DateTime effectiveDate) =>
      throw UnimplementedError();

  @override
  Future<List<JobAssignment>> getJobAssignments(EmployeeId employeeId) => throw UnimplementedError();

  @override
  Future<List<EmployeeDocument>> getDocuments(EmployeeId employeeId) => throw UnimplementedError();

  @override
  Future<OrganizationChart> getOrganizationChart(int? areaId) => throw UnimplementedError();
}

/// Area repository with fixed areas that keeps the calls it receives.
class FakeAreaRepository implements AreaRepository {
  /// Creates the repository with [areas].
  FakeAreaRepository([this.areas = const <Area>[]]);

  final List<Area> areas;
  final List<String> calls = <String>[];
  String? lastName;
  String? lastDescription;
  int? lastAreaId;

  @override
  Future<List<Area>> getAreas() async {
    calls.add('getAreas');
    return List<Area>.of(areas);
  }

  @override
  Future<Area> createArea(String name, String? description) async {
    calls.add('createArea');
    lastName = name;
    lastDescription = description;
    return buildArea(id: 9, name: name);
  }

  @override
  Future<Area> deactivateArea(int id) async {
    calls.add('deactivateArea');
    lastAreaId = id;
    return buildArea(id: id, active: false);
  }
}

/// Position repository with fixed positions that keeps the calls it receives.
class FakePositionRepository implements PositionRepository {
  /// Creates the repository with [positions].
  FakePositionRepository([this.positions = const <Position>[]]);

  final List<Position> positions;
  final List<String> calls = <String>[];
  String? lastTitle;
  int? lastAreaId;

  @override
  Future<List<Position>> getPositions(int? areaId) async {
    calls.add('getPositions');
    lastAreaId = areaId;
    return List<Position>.of(positions);
  }

  @override
  Future<Position> createPosition(String title, int areaId, Money referenceSalary) async {
    calls.add('createPosition');
    lastTitle = title;
    lastAreaId = areaId;
    return Position(
      id: 9,
      title: title,
      areaId: areaId,
      areaName: 'Finanzas',
      referenceSalary: referenceSalary,
      active: true,
    );
  }
}

/// File storage that returns a fixed URL; it can be set to fail like a full disk.
class FakeDocumentFileStorage implements DocumentFileStorage {
  /// Creates the storage.
  FakeDocumentFileStorage({this.fails = false});

  final bool fails;
  DocumentUpload? lastUpload;

  @override
  Future<String> store(DocumentUpload upload) async {
    if (fails) throw Exception('No se pudo guardar el archivo');
    lastUpload = upload;
    return 'file:///data/user/0/flowboard/documents/${upload.fileName}';
  }
}
