import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/repository/threshold_repository.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/threshold_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/metric_threshold_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_service.dart';

/// Thresholds read from and saved to the Flowboard API.
class ThresholdRepositoryImpl implements ThresholdRepository {
  /// Creates the repository.
  const ThresholdRepositoryImpl({required this.service});

  final OfficeService service;

  @override
  Future<List<MetricThreshold>> getThresholds(int officeId) async {
    final List<MetricThresholdDto> dtos = await service.getThresholds(officeId);
    return dtos.map(ThresholdMapper.toDomain).whereType<MetricThreshold>().toList();
  }

  @override
  Future<MetricThreshold> defineThreshold(int officeId, MetricType metricType, List<ThresholdRange> ranges) async {
    final MetricThresholdDto dto = await service.defineThreshold(
      officeId,
      WellbeingEnumMapper.metricName(metricType),
      ThresholdMapper.toRequest(ranges),
    );
    final MetricThreshold? threshold = ThresholdMapper.toDomain(dto);
    if (threshold == null) throw StateError('Métrica desconocida: ${dto.metricType}');
    return threshold;
  }
}
