import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_status.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_chips.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// One metric of a space: current value, indicator and optimal range.
///
/// Without recent readings it shows "—", "Sin dato" and when the last reading was taken.
class MetricStatusCard extends StatelessWidget {
  /// Creates the card.
  const MetricStatusCard({super.key, required this.metric});

  final MetricStatus metric;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double? value = metric.lastValue;
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: <Widget>[
          Row(
            spacing: AppSpacing.s,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(metric.metricType.label,
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                    Text(
                      metric.upToDate && value != null ? WellbeingFormatters.value(value, metric.metricType) : '—',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IndicatorChip(
                indicator: metric.upToDate ? metric.indicator : null,
                emptyLabel: metric.upToDate ? 'Sin umbral' : 'Sin dato',
              ),
            ],
          ),
          Text(_subtitle(metric), style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  /// Optimal range, plus the time of the last reading when the data is outdated.
  static String _subtitle(MetricStatus metric) {
    final double? min = metric.optimalMin;
    final double? max = metric.optimalMax;
    final String range = min != null && max != null
        ? 'Rango óptimo: ${WellbeingFormatters.range(min, max, metric.metricType)}'
        : 'Sin umbrales configurados';
    final DateTime? lastReading = metric.lastRecordedAt;
    if (metric.upToDate) return range;
    if (lastReading != null) return '$range · última lectura ${WellbeingFormatters.ago(lastReading)}';
    return '$range · sin lecturas';
  }
}
