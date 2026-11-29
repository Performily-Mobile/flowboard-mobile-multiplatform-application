import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_colors.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// Bars with the average of each day.
///
/// Poor and hazardous days use another color and the legend names each color, so the meaning
/// never depends on color alone. With 7 days or fewer the labels are the weekday initials; with
/// more days only about seven evenly spaced day numbers are shown so they do not overlap. The
/// scale goes from the lowest value (or zero) to the highest value (or zero), so negative
/// temperatures stay visible.
class DailyAverageChart extends StatelessWidget {
  /// Creates the chart.
  const DailyAverageChart({super.key, required this.metricType, required this.dailyAverages});

  final MetricType metricType;
  final List<DailyAverage> dailyAverages;

  static const int _weekDays = 7;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final TextStyle? small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final double maxValue = dailyAverages.fold<double>(0, (double top, DailyAverage day) => math.max(top, day.average));
    final double minValue = dailyAverages.fold<double>(0, (double low, DailyAverage day) => math.min(low, day.average));
    final bool useWeekdays = dailyAverages.length <= _weekDays;
    final int labelStep = useWeekdays ? 1 : (dailyAverages.length / _weekDays).ceil();

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: <Widget>[
          Text(WellbeingFormatters.chartTitle(metricType), style: theme.textTheme.titleSmall),
          Text(WellbeingFormatters.number(maxValue), style: small),
          Semantics(
            label: _semanticSummary(),
            child: SizedBox(
              height: 140,
              child: CustomPaint(
                painter: _BarsPainter(
                  values: dailyAverages,
                  minValue: minValue,
                  maxValue: maxValue,
                  baseline: theme.colorScheme.outlineVariant,
                ),
              ),
            ),
          ),
          if (minValue < 0) Text(WellbeingFormatters.number(minValue), style: small),
          ExcludeSemantics(
            child: Row(
              children: <Widget>[
                for (int i = 0; i < dailyAverages.length; i++)
                  Expanded(
                    child: Text(
                      i % labelStep != 0
                          ? ''
                          : useWeekdays
                              ? WellbeingFormatters.weekdayInitial(dailyAverages[i].date)
                              : '${dailyAverages[i].date.day}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: small,
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: AppSpacing.l,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _LegendItem(color: WellbeingColors.chartNormal, label: 'Normal', style: small),
              _LegendItem(color: WellbeingColors.chartPoor, label: 'Deficiente', style: small),
              _LegendItem(color: WellbeingColors.chartHazardous, label: 'Peligro', style: small),
            ],
          ),
        ],
      ),
    );
  }

  /// Text read by the screen reader instead of the bars.
  String _semanticSummary() {
    final String days = dailyAverages
        .map((DailyAverage day) =>
            '${WellbeingFormatters.date(day.date)}: ${WellbeingFormatters.value(day.average, metricType)}')
        .join('; ');
    return '${WellbeingFormatters.chartTitle(metricType)}. $days';
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.values, required this.minValue, required this.maxValue, required this.baseline});

  final List<DailyAverage> values;
  final double minValue;
  final double maxValue;
  final Color baseline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    if (values.isEmpty) return;
    final double slot = size.width / values.length;
    final double barWidth = math.min(slot * 0.6, 32);
    final double span = maxValue - minValue > 0 ? maxValue - minValue : 1;
    for (int i = 0; i < values.length; i++) {
      final DailyAverage day = values[i];
      final double ratio = ((day.average - minValue) / span).clamp(0.0, 1.0);
      final double height = math.max(size.height * ratio, 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(slot * i + (slot - barWidth) / 2, size.height - height, barWidth, height),
          const Radius.circular(4),
        ),
        Paint()..color = WellbeingColors.chartBar(day.indicator),
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.minValue != minValue || oldDelegate.maxValue != maxValue;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label, required this.style});

  final Color color;
  final String label;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        Text(label, style: style),
      ],
    );
  }
}
