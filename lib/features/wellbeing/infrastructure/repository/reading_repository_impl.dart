import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/repository/reading_repository.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/reading_history_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_service.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/reading_history_dto.dart';

/// Reading history read from the Flowboard API.
class ReadingRepositoryImpl implements ReadingRepository {
  /// Creates the repository.
  const ReadingRepositoryImpl({required this.service});

  final OfficeService service;

  @override
  Future<ReadingHistory> getReadingHistory(int officeId, MetricType metricType, DateTime from, DateTime to) async {
    final ReadingHistoryDto dto = await service.getReadingHistory(
      officeId,
      WellbeingEnumMapper.metricName(metricType),
      WellbeingEnumMapper.isoDate(from),
      WellbeingEnumMapper.isoDate(to),
    );
    return ReadingHistoryMapper.toDomain(dto, metricType);
  }
}
