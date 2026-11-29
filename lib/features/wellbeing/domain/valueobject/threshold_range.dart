import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';

/// Range of values that belongs to an [indicator].
///
/// It includes the minimum and excludes the maximum, [min, max), so two contiguous ranges share
/// their edge (0-600 and 600-1000).
class ThresholdRange {
  /// Creates the range.
  const ThresholdRange({required this.indicator, required this.minValue, required this.maxValue});

  final HealthIndicator indicator;
  final double minValue;
  final double maxValue;

  /// True when this range and [other] share at least one value.
  bool overlaps(ThresholdRange other) => minValue < other.maxValue && other.minValue < maxValue;
}
