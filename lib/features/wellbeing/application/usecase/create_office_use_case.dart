import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/domain/repository/office_repository.dart';

/// Registers a workspace.
class CreateOfficeUseCase {
  /// Creates the use case.
  const CreateOfficeUseCase({required this.repository});

  final OfficeRepository repository;

  /// Creates the space with trimmed values; empty optional values are sent as null.
  Future<Office> execute({
    required String name,
    String? area,
    required String address,
    required String floor,
    String? reference,
  }) {
    return repository.createOffice(
      name: name.trim(),
      area: _optional(area),
      address: address.trim(),
      floor: floor.trim(),
      reference: _optional(reference),
    );
  }

  static String? _optional(String? value) {
    final String? trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
