import 'package:flowboard/features/request/domain/valueobject/request_time.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the time of the day used by the hourly requests.
void main() {
  group('RequestTime', () {
    test('creates a valid time and counts the minutes since midnight', () {
      final RequestTime time = RequestTime(8, 30);

      expect(time.inMinutes, 510);
    });

    test('rejects an hour out of range', () {
      expect(() => RequestTime(24, 0), throwsArgumentError);
      expect(() => RequestTime(-1, 0), throwsArgumentError);
    });

    test('rejects a minute out of range', () {
      expect(() => RequestTime(10, 60), throwsArgumentError);
    });

    test('tryParse reads "HH:mm" and "HH:mm:ss" texts', () {
      expect(RequestTime.tryParse('08:30'), RequestTime(8, 30));
      expect(RequestTime.tryParse('17:45:00'), RequestTime(17, 45));
      expect(RequestTime.tryParse(' 9:05 '), RequestTime(9, 5));
    });

    test('tryParse returns null for invalid texts', () {
      expect(RequestTime.tryParse(null), isNull);
      expect(RequestTime.tryParse('8h30'), isNull);
      expect(RequestTime.tryParse('25:00'), isNull);
      expect(RequestTime.tryParse('10:75'), isNull);
    });

    test('format pads the hour and the minute with zeros', () {
      expect(RequestTime(7, 5).format(), '07:05');
    });

    test('compares two times', () {
      expect(RequestTime(11, 0).isAfter(RequestTime(9, 30)), isTrue);
      expect(RequestTime(9, 30).isAfter(RequestTime(9, 30)), isFalse);
      expect(RequestTime(9, 0).compareTo(RequestTime(10, 0)), lessThan(0));
    });
  });
}
