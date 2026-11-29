import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_tabs.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/presentation/state/reading_history_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/daily_average_chart.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/stat_cards.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/status_banner.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_fields.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_message_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/reading_history_view_model.dart';

/// Reading history of a space: daily averages, maximum, minimum and average of the period.
class ReadingHistoryScreen extends StatefulWidget {
  /// Creates the screen.
  const ReadingHistoryScreen({super.key, required this.officeId, required this.officeName});

  final int officeId;
  final String officeName;

  @override
  State<ReadingHistoryScreen> createState() => _ReadingHistoryScreenState();
}

class _ReadingHistoryScreenState extends State<ReadingHistoryScreen> {
  late final ReadingHistoryViewModel _viewModel = getIt<ReadingHistoryViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.load(widget.officeId, widget.officeName);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final ReadingHistoryUiState state = _viewModel.state;
        return Scaffold(
          body: Column(
            children: <Widget>[
              FlowboardTopBar(
                title: 'Histórico',
                subtitle: widget.officeName,
                onBack: navigator.canPop() ? () => navigator.maybePop() : null,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: <Widget>[
                    FlowboardTabs<MetricType>(
                      options: MetricType.values,
                      selected: state.selectedMetric,
                      onSelect: _viewModel.onMetricSelected,
                      labelOf: (MetricType metric) => metric.shortLabel,
                    ),
                    const SizedBox(height: AppSpacing.l),
                    DateRangeField(from: state.from, to: state.to, onRangeChange: _viewModel.onRangeChange),
                    const SizedBox(height: AppSpacing.l),
                    _content(context, state),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, ReadingHistoryUiState state) {
    final ReadingHistory? history = state.history;
    final String? error = state.errorMessage;
    if (state.isLoading) {
      return const SkeletonList(itemCount: 4, inline: true, padding: EdgeInsets.zero, showAvatar: false, showTrailing: false);
    }
    if (error != null) {
      return WellbeingMessageState(
        title: 'No se pudo cargar el histórico',
        message: error,
        actionLabel: 'Reintentar',
        onAction: _viewModel.retry,
      );
    }
    if (history == null) return const SizedBox.shrink();
    if (history.isEmpty) {
      return WellbeingMessageState(
        title: 'Sin lecturas en este período',
        message: history.message ??
            'No hay lecturas registradas entre estas fechas. Prueba con otro rango o revisa que el espacio tenga dispositivos vinculados.',
      );
    }
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final String summary = readingHistorySummary(history);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: <Widget>[
        if (history.isPersistentProblem) StatusBanner(message: summary, tone: BannerTone.danger),
        DailyAverageChart(metricType: history.metricType, dailyAverages: history.dailyAverages),
        StatCards(
          metricType: history.metricType,
          maximum: history.maximum,
          minimum: history.minimum,
          average: history.average,
        ),
        if (!history.isPersistentProblem) Text(summary, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
        Text('${history.readingsCount} lecturas en el período.', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
      ],
    );
  }
}
