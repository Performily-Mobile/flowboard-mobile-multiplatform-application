import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/domain/repository/office_repository.dart';

/// Reads the environmental indicators of one space.
class GetOfficeStatusUseCase {
  /// Creates the use case.
  const GetOfficeStatusUseCase({required this.repository});

  final OfficeRepository repository;

  /// Status of the space [officeId].
  Future<OfficeStatus> execute(int officeId) => repository.getOfficeStatus(officeId);
}
