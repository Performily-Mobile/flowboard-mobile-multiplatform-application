import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/domain/repository/office_repository.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/office_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_service.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_status_dto.dart';

/// Spaces read from and written to the Flowboard API.
class OfficeRepositoryImpl implements OfficeRepository {
  /// Creates the repository.
  const OfficeRepositoryImpl({required this.service});

  final OfficeService service;

  @override
  Future<List<OfficeStatus>> getOffices() async {
    final List<OfficeStatusDto> dtos = await service.getOffices();
    return dtos.map(OfficeMapper.toStatus).toList();
  }

  @override
  Future<OfficeStatus> getOfficeStatus(int officeId) async {
    return OfficeMapper.toStatus(await service.getOfficeStatus(officeId));
  }

  @override
  Future<Office> createOffice({
    required String name,
    String? area,
    required String address,
    required String floor,
    String? reference,
  }) async {
    final OfficeDto dto = await service.createOffice(OfficeMapper.toCreateRequest(
      name: name,
      area: area,
      address: address,
      floor: floor,
      reference: reference,
    ));
    return OfficeMapper.toDomain(dto);
  }
}
