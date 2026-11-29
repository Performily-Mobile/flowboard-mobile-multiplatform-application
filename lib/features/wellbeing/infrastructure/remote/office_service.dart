import 'package:flowboard/core/network/api_client.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/create_office_request_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/metric_threshold_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_status_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/reading_history_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/threshold_range_dto.dart';

/// Endpoints of offices of the Wellbeing bounded context.
class OfficeService {
  /// Creates the service.
  const OfficeService({required this.client});

  final ApiClient client;

  /// GET offices.
  Future<List<OfficeStatusDto>> getOffices() async {
    final List<dynamic> json = await client.get('offices') as List<dynamic>;
    return json.map((dynamic item) => OfficeStatusDto.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// POST offices.
  Future<OfficeDto> createOffice(CreateOfficeRequestDto request) async {
    return OfficeDto.fromJson(await client.post('offices', body: request.toJson()) as Map<String, dynamic>);
  }

  /// GET offices/{officeId}/status.
  Future<OfficeStatusDto> getOfficeStatus(int officeId) async {
    return OfficeStatusDto.fromJson(await client.get('offices/$officeId/status') as Map<String, dynamic>);
  }

  /// POST offices/{officeId}/devices.
  Future<DeviceDto> linkDevice(int officeId, String deviceCode) async {
    final dynamic json = await client.post('offices/$officeId/devices', body: <String, dynamic>{'deviceCode': deviceCode});
    return DeviceDto.fromJson(json as Map<String, dynamic>);
  }

  /// DELETE offices/{officeId}/devices/{deviceCode}.
  Future<DeviceDto> unlinkDevice(int officeId, String deviceCode) async {
    final dynamic json = await client.delete('offices/$officeId/devices/${Uri.encodeComponent(deviceCode)}');
    return DeviceDto.fromJson(json as Map<String, dynamic>);
  }

  /// GET offices/{officeId}/thresholds.
  Future<List<MetricThresholdDto>> getThresholds(int officeId) async {
    final List<dynamic> json = await client.get('offices/$officeId/thresholds') as List<dynamic>;
    return json.map((dynamic item) => MetricThresholdDto.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// PUT offices/{officeId}/thresholds/{metricType}.
  Future<MetricThresholdDto> defineThreshold(int officeId, String metricType, List<ThresholdRangeDto> ranges) async {
    final dynamic json = await client.put(
      'offices/$officeId/thresholds/$metricType',
      body: <String, dynamic>{'ranges': ranges.map((ThresholdRangeDto range) => range.toJson()).toList()},
    );
    return MetricThresholdDto.fromJson(json as Map<String, dynamic>);
  }

  /// GET offices/{officeId}/readings with the metric and the dates as yyyy-MM-dd.
  Future<ReadingHistoryDto> getReadingHistory(int officeId, String metricType, String from, String to) async {
    final dynamic json = await client.get(
      'offices/$officeId/readings',
      query: <String, dynamic>{'metricType': metricType, 'from': from, 'to': to},
    );
    return ReadingHistoryDto.fromJson(json as Map<String, dynamic>);
  }
}
