import 'package:intl/intl.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

/// Texts and formats of Wellbeing, the same as the Android app.
class WellbeingFormatters {
  const WellbeingFormatters._();

  static final NumberFormat _number = NumberFormat('#,##0.#', 'en_US');

  /// Number with thousands separators and at most one decimal: 1620 is "1,620", 23.40 is "23.4".
  static String number(double value) => _number.format(value);

  /// Value with its unit, for example "23.4 °C" or "1,620 ppm".
  static String value(double value, MetricType metricType) => '${number(value)} ${metricType.unit}';

  /// Range with its unit, for example "20–24 °C".
  static String range(double min, double max, MetricType metricType) =>
      '${number(min)}–${number(max)} ${metricType.unit}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Date as dd/MM/yyyy.
  static String date(DateTime date) => '${_two(date.day)}/${_two(date.month)}/${date.year}';

  /// Date range as "dd/MM/yyyy – dd/MM/yyyy".
  static String dateRange(DateTime from, DateTime to) => '${date(from)} – ${date(to)}';

  /// Time as HH:mm.
  static String time(DateTime dateTime) => '${_two(dateTime.hour)}:${_two(dateTime.minute)}';

  /// Day and time, for example "el 25/09 a las 18:02".
  static String dayAndTime(DateTime dateTime) =>
      'el ${_two(dateTime.day)}/${_two(dateTime.month)} a las ${time(dateTime)}';

  /// Time since [since], for example "2 min", "6 h" or "3 d".
  static String elapsed(DateTime since, {DateTime? now}) {
    final int minutes = (now ?? DateTime.now()).difference(since).inMinutes;
    if (minutes < 1) return 'un momento';
    if (minutes < 60) return '$minutes min';
    if (minutes < 60 * 24) return '${minutes ~/ 60} h';
    return '${minutes ~/ (60 * 24)} d';
  }

  /// Relative phrase, for example "hace 2 min".
  static String ago(DateTime since) => 'hace ${elapsed(since)}';

  /// Label of a health indicator.
  static String indicatorLabel(HealthIndicator indicator) => switch (indicator) {
        HealthIndicator.optimal => 'Óptimo',
        HealthIndicator.acceptable => 'Aceptable',
        HealthIndicator.poor => 'Deficiente',
        HealthIndicator.hazardous => 'Peligro',
      };

  /// Name of a metric in the notices, for example "Calidad del aire".
  static String alertName(MetricType metricType) => switch (metricType) {
        MetricType.temperature => 'Temperatura',
        MetricType.illumination => 'Iluminación',
        MetricType.airQuality => 'Calidad del aire',
      };

  /// Lowercase level used inside the notices.
  static String levelName(HealthIndicator indicator) => switch (indicator) {
        HealthIndicator.optimal => 'óptimo',
        HealthIndicator.acceptable => 'aceptable',
        HealthIndicator.poor => 'deficiente',
        HealthIndicator.hazardous => 'peligroso',
      };

  /// Title of the history chart, for example "CO₂ promedio diario (ppm)".
  static String chartTitle(MetricType metricType) => switch (metricType) {
        MetricType.temperature => 'Temperatura promedio diaria (°C)',
        MetricType.illumination => 'Iluminación promedio diaria (lx)',
        MetricType.airQuality => 'CO₂ promedio diario (ppm)',
      };

  /// Title of the thresholds card, for example "Calidad del aire · CO₂ (ppm)".
  static String thresholdTitle(MetricType metricType) => switch (metricType) {
        MetricType.temperature => 'Temperatura · °C',
        MetricType.illumination => 'Iluminación · lx',
        MetricType.airQuality => 'Calidad del aire · CO₂ (ppm)',
      };

  /// Spanish initial of the weekday: L M M J V S D.
  static String weekdayInitial(DateTime date) => const <String>['L', 'M', 'M', 'J', 'V', 'S', 'D'][date.weekday - 1];
}
