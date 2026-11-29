import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';

/// Result of validating the ranges of a metric.
///
/// [rowErrors] holds the error of each row (indicator) with a problem and [generalError] the
/// message of the notice of the screen.
class ThresholdValidation {
  /// Creates the result.
  const ThresholdValidation({required this.rowErrors, this.generalError});

  final Map<HealthIndicator, String> rowErrors;
  final String? generalError;

  /// True when nothing has to be corrected.
  bool get isValid => rowErrors.isEmpty && generalError == null;
}

/// Validates the ranges of a metric with the same rules as the backend, so the problem is shown
/// on the exact row before sending.
///
/// * Between 2 and 4 ranges, one per indicator.
/// * Each range with a maximum greater than its minimum and inside the physical range.
/// * Sorted by minimum they must be contiguous: no overlaps and no gaps.
class ThresholdRangesValidator {
  /// Creates the validator.
  const ThresholdRangesValidator();

  /// Least number of levels a metric needs.
  static const int minRanges = 2;

  /// Validates [ranges] of [metricType].
  ThresholdValidation validate(MetricType metricType, List<ThresholdRange> ranges) {
    final Map<HealthIndicator, String> rowErrors = <HealthIndicator, String>{};
    String? generalError;
    for (final ThresholdRange range in ranges) {
      if (range.maxValue <= range.minValue) {
        rowErrors[range.indicator] = 'El máximo debe ser mayor que el mínimo';
      } else if (!metricType.isWithinPhysicalRange(range.minValue) ||
          !metricType.isWithinPhysicalRange(range.maxValue)) {
        rowErrors[range.indicator] =
            'Fuera del rango físico (${_plain(metricType.physicalMin)} a ${_plain(metricType.physicalMax)} ${metricType.unit})';
      }
    }
    if (ranges.length < minRanges) {
      generalError = 'Define al menos $minRanges niveles.';
    }
    if (rowErrors.isEmpty && generalError == null) {
      final List<ThresholdRange> sorted = List<ThresholdRange>.of(ranges)
        ..sort((ThresholdRange a, ThresholdRange b) => a.minValue.compareTo(b.minValue));
      for (int i = 0; i < sorted.length - 1; i++) {
        final ThresholdRange current = sorted[i];
        final ThresholdRange next = sorted[i + 1];
        if (current.overlaps(next)) {
          rowErrors.putIfAbsent(
            next.indicator,
            () => 'Se superpone con ${_label(current.indicator)} (${_plain(next.minValue)}–${_plain(current.maxValue)})',
          );
          generalError = 'Los rangos se superponen. Corrige los valores para guardar.';
        } else if (current.maxValue < next.minValue) {
          rowErrors.putIfAbsent(
            next.indicator,
            () => 'Falta cubrir de ${_plain(current.maxValue)} a ${_plain(next.minValue)}',
          );
          generalError ??= 'Hay vacíos entre los rangos. Completa los intervalos faltantes.';
        }
      }
    }
    return ThresholdValidation(rowErrors: rowErrors, generalError: generalError);
  }

  /// [value] without trailing zeros, for example 24 instead of 24.0.
  static String _plain(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  static String _label(HealthIndicator indicator) => switch (indicator) {
        HealthIndicator.optimal => 'Óptimo',
        HealthIndicator.acceptable => 'Aceptable',
        HealthIndicator.poor => 'Deficiente',
        HealthIndicator.hazardous => 'Peligro',
      };
}
