import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';

/// Repository of the workspaces and their environmental status.
abstract class OfficeRepository {
  /// Every space with its status.
  Future<List<OfficeStatus>> getOffices();

  /// Status of the space [officeId].
  Future<OfficeStatus> getOfficeStatus(int officeId);

  /// Registers a space and returns it.
  Future<Office> createOffice({
    required String name,
    String? area,
    required String address,
    required String floor,
    String? reference,
  });
}
