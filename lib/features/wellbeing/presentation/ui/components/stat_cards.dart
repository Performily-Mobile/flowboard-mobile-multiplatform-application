import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// The three cards of the history: "Máximo", "Mínimo" and "Promedio".
class StatCards extends StatelessWidget {
  /// Creates the cards.
  const StatCards({super.key, required this.metricType, this.maximum, this.minimum, this.average});

  final MetricType metricType;
  final double? maximum;
  final double? minimum;
  final double? average;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: <Widget>[
          Expanded(child: _StatCard(label: 'Máximo', value: maximum, metricType: metricType)),
          Expanded(child: _StatCard(label: 'Mínimo', value: minimum, metricType: metricType)),
          Expanded(child: _StatCard(label: 'Promedio', value: average, metricType: metricType)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.metricType});

  final String label;
  final double? value;
  final MetricType metricType;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final double? number = value;
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: <Widget>[
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              number == null ? '—' : WellbeingFormatters.number(number),
              maxLines: 1,
              style: theme.textTheme.titleLarge,
            ),
          ),
          Text(metricType.unit, style: theme.textTheme.labelSmall?.copyWith(color: muted)),
        ],
      ),
    );
  }
}
