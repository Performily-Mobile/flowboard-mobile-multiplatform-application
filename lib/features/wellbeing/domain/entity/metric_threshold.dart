import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';

/// Ranges configured for one metric of a space.
class MetricThreshold {
  /// Creates the threshold.
  const MetricThreshold({
    required this.id,
    required this.officeId,
    required this.metricType,
    required this.ranges,
  });

  final int id;
  final int officeId;
  final MetricType metricType;
  final List<ThresholdRange> ranges;

  /// Range of [indicator], or null when that level is not used.
  ThresholdRange? rangeOf(HealthIndicator indicator) {
    for (final ThresholdRange range in ranges) {
      if (range.indicator == indicator) return range;
    }
    return null;
  }
}
