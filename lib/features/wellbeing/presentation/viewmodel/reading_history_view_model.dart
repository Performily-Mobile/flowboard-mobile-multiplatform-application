import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_reading_history_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/reading_history.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/presentation/state/reading_history_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/wellbeing_error_messages.dart';

/// View model of the reading history of a space.
class ReadingHistoryViewModel extends ViewModel<ReadingHistoryUiState> {
  /// Creates the view model with the last 7 days, today included.
  ReadingHistoryViewModel({required this.getReadingHistory})
      : super(ReadingHistoryUiState(
          from: BusinessClock.today().subtract(const Duration(days: 6)),
          to: BusinessClock.today(),
        ));

  final GetReadingHistoryUseCase getReadingHistory;
  int _request = 0;

  /// Loads the history of [officeId].
  Future<void> load(int officeId, String officeName) {
    update((ReadingHistoryUiState s) => s.copyWith(officeId: officeId, officeName: officeName));
    return _fetch();
  }

  /// Shows the history of [metricType].
  Future<void> onMetricSelected(MetricType metricType) async {
    if (metricType == state.selectedMetric) return;
    update((ReadingHistoryUiState s) => s.copyWith(selectedMetric: metricType));
    await _fetch();
  }

  /// Changes the date range.
  Future<void> onRangeChange(DateTime from, DateTime to) {
    update((ReadingHistoryUiState s) => s.copyWith(from: from, to: to));
    return _fetch();
  }

  /// Reloads after a failure.
  Future<void> retry() => _fetch();

  /// Requests the history; when the user switches metrics quickly only the last answer counts.
  Future<void> _fetch() async {
    final ReadingHistoryUiState current = state;
    final int? officeId = current.officeId;
    if (officeId == null) return;
    final int request = ++_request;
    update((ReadingHistoryUiState s) => s.copyWith(isLoading: true, errorMessage: null));
    try {
      final ReadingHistory history =
          await getReadingHistory.execute(officeId, current.selectedMetric, current.from, current.to);
      if (request != _request) return;
      update((ReadingHistoryUiState s) => s.copyWith(isLoading: false, history: history));
    } catch (error) {
      if (request != _request) return;
      update((ReadingHistoryUiState s) => s.copyWith(
            isLoading: false,
            history: null,
            errorMessage: wellbeingErrorMessage(error, fallback: 'No se pudo cargar el histórico.'),
          ));
    }
  }
}
