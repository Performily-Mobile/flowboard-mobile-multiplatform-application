import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

const Object _keep = Object();

/// One editable row of the thresholds table; the values are the text of the fields.
class ThresholdRowState {
  /// Creates the row.
  const ThresholdRowState({required this.indicator, this.min = '', this.max = ''});

  final HealthIndicator indicator;
  final String min;
  final String max;

  /// True when both fields are empty, so the level is not used.
  bool get isBlank => min.trim().isEmpty && max.trim().isEmpty;

  /// Copy with the given values replaced.
  ThresholdRowState copyWith({String? min, String? max}) =>
      ThresholdRowState(indicator: indicator, min: min ?? this.min, max: max ?? this.max);
}

/// State of the thresholds of a space.
///
/// [drafts] keeps the rows of every metric so switching metrics does not lose what was typed,
/// [configuredMetrics] are the metrics already saved in the backend and [saveError] does not
/// disable the save button, so the user can retry.
class ThresholdsUiState {
  /// Creates the state.
  const ThresholdsUiState({
    this.officeId,
    this.officeName = '',
    this.selectedMetric = MetricType.temperature,
    this.isLoading = false,
    this.errorMessage,
    this.drafts = const <MetricType, List<ThresholdRowState>>{},
    this.configuredMetrics = const <MetricType>{},
    this.rowErrors = const <HealthIndicator, String>{},
    this.generalError,
    this.saveError,
    this.isSaving = false,
    this.snackbarMessage,
  });

  final int? officeId;
  final String officeName;
  final MetricType selectedMetric;
  final bool isLoading;
  final String? errorMessage;
  final Map<MetricType, List<ThresholdRowState>> drafts;
  final Set<MetricType> configuredMetrics;
  final Map<HealthIndicator, String> rowErrors;
  final String? generalError;
  final String? saveError;
  final bool isSaving;
  final String? snackbarMessage;

  /// Rows of the selected metric.
  List<ThresholdRowState> get rows => drafts[selectedMetric] ?? const <ThresholdRowState>[];

  /// True when the selected metric already has a threshold saved.
  bool get isConfigured => configuredMetrics.contains(selectedMetric);

  /// True when the rows are valid and nothing is being loaded or saved.
  bool get canSave => !isSaving && !isLoading && rows.isNotEmpty && rowErrors.isEmpty && generalError == null;

  /// Copy with the given values replaced.
  ThresholdsUiState copyWith({
    Object? officeId = _keep,
    String? officeName,
    MetricType? selectedMetric,
    bool? isLoading,
    Object? errorMessage = _keep,
    Map<MetricType, List<ThresholdRowState>>? drafts,
    Set<MetricType>? configuredMetrics,
    Map<HealthIndicator, String>? rowErrors,
    Object? generalError = _keep,
    Object? saveError = _keep,
    bool? isSaving,
    Object? snackbarMessage = _keep,
  }) {
    return ThresholdsUiState(
      officeId: identical(officeId, _keep) ? this.officeId : officeId as int?,
      officeName: officeName ?? this.officeName,
      selectedMetric: selectedMetric ?? this.selectedMetric,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      drafts: drafts ?? this.drafts,
      configuredMetrics: configuredMetrics ?? this.configuredMetrics,
      rowErrors: rowErrors ?? this.rowErrors,
      generalError: identical(generalError, _keep) ? this.generalError : generalError as String?,
      saveError: identical(saveError, _keep) ? this.saveError : saveError as String?,
      isSaving: isSaving ?? this.isSaving,
      snackbarMessage: identical(snackbarMessage, _keep) ? this.snackbarMessage : snackbarMessage as String?,
    );
  }
}
