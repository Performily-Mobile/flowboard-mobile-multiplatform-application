import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/repository/device_repository.dart';

/// Unlinks a device from a space; the device goes back to the inventory.
class UnlinkDeviceUseCase {
  /// Creates the use case.
  const UnlinkDeviceUseCase({required this.repository});

  final DeviceRepository repository;

  /// Unlinks the device [deviceCode] from the space [officeId].
  Future<Device> execute(int officeId, String deviceCode) => repository.unlinkDevice(officeId, deviceCode);
}
