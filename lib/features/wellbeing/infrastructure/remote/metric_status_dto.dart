/// Status of one metric of a space as returned by the API.
class MetricStatusDto {
  /// Creates the DTO.
  const MetricStatusDto({
    required this.metricType,
    this.unit,
    this.lastValue,
    this.lastRecordedAt,
    required this.upToDate,
    this.indicator,
    this.optimalMin,
    this.optimalMax,
  });

  /// Reads the DTO from its JSON.
  factory MetricStatusDto.fromJson(Map<String, dynamic> json) {
    return MetricStatusDto(
      metricType: json['metricType'] as String,
      unit: json['unit'] as String?,
      lastValue: (json['lastValue'] as num?)?.toDouble(),
      lastRecordedAt: json['lastRecordedAt'] as String?,
      upToDate: json['upToDate'] as bool? ?? false,
      indicator: json['indicator'] as String?,
      optimalMin: (json['optimalMin'] as num?)?.toDouble(),
      optimalMax: (json['optimalMax'] as num?)?.toDouble(),
    );
  }

  final String metricType;
  final String? unit;
  final double? lastValue;
  final String? lastRecordedAt;
  final bool upToDate;
  final String? indicator;
  final double? optimalMin;
  final double? optimalMax;
}
