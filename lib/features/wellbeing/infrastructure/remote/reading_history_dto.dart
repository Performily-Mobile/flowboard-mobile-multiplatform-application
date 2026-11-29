/// Average of one day as returned by the API.
class DailyAverageDto {
  /// Creates the DTO.
  const DailyAverageDto({required this.date, required this.average, this.indicator});

  /// Reads the DTO from its JSON.
  factory DailyAverageDto.fromJson(Map<String, dynamic> json) {
    return DailyAverageDto(
      date: json['date'] as String,
      average: (json['average'] as num).toDouble(),
      indicator: json['indicator'] as String?,
    );
  }

  final String date;
  final double average;
  final String? indicator;
}

/// History of a metric as returned by GET offices/{id}/readings (ReadingHistoryResource).
///
/// Only the number of readings is kept: the screen shows the daily averages, not each reading.
class ReadingHistoryDto {
  /// Creates the DTO.
  const ReadingHistoryDto({
    required this.officeId,
    required this.metricType,
    required this.from,
    required this.to,
    this.minimum,
    this.maximum,
    this.average,
    required this.daysAboveAcceptable,
    required this.dailyAverages,
    required this.readingsCount,
    this.message,
  });

  /// Reads the DTO from its JSON.
  factory ReadingHistoryDto.fromJson(Map<String, dynamic> json) {
    return ReadingHistoryDto(
      officeId: (json['officeId'] as num).toInt(),
      metricType: json['metricType'] as String,
      from: json['from'] as String,
      to: json['to'] as String,
      minimum: (json['minimum'] as num?)?.toDouble(),
      maximum: (json['maximum'] as num?)?.toDouble(),
      average: (json['average'] as num?)?.toDouble(),
      daysAboveAcceptable: (json['daysAboveAcceptable'] as num?)?.toInt() ?? 0,
      dailyAverages: (json['dailyAverages'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic item) => DailyAverageDto.fromJson(item as Map<String, dynamic>))
          .toList(),
      readingsCount: (json['readings'] as List<dynamic>? ?? const <dynamic>[]).length,
      message: json['message'] as String?,
    );
  }

  final int officeId;
  final String metricType;
  final String from;
  final String to;
  final double? minimum;
  final double? maximum;
  final double? average;
  final int daysAboveAcceptable;
  final List<DailyAverageDto> dailyAverages;
  final int readingsCount;
  final String? message;
}
