import 'package:flowboard/features/wellbeing/infrastructure/remote/device_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/metric_status_dto.dart';

/// Space with its status as returned by GET offices and GET offices/{id}/status.
class OfficeStatusDto {
  /// Creates the DTO.
  const OfficeStatusDto({
    required this.id,
    required this.name,
    this.area,
    required this.address,
    required this.floor,
    this.reference,
    required this.active,
    required this.upToDate,
    this.overallIndicator,
    this.lastReadingAt,
    required this.metrics,
    required this.devices,
  });

  /// Reads the DTO from its JSON.
  factory OfficeStatusDto.fromJson(Map<String, dynamic> json) {
    return OfficeStatusDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      area: json['area'] as String?,
      address: json['address'] as String? ?? '',
      floor: json['floor'] as String? ?? '',
      reference: json['reference'] as String?,
      active: json['active'] as bool? ?? true,
      upToDate: json['upToDate'] as bool? ?? false,
      overallIndicator: json['overallIndicator'] as String?,
      lastReadingAt: json['lastReadingAt'] as String?,
      metrics: (json['metrics'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic item) => MetricStatusDto.fromJson(item as Map<String, dynamic>))
          .toList(),
      devices: (json['devices'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic item) => DeviceDto.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final String name;
  final String? area;
  final String address;
  final String floor;
  final String? reference;
  final bool active;
  final bool upToDate;
  final String? overallIndicator;
  final String? lastReadingAt;
  final List<MetricStatusDto> metrics;
  final List<DeviceDto> devices;
}
