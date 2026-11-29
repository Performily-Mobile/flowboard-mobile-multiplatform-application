import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_status.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_chips.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// Card of a space with its overall indicator and its three metrics.
///
/// The address wraps on two lines instead of being cut. Without recent readings it shows when
/// the last reading was taken instead of the metrics.
class OfficeCard extends StatelessWidget {
  /// Creates the card; [onTap] opens the detail of the space.
  const OfficeCard({super.key, required this.status, required this.onTap});

  final OfficeStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(
                      status.office.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      status.office.location.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IndicatorChip(
                indicator: status.upToDate ? status.overallIndicator : null,
                emptyLabel: status.upToDate ? 'Sin umbral' : 'Sin dato',
              ),
            ],
          ),
          if (status.upToDate)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: <Widget>[
                for (final MetricStatus metric in status.metrics) Expanded(child: _MetricTile(metric: metric)),
              ],
            )
          else
            Text(_staleText(status), style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  static String _staleText(OfficeStatus status) {
    final DateTime? lastReading = status.lastReadingAt;
    if (lastReading == null) return 'Todavía no hay lecturas registradas en este espacio.';
    return 'La última lectura fue ${WellbeingFormatters.dayAndTime(lastReading)}. La información no está actualizada.';
  }
}

/// Small tile with the short name, the value and the indicator of one metric.
class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final MetricStatus metric;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double? value = metric.lastValue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: AppShapes.extraSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: <Widget>[
          Text(
            metric.metricType.shortLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.upToDate && value != null ? WellbeingFormatters.value(value, metric.metricType) : '—',
              maxLines: 1,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IndicatorChip(
            indicator: metric.upToDate ? metric.indicator : null,
            emptyLabel: metric.upToDate ? 'Sin umbral' : 'Sin dato',
          ),
        ],
      ),
    );
  }
}
