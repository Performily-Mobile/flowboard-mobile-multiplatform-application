import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/repository/threshold_repository.dart';

/// Reads the thresholds configured in a space.
class GetThresholdsUseCase {
  /// Creates the use case.
  const GetThresholdsUseCase({required this.repository});

  final ThresholdRepository repository;

  /// Thresholds of the space [officeId].
  Future<List<MetricThreshold>> execute(int officeId) => repository.getThresholds(officeId);
}
