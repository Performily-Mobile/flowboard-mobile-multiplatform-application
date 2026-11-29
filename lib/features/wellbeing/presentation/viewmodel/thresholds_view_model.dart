import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/wellbeing/application/usecase/define_threshold_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_thresholds_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/validate_threshold_ranges_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/service/threshold_ranges_validator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';
import 'package:flowboard/features/wellbeing/presentation/state/thresholds_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/wellbeing_error_messages.dart';

/// Rows of the selected metric turned into ranges, with the format errors of each row.
class _ParsedRows {
  const _ParsedRows(this.ranges, this.errors);

  final List<ThresholdRange> ranges;
  final Map<HealthIndicator, String> errors;
}

/// View model of the threshold configuration.
///
/// It validates while the user types with the rules of the backend, so the error appears on the
/// exact row and "Guardar umbrales" is enabled only with valid ranges.
class ThresholdsViewModel extends ViewModel<ThresholdsUiState> {
  /// Creates the view model.
  ThresholdsViewModel({
    required this.getThresholds,
    required this.defineThreshold,
    required this.validateRanges,
  }) : super(const ThresholdsUiState());

  final GetThresholdsUseCase getThresholds;
  final DefineThresholdUseCase defineThreshold;
  final ValidateThresholdRangesUseCase validateRanges;

  /// Loads the saved thresholds of [officeId] and builds the editable rows.
  Future<void> load(int officeId, String officeName) async {
    update((ThresholdsUiState s) => ThresholdsUiState(officeId: officeId, officeName: officeName, isLoading: true));
    try {
      final List<MetricThreshold> thresholds = await getThresholds.execute(officeId);
      update((ThresholdsUiState s) => s.copyWith(
            isLoading: false,
            drafts: _buildDrafts(thresholds),
            configuredMetrics: thresholds.map((MetricThreshold threshold) => threshold.metricType).toSet(),
          ));
      _validate();
    } catch (error) {
      update((ThresholdsUiState s) => s.copyWith(
            isLoading: false,
            errorMessage: wellbeingErrorMessage(error, fallback: 'No se pudieron cargar los umbrales.'),
          ));
    }
  }

  /// Reloads after a failed load.
  Future<void> retry() async {
    final int? officeId = state.officeId;
    if (officeId != null) await load(officeId, state.officeName);
  }

  /// Shows the rows of [metricType].
  void onMetricSelected(MetricType metricType) {
    update((ThresholdsUiState s) => s.copyWith(selectedMetric: metricType, saveError: null));
    _validate();
  }

  /// Changes the minimum of the row of [indicator].
  void onMinChange(HealthIndicator indicator, String value) =>
      _updateRow(indicator, (ThresholdRowState row) => row.copyWith(min: value));

  /// Changes the maximum of the row of [indicator].
  void onMaxChange(HealthIndicator indicator, String value) =>
      _updateRow(indicator, (ThresholdRowState row) => row.copyWith(max: value));

  /// Saves the ranges of the selected metric; a failure keeps the button enabled to retry.
  Future<void> save() async {
    final int? officeId = state.officeId;
    if (officeId == null || !state.canSave) return;
    final MetricType metric = state.selectedMetric;
    final List<ThresholdRange> ranges = _parseRows(state.rows).ranges;
    update((ThresholdsUiState s) => s.copyWith(isSaving: true, saveError: null));
    try {
      await defineThreshold.execute(officeId, metric, ranges);
      update((ThresholdsUiState s) => s.copyWith(
            isSaving: false,
            configuredMetrics: <MetricType>{...s.configuredMetrics, metric},
            snackbarMessage: 'Umbrales de ${metric.shortLabel.toLowerCase()} guardados.',
          ));
    } catch (error) {
      update((ThresholdsUiState s) => s.copyWith(
            isSaving: false,
            saveError: wellbeingErrorMessage(error, fallback: 'No se pudieron guardar los umbrales.'),
          ));
    }
  }

  /// Clears the message once the screen showed it.
  void onSnackbarShown() => update((ThresholdsUiState s) => s.copyWith(snackbarMessage: null));

