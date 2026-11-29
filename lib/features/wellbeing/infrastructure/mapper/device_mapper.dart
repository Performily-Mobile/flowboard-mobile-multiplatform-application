import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_dto.dart';

/// Translates the devices between the API and the domain.
class DeviceMapper {
  const DeviceMapper._();

  /// Domain device of [dto].
  static Device toDomain(DeviceDto dto) {
    return Device(
      id: dto.id,
      code: dto.code,
      supportedMetrics: dto.supportedMetrics.map(WellbeingEnumMapper.metricType).whereType<MetricType>().toList(),
      status: WellbeingEnumMapper.deviceStatus(dto.status),
      officeId: dto.officeId,
      lastReadingAt: WellbeingEnumMapper.dateTime(dto.lastReadingAt),
    );
  }
}
