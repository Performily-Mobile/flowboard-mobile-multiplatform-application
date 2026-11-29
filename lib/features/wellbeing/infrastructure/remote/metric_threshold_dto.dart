import 'package:flowboard/features/wellbeing/infrastructure/remote/threshold_range_dto.dart';

/// Thresholds of one metric as returned by the API.
class MetricThresholdDto {
  /// Creates the DTO.
  const MetricThresholdDto({
    required this.id,
    required this.officeId,
    required this.metricType,
    this.unit,
    required this.ranges,
  });

  /// Reads the DTO from its JSON.
  factory MetricThresholdDto.fromJson(Map<String, dynamic> json) {
    return MetricThresholdDto(
      id: (json['id'] as num).toInt(),
      officeId: (json['officeId'] as num).toInt(),
      metricType: json['metricType'] as String,
      unit: json['unit'] as String?,
      ranges: (json['ranges'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic item) => ThresholdRangeDto.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final int officeId;
  final String metricType;
  final String? unit;
  final List<ThresholdRangeDto> ranges;
}
