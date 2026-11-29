import 'package:flowboard/features/wellbeing/domain/service/threshold_ranges_validator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';

/// Validates the ranges of a metric while they are being edited, with the rules of the backend.
class ValidateThresholdRangesUseCase {
  /// Creates the use case.
  const ValidateThresholdRangesUseCase();

  static const ThresholdRangesValidator _validator = ThresholdRangesValidator();

  /// Errors per row and general error of [ranges] of [metricType].
  ThresholdValidation execute(MetricType metricType, List<ThresholdRange> ranges) =>
      _validator.validate(metricType, ranges);
}
