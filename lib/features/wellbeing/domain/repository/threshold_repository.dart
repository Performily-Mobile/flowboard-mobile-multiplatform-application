import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';

/// Repository of the thresholds of each space.
abstract class ThresholdRepository {
  /// Thresholds saved for the space [officeId].
  Future<List<MetricThreshold>> getThresholds(int officeId);

  /// Defines or replaces the [ranges] of [metricType] in the space [officeId].
  Future<MetricThreshold> defineThreshold(int officeId, MetricType metricType, List<ThresholdRange> ranges);
}
