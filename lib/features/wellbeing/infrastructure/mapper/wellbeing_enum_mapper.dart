import 'package:flowboard/features/wellbeing/domain/valueobject/device_status.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Turns the texts of the backend into enums and dates without breaking the app when an unknown
/// value arrives.
class WellbeingEnumMapper {
  const WellbeingEnumMapper._();

  static const Map<String, MetricType> _metrics = <String, MetricType>{
    'TEMPERATURE': MetricType.temperature,
    'ILLUMINATION': MetricType.illumination,
    'AIR_QUALITY': MetricType.airQuality,
  };

  static const Map<String, HealthIndicator> _indicators = <String, HealthIndicator>{
    'OPTIMAL': HealthIndicator.optimal,
    'ACCEPTABLE': HealthIndicator.acceptable,
    'POOR': HealthIndicator.poor,
    'HAZARDOUS': HealthIndicator.hazardous,
  };

  static const Map<String, DeviceStatus> _deviceStatuses = <String, DeviceStatus>{
    'IN_INVENTORY': DeviceStatus.inInventory,
    'LINKED': DeviceStatus.linked,
    'INACTIVE': DeviceStatus.inactive,
  };

  /// Metric of [value], or null when the app does not know it.
  static MetricType? metricType(String? value) => _metrics[value];

  /// Backend name of [metricType].
  static String metricName(MetricType metricType) =>
      _metrics.entries.firstWhere((MapEntry<String, MetricType> entry) => entry.value == metricType).key;

  /// Indicator of [value], or null when it is missing or unknown.
  static HealthIndicator? indicator(String? value) => _indicators[value];

  /// Backend name of [indicator].
  static String indicatorName(HealthIndicator indicator) =>
      _indicators.entries.firstWhere((MapEntry<String, HealthIndicator> entry) => entry.value == indicator).key;

  /// Status of [value]; an unknown status is treated as inactive.
  static DeviceStatus deviceStatus(String? value) => _deviceStatuses[value] ?? DeviceStatus.inactive;

  /// Backend name of [status].
  static String deviceStatusName(DeviceStatus status) =>
      _deviceStatuses.entries.firstWhere((MapEntry<String, DeviceStatus> entry) => entry.value == status).key;

  /// Date and time of [value], or null when it is missing or malformed.
  static DateTime? dateTime(String? value) => value == null ? null : DateTime.tryParse(value);

  /// Date of [value] (yyyy-MM-dd) at midnight.
  static DateTime date(String value) {
    final DateTime parsed = DateTime.parse(value);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  /// [date] as yyyy-MM-dd.
  static String isoDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
