import 'package:flowboard/features/wellbeing/domain/entity/device.dart';

/// Repository of the measuring devices.
abstract class DeviceRepository {
  /// Devices available in the inventory.
  Future<List<Device>> getInventoryDevices();

  /// Links the device [deviceCode] to the space [officeId].
  Future<Device> linkDevice(int officeId, String deviceCode);

  /// Unlinks the device [deviceCode] from the space [officeId]; it goes back to the inventory.
  Future<Device> unlinkDevice(int officeId, String deviceCode);
}
