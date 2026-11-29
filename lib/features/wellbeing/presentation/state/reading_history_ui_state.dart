import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';

const Object _keep = Object();

/// State of the reading history of a space.
///
/// By default the range covers the last 7 days, today included.
class ReadingHistoryUiState {
  /// Creates the state.
  const ReadingHistoryUiState({
    this.officeId,
    this.officeName = '',
    this.selectedMetric = MetricType.airQuality,
    required this.from,
    required this.to,
    this.isLoading = false,
    this.history,
    this.errorMessage,
  });

  final int? officeId;
  final String officeName;
  final MetricType selectedMetric;
  final DateTime from;
  final DateTime to;
  final bool isLoading;
  final ReadingHistory? history;
  final String? errorMessage;

  /// Copy with the given values replaced.
  ReadingHistoryUiState copyWith({
    Object? officeId = _keep,
    String? officeName,
    MetricType? selectedMetric,
    DateTime? from,
    DateTime? to,
    bool? isLoading,
    Object? history = _keep,
    Object? errorMessage = _keep,
  }) {
    return ReadingHistoryUiState(
      officeId: identical(officeId, _keep) ? this.officeId : officeId as int?,
      officeName: officeName ?? this.officeName,
      selectedMetric: selectedMetric ?? this.selectedMetric,
      from: from ?? this.from,
      to: to ?? this.to,
      isLoading: isLoading ?? this.isLoading,
      history: identical(history, _keep) ? this.history : history as ReadingHistory?,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
    );
  }
}

/// Summary sentence below the chart.
///
/// It tells a persistent problem (3 days or more above the acceptable level) from a one-off
/// episode.
String readingHistorySummary(ReadingHistory history) {
  final bool hasThreshold = history.dailyAverages.any((DailyAverage day) => day.indicator != null);
  final int days = history.daysAboveAcceptable;
  if (!hasThreshold) return 'Configura los umbrales de esta métrica para identificar los días fuera de rango.';
  if (history.isPersistentProblem) {
    return 'Problema persistente: $days días por encima del nivel aceptable en el período.';
  }
  if (days > 0) {
    return 'Episodio puntual: $days ${days == 1 ? 'día' : 'días'} por encima del nivel aceptable.';
  }
  return 'Ningún día superó el nivel aceptable en el período.';
}
