import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_status.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';

/// Environmental status of a space: its metrics and its linked devices.
///
/// [overallIndicator] is the worst indicator of the up-to-date metrics and paints the card of the
/// space; [upToDate] is true when at least one metric has recent readings.
class OfficeStatus {
  /// Creates the status.
  const OfficeStatus({
    required this.office,
    required this.upToDate,
    this.overallIndicator,
    this.lastReadingAt,
    required this.metrics,
    required this.devices,
  });

  final Office office;
  final bool upToDate;
  final HealthIndicator? overallIndicator;
  final DateTime? lastReadingAt;
  final List<MetricStatus> metrics;
  final List<Device> devices;

  /// True when the space received at least one reading.
  bool get hasReadings => lastReadingAt != null;

  /// The up-to-date metric in the worst condition, for the notice of the detail screen.
  MetricStatus? get worstMetric {
    MetricStatus? worst;
    for (final MetricStatus metric in metrics) {
      final HealthIndicator? indicator = metric.indicator;
      if (!metric.upToDate || indicator == null) continue;
      if (worst == null || indicator.isWorseThan(worst.indicator)) worst = metric;
    }
    return worst;
  }
}
