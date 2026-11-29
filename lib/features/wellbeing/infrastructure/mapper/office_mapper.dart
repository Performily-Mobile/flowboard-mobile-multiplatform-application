import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_status.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/office_location.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/device_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/create_office_request_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/metric_status_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_status_dto.dart';

/// Translates the spaces between the API and the domain.
class OfficeMapper {
  const OfficeMapper._();

  /// Domain space of the response of POST offices.
  static Office toDomain(OfficeDto dto) {
    return Office(
      id: dto.id,
      name: dto.name,
      area: dto.area,
      location: OfficeLocation(address: dto.address, floor: dto.floor, reference: dto.reference),
      active: dto.active,
    );
  }

  /// Domain status of the response of GET offices and GET offices/{id}/status.
  ///
  /// Metrics follow the order of [MetricType] and devices are sorted by code.
  static OfficeStatus toStatus(OfficeStatusDto dto) {
    final List<MetricStatus> metrics = dto.metrics.map(_toMetricStatus).whereType<MetricStatus>().toList()
      ..sort((MetricStatus a, MetricStatus b) => a.metricType.index.compareTo(b.metricType.index));
    final List<Device> devices = dto.devices.map(DeviceMapper.toDomain).toList()
      ..sort((Device a, Device b) => a.code.compareTo(b.code));
    return OfficeStatus(
      office: Office(
        id: dto.id,
        name: dto.name,
        area: dto.area,
        location: OfficeLocation(address: dto.address, floor: dto.floor, reference: dto.reference),
        active: dto.active,
      ),
      upToDate: dto.upToDate,
      overallIndicator: WellbeingEnumMapper.indicator(dto.overallIndicator),
      lastReadingAt: WellbeingEnumMapper.dateTime(dto.lastReadingAt),
      metrics: metrics,
      devices: devices,
    );
  }

  /// Body of POST offices.
  static CreateOfficeRequestDto toCreateRequest({
    required String name,
    String? area,
    required String address,
    required String floor,
    String? reference,
  }) {
    return CreateOfficeRequestDto(name: name, area: area, address: address, floor: floor, reference: reference);
  }

  /// Status of one metric, or null when the metric is unknown to the app.
  static MetricStatus? _toMetricStatus(MetricStatusDto dto) {
    final MetricType? metricType = WellbeingEnumMapper.metricType(dto.metricType);
    if (metricType == null) return null;
    return MetricStatus(
      metricType: metricType,
      lastValue: dto.lastValue,
      lastRecordedAt: WellbeingEnumMapper.dateTime(dto.lastRecordedAt),
      upToDate: dto.upToDate,
      indicator: WellbeingEnumMapper.indicator(dto.indicator),
      optimalMin: dto.optimalMin,
      optimalMax: dto.optimalMax,
    );
  }
}
