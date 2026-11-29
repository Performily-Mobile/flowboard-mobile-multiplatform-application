import 'package:flowboard/core/network/api_client.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_dto.dart';

/// Endpoints of the device inventory.
class DeviceService {
  /// Creates the service.
  const DeviceService({required this.client});

  final ApiClient client;

  /// GET devices, filtered by [status] when given.
  Future<List<DeviceDto>> getDevices({String? status}) async {
    final List<dynamic> json = await client.get('devices', query: <String, dynamic>{'status': status}) as List<dynamic>;
    return json.map((dynamic item) => DeviceDto.fromJson(item as Map<String, dynamic>)).toList();
  }
}
