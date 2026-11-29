import 'package:flowboard/core/network/api_exception.dart';
import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flowboard/features/benefits/domain/repository/vacation_balance_repository.dart';
import 'package:flowboard/features/benefits/domain/valueobject/adjustment_operation.dart';
import 'package:flowboard/features/benefits/infrastructure/local/vacation_balance_cache.dart';
import 'package:flowboard/features/benefits/infrastructure/mapper/vacation_balance_mapper.dart';
import 'package:flowboard/features/benefits/infrastructure/remote/vacation_balance_dto.dart';
import 'package:flowboard/features/benefits/infrastructure/remote/vacation_balance_service.dart';

/// Vacation balances read from the Flowboard API, with an offline copy of the own balance.
class VacationBalanceRepositoryImpl implements VacationBalanceRepository {
  /// Creates the repository.
  const VacationBalanceRepositoryImpl({required this.service, required this.cache});

  final VacationBalanceService service;
  final VacationBalanceCache cache;

  /// Loads the balance of the signed-in employee.
  ///
  /// The local copy is saved only when the answer could be mapped. When the server cannot be
  /// reached (no connection or timeout) the last saved copy is returned; any answer of the server,
  /// such as a 4xx or a 500, is rethrown so it is never hidden behind old data.
  @override
  Future<SyncedVacationBalance> getMyBalance(int employeeId) async {
    final VacationBalanceDto dto;
    try {
      dto = await service.getMyBalance(employeeId);
    } catch (error) {
      final CachedVacationBalance? cached = _isConnectionProblem(error) ? await cache.load(employeeId) : null;
      if (cached == null) rethrow;
      return SyncedVacationBalance(
        balance: VacationBalanceMapper.toDomain(cached.balance),
        syncedAt: cached.syncedAt,
        fromCache: true,
      );
    }
    // Sync time in Lima, like the rest of the dates of the app.
    final DateTime now = BusinessClock.now();
    final VacationBalance balance = VacationBalanceMapper.toDomain(dto);
    try {
      await cache.save(employeeId, dto, now);
    } catch (_) {
      // The copy is a convenience; failing to save it must not hide the fresh balance.
    }
    return SyncedVacationBalance(balance: balance, syncedAt: now, fromCache: false);
  }

  @override
  Future<List<VacationBalance>> getBalances({int? areaId}) async {
    final List<VacationBalanceDto> dtos = await service.getBalances(areaId: areaId);
    return dtos.map(VacationBalanceMapper.toDomain).toList();
  }

  @override
  Future<VacationBalance> getBalance(int employeeId) async {
    return VacationBalanceMapper.toDomain(await service.getBalance(employeeId));
  }

  @override
  Future<VacationBalance> adjust(
    int employeeId,
    AdjustmentOperation operation,
    double days,
    String reason,
    int authorId,
  ) async {
    final AdjustVacationBalanceRequestDto request =
        VacationBalanceMapper.toAdjustRequest(operation, days, reason, authorId);
    return VacationBalanceMapper.toDomain(await service.adjust(employeeId, request));
  }

  /// Tells whether [error] is a connectivity problem.
  ///
  /// Same rule as the other bounded contexts: only a failure without an HTTP status and without a
  /// backend code means the server could not be reached. Any answer of the server carries its
  /// status, even when its body has no code or message.
  bool _isConnectionProblem(Object error) {
    return error is ApiException && error.statusCode == null && error.code == null;
  }
}
