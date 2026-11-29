import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Average of one day of the history.
class DailyAverage {
  /// Creates the average.
  const DailyAverage({required this.date, required this.average, this.indicator});

  final DateTime date;
  final double average;
  final HealthIndicator? indicator;
}

/// History of a metric in a date range, with its summary.
///
/// [daysAboveAcceptable] counts the days whose average was poor or hazardous.
class ReadingHistory {
  /// Creates the history.
  const ReadingHistory({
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

  /// Three days or more above the acceptable level are a persistent problem.
  static const int persistentDays = 3;

  final int officeId;
  final MetricType metricType;
  final DateTime from;
  final DateTime to;
  final double? minimum;
  final double? maximum;
  final double? average;
  final int daysAboveAcceptable;
  final List<DailyAverage> dailyAverages;
  final int readingsCount;
  final String? message;

  /// True when the period has no readings.
  bool get isEmpty => readingsCount == 0;

  /// True when the metric stayed above the acceptable level for [persistentDays] days or more.
  bool get isPersistentProblem => daysAboveAcceptable >= persistentDays;
}
