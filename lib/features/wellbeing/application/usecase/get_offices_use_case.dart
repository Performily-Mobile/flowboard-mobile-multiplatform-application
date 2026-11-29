import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/domain/repository/office_repository.dart';

/// Lists the spaces with their overall indicator, sorted by name.
class GetOfficesUseCase {
  /// Creates the use case.
  const GetOfficesUseCase({required this.repository});

  final OfficeRepository repository;

  /// Spaces sorted by name.
  Future<List<OfficeStatus>> execute() async {
    final List<OfficeStatus> offices = await repository.getOffices();
    return List<OfficeStatus>.of(offices)
      ..sort((OfficeStatus a, OfficeStatus b) => a.office.name.toLowerCase().compareTo(b.office.name.toLowerCase()));
  }
}
