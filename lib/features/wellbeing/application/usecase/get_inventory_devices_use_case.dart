import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/repository/device_repository.dart';

/// Lists the devices of the inventory that can be linked, sorted by code.
class GetInventoryDevicesUseCase {
  /// Creates the use case.
  const GetInventoryDevicesUseCase({required this.repository});

  final DeviceRepository repository;

  /// Devices in the inventory sorted by code.
  Future<List<Device>> execute() async {
    final List<Device> devices = await repository.getInventoryDevices();
    return List<Device>.of(devices)..sort((Device a, Device b) => a.code.compareTo(b.code));
  }
}
