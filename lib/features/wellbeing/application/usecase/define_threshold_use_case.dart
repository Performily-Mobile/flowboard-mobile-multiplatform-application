import 'package:flowboard/features/wellbeing/application/usecase/validate_threshold_ranges_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/repository/threshold_repository.dart';
import 'package:flowboard/features/wellbeing/domain/service/threshold_ranges_validator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';

/// Defines or redefines the ranges of a metric.
///
/// Validates before sending with the same rules as the backend, which validates again.
class DefineThresholdUseCase {
  /// Creates the use case.
  const DefineThresholdUseCase({required this.repository, required this.validateRanges});

  final ThresholdRepository repository;
  final ValidateThresholdRangesUseCase validateRanges;

  /// Saves [ranges] of [metricType] in the space [officeId].
  ///
  /// @throws ArgumentError with the first validation message when the ranges are not valid
  Future<MetricThreshold> execute(int officeId, MetricType metricType, List<ThresholdRange> ranges) {
    final ThresholdValidation validation = validateRanges.execute(metricType, ranges);
    if (!validation.isValid) {
      throw ArgumentError(validation.generalError ?? validation.rowErrors.values.first);
    }
    return repository.defineThreshold(officeId, metricType, ranges);
  }
}
