import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_bottom_action_bar.dart';
import 'package:flowboard/core/designsystem/component/flowboard_tabs.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/presentation/state/thresholds_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/status_banner.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/threshold_range_row.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_message_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/thresholds_view_model.dart';

/// Thresholds of a space: the range of each indicator for each metric.
///
/// Full-screen form; "Guardar umbrales" sits in the bottom action bar above the keyboard.
class ThresholdsScreen extends StatefulWidget {
  /// Creates the screen.
  const ThresholdsScreen({super.key, required this.officeId, required this.officeName});

  final int officeId;
  final String officeName;

  @override
  State<ThresholdsScreen> createState() => _ThresholdsScreenState();
}

class _ThresholdsScreenState extends State<ThresholdsScreen> {
  late final ThresholdsViewModel _viewModel = getIt<ThresholdsViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onStateChanged);
    _viewModel.load(widget.officeId, widget.officeName);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    final String? message = _viewModel.state.snackbarMessage;
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    _viewModel.onSnackbarShown();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final ThresholdsUiState state = _viewModel.state;
        final bool ready = !state.isLoading && state.errorMessage == null;
        return Scaffold(
          bottomNavigationBar: ready
              ? FlowboardBottomActionBar(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton(
                        onPressed: state.canSave ? _viewModel.save : null,
                        child: state.isSaving
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Guardar umbrales'),
                      ),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: <Widget>[
              FlowboardTopBar(
                title: 'Umbrales',
                subtitle: widget.officeName,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(child: _body(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ThresholdsUiState state) {
    if (state.isLoading) return const SkeletonForm(fieldCount: 5);
    final String? error = state.errorMessage;
    if (error != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.xl, AppSpacing.screenHorizontal, 0),
        children: <Widget>[
          WellbeingMessageState(
            title: 'No se pudieron cargar los umbrales',
            message: error,
            actionLabel: 'Reintentar',
            onAction: _viewModel.retry,
          ),
        ],
      );
    }
    final ThemeData theme = Theme.of(context);
    final TextStyle? note = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final String? generalError = state.generalError;
    final String? saveError = state.saveError;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.s, AppSpacing.screenHorizontal, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.l,
        children: <Widget>[
          FlowboardTabs<MetricType>(
            options: MetricType.values,
            selected: state.selectedMetric,
            onSelect: _viewModel.onMetricSelected,
            labelOf: (MetricType metric) => metric.shortLabel,
          ),
          if (generalError != null) StatusBanner(message: generalError, tone: BannerTone.danger),
          if (saveError != null) StatusBanner(message: saveError, tone: BannerTone.danger),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: <Widget>[
                Text(WellbeingFormatters.thresholdTitle(state.selectedMetric), style: theme.textTheme.titleSmall),
                Text(
                  state.isConfigured
                      ? 'Rangos guardados. El mínimo se incluye y el máximo no: cada nivel empieza donde termina el anterior.'
                      : 'Valores sugeridos: esta métrica aún no tiene umbrales. Ajústalos y guarda.',
                  style: note,
                ),
                for (final ThresholdRowState row in state.rows)
                  ThresholdRangeRow(
                    key: ValueKey<String>('${state.selectedMetric.name}-${row.indicator.name}'),
                    indicator: row.indicator,
                    min: row.min,
                    max: row.max,
                    error: state.rowErrors[row.indicator],
                    onMinChange: (String value) => _viewModel.onMinChange(row.indicator, value),
                    onMaxChange: (String value) => _viewModel.onMaxChange(row.indicator, value),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s,
              children: <Widget>[
                Text(
                  'Deja vacía una fila si no quieres usar ese nivel. Define al menos 2 niveles, '
                  'sin superposiciones ni vacíos entre ellos.',
                  style: note,
                ),
                if (state.selectedMetric == MetricType.temperature)
                  Text(
                    'Las lecturas por debajo del primer rango se clasifican con el nivel de ese primer rango.',
                    style: note,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
