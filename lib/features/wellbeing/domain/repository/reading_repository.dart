import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Repository of the readings sent by the devices.
abstract class ReadingRepository {
  /// History of [metricType] in the space [officeId] between [from] and [to], both included.
  Future<ReadingHistory> getReadingHistory(int officeId, MetricType metricType, DateTime from, DateTime to);
}
