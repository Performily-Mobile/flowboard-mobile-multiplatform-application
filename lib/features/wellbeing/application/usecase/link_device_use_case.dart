import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/repository/device_repository.dart';

/// Links a device of the inventory to a space.
class LinkDeviceUseCase {
  /// Creates the use case.
  const LinkDeviceUseCase({required this.repository});

  final DeviceRepository repository;

  /// Links the device [deviceCode] to the space [officeId].
  ///
  /// @throws ArgumentError when the code is empty
  Future<Device> execute(int officeId, String deviceCode) {
    final String code = deviceCode.trim().toUpperCase();
    if (code.isEmpty) throw ArgumentError('Ingresa el código del dispositivo.');
    return repository.linkDevice(officeId, code);
  }
}