  void _updateRow(HealthIndicator indicator, ThresholdRowState Function(ThresholdRowState row) change) {
    update((ThresholdsUiState s) {
      final List<ThresholdRowState> rows =
          s.rows.map((ThresholdRowState row) => row.indicator == indicator ? change(row) : row).toList();
      return s.copyWith(
        drafts: <MetricType, List<ThresholdRowState>>{...s.drafts, s.selectedMetric: rows},
        saveError: null,
      );
    });
    _validate();
  }

  /// Validates the rows of the selected metric; format errors win over range errors.
  void _validate() {
    update((ThresholdsUiState s) {
      final _ParsedRows parsed = _parseRows(s.rows);
      final ThresholdValidation validation = validateRanges.execute(s.selectedMetric, parsed.ranges);
      return s.copyWith(
        rowErrors: <HealthIndicator, String>{...validation.rowErrors, ...parsed.errors},
        generalError: validation.generalError,
      );
    });
  }

  /// Turns the text rows into ranges.
  ///
  /// A blank row is not sent (the level stays unused); a half-filled or non-numeric row is an error.
  _ParsedRows _parseRows(List<ThresholdRowState> rows) {
    final List<ThresholdRange> ranges = <ThresholdRange>[];
    final Map<HealthIndicator, String> errors = <HealthIndicator, String>{};
    for (final ThresholdRowState row in rows) {
      if (row.isBlank) continue;
      final double? min = double.tryParse(row.min.trim());
      final double? max = double.tryParse(row.max.trim());
      if (row.min.trim().isEmpty || row.max.trim().isEmpty) {
        errors[row.indicator] = 'Completa mín. y máx.';
      } else if (min == null || max == null) {
        errors[row.indicator] = 'Ingresa un número válido.';
      } else {
        ranges.add(ThresholdRange(indicator: row.indicator, minValue: min, maxValue: max));
      }
    }
    return _ParsedRows(ranges, errors);
  }

  Map<MetricType, List<ThresholdRowState>> _buildDrafts(List<MetricThreshold> thresholds) {
    return <MetricType, List<ThresholdRowState>>{
      for (final MetricType metric in MetricType.values)
        metric: _rowsFor(metric, thresholds),
    };
  }

  List<ThresholdRowState> _rowsFor(MetricType metric, List<MetricThreshold> thresholds) {
    List<ThresholdRange> ranges = defaultRanges(metric);
    for (final MetricThreshold threshold in thresholds) {
      if (threshold.metricType == metric) ranges = threshold.ranges;
    }
    return <ThresholdRowState>[
      for (final HealthIndicator indicator in HealthIndicator.values)
        _rowOf(indicator, ranges),
    ];
  }

  ThresholdRowState _rowOf(HealthIndicator indicator, List<ThresholdRange> ranges) {
    for (final ThresholdRange range in ranges) {
      if (range.indicator == indicator) {
        return ThresholdRowState(indicator: indicator, min: _plain(range.minValue), max: _plain(range.maxValue));
      }
    }
    return ThresholdRowState(indicator: indicator);
  }

  static String _plain(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();

  /// Suggested ranges for a metric without a threshold; the user adjusts and saves them.
  static List<ThresholdRange> defaultRanges(MetricType metric) {
    ThresholdRange range(HealthIndicator indicator, double min, double max) =>
        ThresholdRange(indicator: indicator, minValue: min, maxValue: max);
    return switch (metric) {
      MetricType.temperature => <ThresholdRange>[
          range(HealthIndicator.optimal, 18, 24),
          range(HealthIndicator.acceptable, 24, 27),
          range(HealthIndicator.poor, 27, 30),
          range(HealthIndicator.hazardous, 30, 80),
        ],
      MetricType.illumination => <ThresholdRange>[
          range(HealthIndicator.hazardous, 0, 150),
          range(HealthIndicator.poor, 150, 300),
          range(HealthIndicator.acceptable, 300, 500),
          range(HealthIndicator.optimal, 500, 100000),
        ],
      MetricType.airQuality => <ThresholdRange>[
          range(HealthIndicator.optimal, 0, 600),
          range(HealthIndicator.acceptable, 600, 1000),
          range(HealthIndicator.poor, 1000, 1500),
          range(HealthIndicator.hazardous, 1500, 5000),
        ],
    };
  }
}
