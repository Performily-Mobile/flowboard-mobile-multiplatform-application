import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/repository/device_repository.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/device_status.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/device_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_service.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_service.dart';

/// Devices read from and linked through the Flowboard API.
class DeviceRepositoryImpl implements DeviceRepository {
  /// Creates the repository.
  const DeviceRepositoryImpl({required this.deviceService, required this.officeService});

  final DeviceService deviceService;
  final OfficeService officeService;

  @override
  Future<List<Device>> getInventoryDevices() async {
    final List<DeviceDto> dtos =
        await deviceService.getDevices(status: WellbeingEnumMapper.deviceStatusName(DeviceStatus.inInventory));
    return dtos.map(DeviceMapper.toDomain).toList();
  }

  @override
  Future<Device> linkDevice(int officeId, String deviceCode) async {
    return DeviceMapper.toDomain(await officeService.linkDevice(officeId, deviceCode));
  }

  @override
  Future<Device> unlinkDevice(int officeId, String deviceCode) async {
    return DeviceMapper.toDomain(await officeService.unlinkDevice(officeId, deviceCode));
  }
}
