import 'package:flowboard/features/benefits/domain/entity/area_assignment_preview.dart';
import 'package:flowboard/features/benefits/domain/entity/assignment_batch.dart';
import 'package:flowboard/features/benefits/domain/entity/benefit_assignment.dart';
import 'package:flowboard/features/benefits/domain/entity/benefit_type.dart';
import 'package:flowboard/features/benefits/domain/entity/employee_benefits.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flowboard/features/benefits/domain/repository/benefit_assignment_repository.dart';
import 'package:flowboard/features/benefits/domain/repository/benefit_type_repository.dart';
import 'package:flowboard/features/benefits/domain/repository/vacation_balance_repository.dart';
import 'package:flowboard/features/benefits/domain/valueobject/adjustment_operation.dart';
import 'package:flowboard/features/benefits/domain/valueobject/assignment_status.dart';
import 'package:flowboard/features/benefits/domain/valueobject/assignment_target.dart';
import 'package:flowboard/features/benefits/domain/valueobject/benefit_unit.dart';
import 'package:flowboard/features/benefits/infrastructure/local/vacation_balance_cache.dart';
import 'package:flowboard/features/benefits/infrastructure/remote/vacation_balance_dto.dart';

/// Benefit type with default data, used as input of the tests.
BenefitType buildBenefitType({
  int id = 1,
  String name = 'Bono de alimentos',
  BenefitUnit unit = BenefitUnit.money,
  bool hasBalance = false,
  bool active = true,
}) {
  return BenefitType(id: id, name: name, description: null, unit: unit, hasBalance: hasBalance, active: active);
}

/// Benefit assignment with default data, valid from December 1, 2026.
BenefitAssignment buildAssignment({
  int id = 1,
  int employeeId = 10,
  AssignmentStatus status = AssignmentStatus.assigned,
  DateTime? startDate,
  DateTime? endDate,
}) {
  return BenefitAssignment(
    id: id,
    benefitTypeId: 1,
    benefitTypeName: 'Bono de alimentos',
    unit: BenefitUnit.money,
    employeeId: employeeId,
    employeeName: 'Ana Torres',
    sourceAreaId: null,
    quantity: 300,
    startDate: startDate ?? DateTime(2026, 12, 1),
    endDate: endDate ?? DateTime(2026, 12, 31),
    status: status,
    delivery: null,
  );
}

/// Vacation balance with default data, used as input of the tests.
VacationBalance buildVacationBalance({int employeeId = 10, double accruedDays = 15, double usedDays = 5}) {
  return VacationBalance(
    employeeId: employeeId,
    employeeName: 'Ana Torres',
    areaName: 'Finanzas',
    accruedDays: accruedDays,
    usedDays: usedDays,
    availableDays: accruedDays - usedDays,
    lastAccrualDate: DateTime(2026, 11, 1),
    movements: const <VacationMovement>[],
  );
}

/// Vacation balance as the API returns it, without movements.
VacationBalanceDto buildVacationBalanceDto({int employeeId = 10, double availableDays = 10}) {
  return VacationBalanceDto(
    employeeId: employeeId,
    employeeName: 'Ana Torres',
    areaName: 'Finanzas',
    accruedDays: 15,
    usedDays: 15 - availableDays,
    availableDays: availableDays,
    lastAccrualDate: '2026-11-01',
    movements: const <VacationMovementDto>[],
  );
}

/// Benefit type repository that keeps the calls it receives instead of calling the API.
class FakeBenefitTypeRepository implements BenefitTypeRepository {
  /// Names of the operations called, in order.
  final List<String> calls = <String>[];

  /// Types returned by [getBenefitTypes].
  List<BenefitType> types = <BenefitType>[];

  String? lastName;
  String? lastDescription;
  BenefitUnit? lastUnit;
  bool? lastHasBalance;
  int? lastBenefitTypeId;

  @override
  Future<List<BenefitType>> getBenefitTypes({required bool activeOnly}) async {
    calls.add('getBenefitTypes');
    return <BenefitType>[...types];
  }

  @override
  Future<BenefitType> createBenefitType(String name, String? description, BenefitUnit unit, bool hasBalance) async {
    calls.add('createBenefitType');
    lastName = name;
    lastDescription = description;
    lastUnit = unit;
    lastHasBalance = hasBalance;
    return buildBenefitType(id: 99, name: name, unit: unit, hasBalance: hasBalance);
  }

  @override
  Future<BenefitType> activate(int benefitTypeId) async {
    calls.add('activate');
    lastBenefitTypeId = benefitTypeId;
    return buildBenefitType(id: benefitTypeId, active: true);
  }

  @override
  Future<BenefitType> deactivate(int benefitTypeId) async {
    calls.add('deactivate');
    lastBenefitTypeId = benefitTypeId;
    return buildBenefitType(id: benefitTypeId, active: false);
  }
}

