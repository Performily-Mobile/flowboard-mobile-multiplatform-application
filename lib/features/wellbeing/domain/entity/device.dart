import 'package:flowboard/features/wellbeing/domain/valueobject/device_status.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Measuring device of the inventory.
///
/// [lastReadingAt] only comes with the devices linked to a space.
class Device {
  /// Creates the device.
  const Device({
    required this.id,
    required this.code,
    required this.supportedMetrics,
    required this.status,
    this.officeId,
    this.lastReadingAt,
  });

  final int id;
  final String code;
  final List<MetricType> supportedMetrics;
  final DeviceStatus status;
  final int? officeId;
  final DateTime? lastReadingAt;

  /// "Temperatura · Aire", in the order of [MetricType].
  String get metricsSummary => MetricType.values
      .where(supportedMetrics.contains)
      .map((MetricType metric) => metric.shortLabel)
      .join(' · ');
}
