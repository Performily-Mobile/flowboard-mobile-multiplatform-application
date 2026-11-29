import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Current condition of one metric of a space.
///
/// When the last reading is older than the validity window, [upToDate] is false and [indicator]
/// is null: the information is outdated and no indicator is computed.
class MetricStatus {
  /// Creates the status.
  const MetricStatus({
    required this.metricType,
    this.lastValue,
    this.lastRecordedAt,
    required this.upToDate,
    this.indicator,
    this.optimalMin,
    this.optimalMax,
  });

  final MetricType metricType;
  final double? lastValue;
  final DateTime? lastRecordedAt;
  final bool upToDate;
  final HealthIndicator? indicator;
  final double? optimalMin;
  final double? optimalMax;

  /// True when the metric has at least one reading.
  bool get hasReadings => lastValue != null;

  /// True when the optimal range is configured.
  bool get hasOptimalRange => optimalMin != null && optimalMax != null;
}
