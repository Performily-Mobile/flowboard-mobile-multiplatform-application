import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/reading_history_dto.dart';

/// Translates the reading history from the API to the domain.
class ReadingHistoryMapper {
  const ReadingHistoryMapper._();

  /// Domain history of [dto]; [requestedMetric] is used when the metric is unknown to the app.
  static ReadingHistory toDomain(ReadingHistoryDto dto, MetricType requestedMetric) {
    final List<DailyAverage> days = dto.dailyAverages
        .map((DailyAverageDto day) => DailyAverage(
              date: WellbeingEnumMapper.date(day.date),
              average: day.average,
              indicator: WellbeingEnumMapper.indicator(day.indicator),
            ))
        .toList()
      ..sort((DailyAverage a, DailyAverage b) => a.date.compareTo(b.date));
    return ReadingHistory(
      officeId: dto.officeId,
      metricType: WellbeingEnumMapper.metricType(dto.metricType) ?? requestedMetric,
      from: WellbeingEnumMapper.date(dto.from),
      to: WellbeingEnumMapper.date(dto.to),
      minimum: dto.minimum,
      maximum: dto.maximum,
      average: dto.average,
      daysAboveAcceptable: dto.daysAboveAcceptable,
      dailyAverages: days,
      readingsCount: dto.readingsCount,
      message: dto.message,
    );
  }
}
