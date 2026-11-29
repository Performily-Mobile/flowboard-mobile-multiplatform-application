import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the status of a request along its approval flow.
void main() {
  group('RequestStatus', () {
    test('approved, rejected and cancelled are final statuses', () {
      expect(RequestStatus.approved.isFinal, isTrue);
      expect(RequestStatus.rejected.isFinal, isTrue);
      expect(RequestStatus.cancelled.isFinal, isTrue);
    });

    test('in progress and under review are not final statuses', () {
      expect(RequestStatus.inProgress.isFinal, isFalse);
      expect(RequestStatus.underReview.isFinal, isFalse);
    });
  });
}
