import 'dart:convert';

import 'package:flowboard/core/network/api_client.dart';
import 'package:flowboard/core/network/api_exception.dart';
import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/benefits/domain/entity/vacation_balance.dart';
import 'package:flowboard/features/benefits/infrastructure/local/vacation_balance_cache.dart';
import 'package:flowboard/features/benefits/infrastructure/remote/vacation_balance_service.dart';
import 'package:flowboard/features/benefits/infrastructure/repository/vacation_balance_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../support/benefits_fakes.dart';

/// Tests of the offline copy of the own vacation balance (US41).
///
/// The real [ApiClient] answers through a [MockClient], so the rule that tells a lack of connection
/// from an answer of the server is checked as the app applies it.
void main() {
  final DateTime savedAt = DateTime(2026, 11, 28, 8, 10);

  late InMemoryVacationBalanceCache cache;
  late List<Uri> requested;

  setUp(() {
    cache = InMemoryVacationBalanceCache();
    requested = <Uri>[];
  });

  /// Repository whose API answers with [answer].
  VacationBalanceRepositoryImpl repositoryAnswering(Future<http.Response> Function() answer) {
    final MockClient client = MockClient((http.Request request) {
      requested.add(request.url);
      return answer();
    });
    return VacationBalanceRepositoryImpl(
      service: VacationBalanceService(client: ApiClient(client: client)),
      cache: cache,
    );
  }

  /// Repository whose API cannot be reached.
  VacationBalanceRepositoryImpl repositoryWithoutConnection() =>
      repositoryAnswering(() async => throw http.ClientException('Network is unreachable'));

  /// Repository whose API answers [status] with the JSON [body].
  VacationBalanceRepositoryImpl repositoryFailingWith(int status, [Map<String, dynamic>? body]) =>
      repositoryAnswering(() async => http.Response(body == null ? '' : jsonEncode(body), status));

  Future<void> saveCopy({double availableDays = 7}) =>
      cache.save(10, buildVacationBalanceDto(availableDays: availableDays), savedAt);

  Matcher throwsServerError(int status) =>
      throwsA(isA<ApiException>().having((ApiException e) => e.statusCode, 'statusCode', status));

  group('with connection', () {
    test('returns the fresh balance of the employee and saves it with the Lima time', () async {
      final VacationBalanceRepositoryImpl repository = repositoryAnswering(
        () async => http.Response(jsonEncode(buildVacationBalanceDto(availableDays: 12).toJson()), 200),
      );
      final DateTime before = BusinessClock.now();

      final SyncedVacationBalance synced = await repository.getMyBalance(10);

      final DateTime after = BusinessClock.now();
      expect(requested.single.path, endsWith('vacation-balances/me'));
      expect(requested.single.queryParameters['employeeId'], '10');
      expect(synced.fromCache, isFalse);
      expect(synced.balance.availableDays, 12);
      expect(synced.syncedAt.isBefore(before), isFalse);
      expect(synced.syncedAt.isAfter(after), isFalse);

      final CachedVacationBalance? copy = cache.saved[10];
      expect(copy?.balance.availableDays, 12);
      expect(copy?.syncedAt, synced.syncedAt);
    });
  });

  group('without connection', () {
    test('returns the saved copy with the time it was synced', () async {
      await saveCopy(availableDays: 7);

      final SyncedVacationBalance synced = await repositoryWithoutConnection().getMyBalance(10);

      expect(synced.fromCache, isTrue);
      expect(synced.balance.availableDays, 7);
      expect(synced.syncedAt, savedAt);
    });

    test('reports the failure when there is no saved copy', () {
      expect(
        repositoryWithoutConnection().getMyBalance(10),
        throwsA(isA<ApiException>()
            .having((ApiException e) => e.statusCode, 'statusCode', isNull)
            .having((ApiException e) => e.code, 'code', isNull)),
      );
    });

    test('does not show the copy of another employee', () async {
      await saveCopy();

      expect(repositoryWithoutConnection().getMyBalance(11), throwsA(isA<ApiException>()));
    });
  });

  group('when the server answers with an error', () {
    test('reports a 500 without a code instead of showing the saved copy', () async {
      await saveCopy();

      await expectLater(
        repositoryFailingWith(500, <String, dynamic>{'message': 'Internal error'}).getMyBalance(10),
        throwsServerError(500),
      );
    });

    test('reports a 500 with an empty message instead of showing the saved copy', () async {
      await saveCopy();

      await expectLater(
        repositoryFailingWith(500, <String, dynamic>{'message': ''}).getMyBalance(10),
        throwsServerError(500),
      );
    });

    test('reports an answer without a body, such as a 502 of a proxy', () async {
      await saveCopy();

      await expectLater(repositoryFailingWith(502).getMyBalance(10), throwsServerError(502));
    });

    test('reports a 4xx of the backend with its code', () async {
      await saveCopy();

      await expectLater(
        repositoryFailingWith(404, <String, dynamic>{'code': 'EMPLOYEE_NOT_FOUND', 'message': 'Not found'})
            .getMyBalance(10),
        throwsA(isA<ApiException>()
            .having((ApiException e) => e.statusCode, 'statusCode', 404)
            .having((ApiException e) => e.code, 'code', 'EMPLOYEE_NOT_FOUND')),
      );
    });

    test('keeps the saved copy untouched after a failed answer', () async {
      await saveCopy(availableDays: 7);

      await expectLater(repositoryFailingWith(500).getMyBalance(10), throwsServerError(500));

      expect(cache.saved[10]?.balance.availableDays, 7);
      expect(cache.saved[10]?.syncedAt, savedAt);
    });
  });
}
