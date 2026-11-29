/// Range of one indicator as sent to and returned by the API.
class ThresholdRangeDto {
  /// Creates the DTO.
  const ThresholdRangeDto({required this.indicator, required this.minValue, required this.maxValue});

  /// Reads the DTO from its JSON.
  factory ThresholdRangeDto.fromJson(Map<String, dynamic> json) {
    return ThresholdRangeDto(
      indicator: json['indicator'] as String,
      minValue: (json['minValue'] as num).toDouble(),
      maxValue: (json['maxValue'] as num).toDouble(),
    );
  }

  final String indicator;
  final double minValue;
  final double maxValue;

  /// JSON of the range.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'indicator': indicator,
        'minValue': minValue,
        'maxValue': maxValue,
      };
}
