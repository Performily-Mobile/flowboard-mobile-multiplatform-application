import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/repository/reading_repository.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Reads the history of a metric in a date range.
class GetReadingHistoryUseCase {
  /// Creates the use case.
  const GetReadingHistoryUseCase({required this.repository});

  final ReadingRepository repository;

  /// History of [metricType] in the space [officeId] between [from] and [to].
  ///
  /// The backend rejects future dates with its own clock, so the end date sent is never later
  /// than today in Lima.
  ///
  /// @throws ArgumentError when the range is inverted or includes future days
  Future<ReadingHistory> execute(int officeId, MetricType metricType, DateTime from, DateTime to) {
    final DateTime today = BusinessClock.today();
    final DateTime start = DateTime(from.year, from.month, from.day);
    final DateTime end = DateTime(to.year, to.month, to.day);
    if (start.isAfter(end)) {
      throw ArgumentError('La fecha de inicio no puede ser posterior a la fecha final.');
    }
    if (end.isAfter(today)) {
      throw ArgumentError('El rango no puede incluir fechas futuras.');
    }
    return repository.getReadingHistory(officeId, metricType, start, end);
  }
}
