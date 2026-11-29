import 'package:flowboard/features/request/domain/valueobject/request_period.dart';
import 'package:flowboard/features/request/domain/valueobject/request_time.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the dates and hours covered by a request.
void main() {
  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('RequestPeriod', () {
    test('creates a period of whole days and counts both ends', () {
      final RequestPeriod period = RequestPeriod(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 3),
      );

      expect(period.days, 3);
      expect(period.hasHours, isFalse);
      expect(period.hours, 0);
      expect(period.isSingleDay, isFalse);
    });

    test('counts one day when it starts and ends the same day', () {
      final RequestPeriod period = RequestPeriod(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 1),
      );

      expect(period.days, 1);
      expect(period.isSingleDay, isTrue);
    });

    test('ignores the time of the day of the dates', () {
      final RequestPeriod period = RequestPeriod(
        startDate: DateTime(2026, 12, 1, 18, 30),
        endDate: DateTime(2026, 12, 2, 8),
      );

      expect(period.startDate, DateTime(2026, 12, 1));
      expect(period.endDate, DateTime(2026, 12, 2));
      expect(period.days, 2);
    });

    test('rejects an end date before the start date', () {
      expect(
        () => RequestPeriod(startDate: DateTime(2026, 12, 5), endDate: DateTime(2026, 12, 4)),
        throwsMessage('La fecha de fin no puede ser anterior a la de inicio.'),
      );
    });

    test('rejects a period with only one of the times', () {
      expect(
        () => RequestPeriod(
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 1),
          startTime: RequestTime(9, 0),
        ),
        throwsMessage('Indica la hora de inicio y la de fin.'),
      );
    });

    test('rejects an hourly period that spans more than one day', () {
      expect(
        () => RequestPeriod(
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 2),
          startTime: RequestTime(9, 0),
          endTime: RequestTime(11, 0),
        ),
        throwsMessage('Un permiso por horas debe empezar y terminar el mismo día.'),
      );
    });

    test('rejects an end time that is not after the start time', () {
      expect(
        () => RequestPeriod(
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 1),
          startTime: RequestTime(11, 0),
          endTime: RequestTime(11, 0),
        ),
        throwsMessage('La hora de fin debe ser posterior a la de inicio.'),
      );
    });

    test('computes the hours of an hourly period and no whole days', () {
      final RequestPeriod period = RequestPeriod(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 1),
        startTime: RequestTime(9, 0),
        endTime: RequestTime(11, 30),
      );

      expect(period.hasHours, isTrue);
      expect(period.hours, 2.5);
      expect(period.days, 0);
    });

    test('isSameDay compares only the calendar day', () {
      expect(RequestPeriod.isSameDay(DateTime(2026, 12, 1, 8), DateTime(2026, 12, 1, 20)), isTrue);
      expect(RequestPeriod.isSameDay(DateTime(2026, 12, 1), DateTime(2026, 12, 2)), isFalse);
    });
  });
}