/// Benefit assignment repository that keeps the calls it receives instead of calling the API.
class FakeBenefitAssignmentRepository implements BenefitAssignmentRepository {
  /// Names of the operations called, in order.
  final List<String> calls = <String>[];

  int? lastEmployeeId;
  int? lastBenefitTypeId;
  int? lastAreaId;
  AssignmentTarget? lastTarget;
  double? lastQuantity;
  int? lastAssignmentId;
  DateTime? lastDeliveredOn;
  int? lastRegisteredById;
  String? lastNotes;

  @override
  Future<List<BenefitAssignment>> getAssignments(AssignmentStatus? status) async {
    calls.add('getAssignments');
    return <BenefitAssignment>[];
  }

  @override
  Future<EmployeeBenefits> getEmployeeBenefits(int employeeId) async {
    calls.add('getEmployeeBenefits');
    lastEmployeeId = employeeId;
    return EmployeeBenefits(
      employeeId: employeeId,
      current: <BenefitAssignment>[buildAssignment(employeeId: employeeId)],
      delivered: const <BenefitAssignment>[],
    );
  }

  @override
  Future<AreaAssignmentPreview> previewAreaAssignment(
    int benefitTypeId,
    int areaId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    calls.add('previewAreaAssignment');
    lastBenefitTypeId = benefitTypeId;
    lastAreaId = areaId;
    return AreaAssignmentPreview(areaId: areaId, activeEmployees: 8, alreadyAssigned: 2, toAssign: 6);
  }

  @override
  Future<AssignmentBatch> assign(
    int benefitTypeId,
    AssignmentTarget target,
    double quantity,
    DateTime startDate,
    DateTime endDate,
  ) async {
    calls.add('assign');
    lastBenefitTypeId = benefitTypeId;
    lastTarget = target;
    lastQuantity = quantity;
    final int? areaId = target is AreaTarget ? target.areaId : null;
    return AssignmentBatch(
      areaId: areaId,
      assignedCount: areaId == null ? 1 : 6,
      skippedCount: areaId == null ? 0 : 2,
      assignments: const <BenefitAssignment>[],
    );
  }

  @override
  Future<BenefitAssignment> registerDelivery(
    int assignmentId,
    DateTime deliveredOn,
    int registeredById,
    String? notes,
  ) async {
    calls.add('registerDelivery');
    lastAssignmentId = assignmentId;
    lastDeliveredOn = deliveredOn;
    lastRegisteredById = registeredById;
    lastNotes = notes;
    return buildAssignment(id: assignmentId, status: AssignmentStatus.delivered);
  }
}

/// Vacation balance repository that keeps the calls it receives instead of calling the API.
class FakeVacationBalanceRepository implements VacationBalanceRepository {
  /// Names of the operations called, in order.
  final List<String> calls = <String>[];

  int? lastEmployeeId;
  AdjustmentOperation? lastOperation;
  double? lastDays;
  String? lastReason;
  int? lastAuthorId;

  @override
  Future<SyncedVacationBalance> getMyBalance(int employeeId) async {
    calls.add('getMyBalance');
    lastEmployeeId = employeeId;
    return SyncedVacationBalance(
      balance: buildVacationBalance(employeeId: employeeId),
      syncedAt: DateTime(2026, 11, 29, 8, 10),
      fromCache: false,
    );
  }

  @override
  Future<List<VacationBalance>> getBalances({int? areaId}) async {
    calls.add('getBalances');
    return <VacationBalance>[];
  }

  @override
  Future<VacationBalance> getBalance(int employeeId) async {
    calls.add('getBalance');
    lastEmployeeId = employeeId;
    return buildVacationBalance(employeeId: employeeId);
  }

  @override
  Future<VacationBalance> adjust(
    int employeeId,
    AdjustmentOperation operation,
    double days,
    String reason,
    int authorId,
  ) async {
    calls.add('adjust');
    lastEmployeeId = employeeId;
    lastOperation = operation;
    lastDays = days;
    lastReason = reason;
    lastAuthorId = authorId;
    return buildVacationBalance(employeeId: employeeId);
  }
}

/// Offline copy of the vacation balances kept in memory instead of files of the device.
class InMemoryVacationBalanceCache implements VacationBalanceCache {
  /// Saved copies by employee.
  final Map<int, CachedVacationBalance> saved = <int, CachedVacationBalance>{};

  @override
  Future<void> save(int employeeId, VacationBalanceDto balance, DateTime syncedAt) async {
    saved[employeeId] = CachedVacationBalance(balance: balance, syncedAt: syncedAt);
  }

  @override
  Future<CachedVacationBalance?> load(int employeeId) async => saved[employeeId];
}
