import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_chips.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_fields.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// One row of the thresholds table: the indicator and its "Mín" and "Máx" values.
///
/// A row with a problem (overlap, gap, maximum not greater than the minimum) is marked as an
/// error and the message appears below it, on as many lines as it needs.
class ThresholdRangeRow extends StatelessWidget {
  /// Creates the row.
  const ThresholdRangeRow({
    super.key,
    required this.indicator,
    required this.min,
    required this.max,
    required this.onMinChange,
    required this.onMaxChange,
    this.error,
  });

  final HealthIndicator indicator;
  final String min;
  final String max;
  final String? error;
  final ValueChanged<String> onMinChange;
  final ValueChanged<String> onMaxChange;

  static final List<TextInputFormatter> _numberOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? message = error;
    final String level = WellbeingFormatters.indicatorLabel(indicator);
    return Semantics(
      container: true,
      label: 'Nivel $level',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Row(
            spacing: AppSpacing.s,
            children: <Widget>[
              SizedBox(width: 96, child: Align(alignment: Alignment.centerLeft, child: IndicatorChip(indicator: indicator))),
              Expanded(
                child: WellbeingTextField(
                  label: 'Mín',
                  value: min,
                  onValueChange: onMinChange,
                  error: message == null ? null : '',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  textCapitalization: TextCapitalization.none,
                  inputFormatters: _numberOnly,
                ),
              ),
              Expanded(
                child: WellbeingTextField(
                  label: 'Máx',
                  value: max,
                  onValueChange: onMaxChange,
                  error: message == null ? null : '',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  textCapitalization: TextCapitalization.none,
                  inputFormatters: _numberOnly,
                ),
              ),
            ],
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(left: 104),
              child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ),
        ],
      ),
    );
  }
}
