import 'package:flowboard/features/request/domain/valueobject/approver_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flowboard/features/request/infrastructure/mapper/request_enum_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the conversion between the domain enums and the names used by the API.
void main() {
  group('RequestEnumMapper', () {
    test('toApi writes the enum in UPPER_SNAKE_CASE', () {
      expect(RequestEnumMapper.toApi(RequestStatus.inProgress), 'IN_PROGRESS');
      expect(RequestEnumMapper.toApi(RequestStatus.underReview), 'UNDER_REVIEW');
      expect(RequestEnumMapper.toApi(RequestStatus.approved), 'APPROVED');
      expect(RequestEnumMapper.toApi(ApproverType.hrStaff), 'HR_STAFF');
    });

    test('fromApi reads the name sent by the API', () {
      expect(
        RequestEnumMapper.fromApi(RequestStatus.values, 'UNDER_REVIEW', RequestStatus.inProgress),
        RequestStatus.underReview,
      );
      expect(
        RequestEnumMapper.fromApi(ApproverType.values, 'DIRECT_MANAGER', ApproverType.hrStaff),
        ApproverType.directManager,
      );
    });

    test('fromApi returns the fallback for an unknown or missing name', () {
      expect(RequestEnumMapper.fromApi(RequestStatus.values, 'ARCHIVED', RequestStatus.inProgress),
          RequestStatus.inProgress);
      expect(RequestEnumMapper.fromApi(RequestStatus.values, null, RequestStatus.inProgress),
          RequestStatus.inProgress);
    });
  });
}
