import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_colors.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// Pill with a text over a solid color.
///
/// The text stays on one line: in a narrow tile it shrinks a little instead of breaking a word in
/// two ("Aceptabl / e").
class WellbeingChip extends StatelessWidget {
  /// Creates the chip.
  const WellbeingChip({super.key, required this.text, required this.containerColor});

  final String text;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: containerColor, borderRadius: AppShapes.pill),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.onSurface),
        ),
      ),
    );
  }
}

/// Chip of a health indicator.
///
/// Without an indicator it shows [emptyLabel]: "Sin dato" when the information is outdated and
/// "Sin umbral" when the metric has no ranges. The level is always written, never only colored.
class IndicatorChip extends StatelessWidget {
  /// Creates the chip.
  const IndicatorChip({super.key, required this.indicator, this.emptyLabel = 'Sin dato'});

  final HealthIndicator? indicator;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final HealthIndicator? level = indicator;
    return WellbeingChip(
      text: level == null ? emptyLabel : WellbeingFormatters.indicatorLabel(level),
      containerColor: WellbeingColors.container(level),
    );
  }
}
