import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';

const Object _keep = Object();

/// State of the employee home screen.
class EmployeeHomeUiState {
  /// Creates the state.
  const EmployeeHomeUiState({
    this.home,
    this.isLoading = false,
    this.isRefreshing = false,
    this.isPunching = false,
    this.errorMessage,
    this.snackbarMessage,
  });

  /// Last loaded home, kept while a refresh is in progress.
  final EmployeeHome? home;

  /// True during the first load, when there is nothing to show yet.
  final bool isLoading;

  /// True while a pull-to-refresh or a retry is in progress.
  final bool isRefreshing;

  /// True while a check-in or check-out is being registered.
  final bool isPunching;

  /// Message shown when no section could be loaded.
  final String? errorMessage;

  /// One-time message shown in a snackbar, for example after a punch.
  final String? snackbarMessage;

  /// Copy with the given values replaced.
  EmployeeHomeUiState copyWith({
    Object? home = _keep,
    bool? isLoading,
    bool? isRefreshing,
    bool? isPunching,
    Object? errorMessage = _keep,
    Object? snackbarMessage = _keep,
  }) {
    return EmployeeHomeUiState(
      home: identical(home, _keep) ? this.home : home as EmployeeHome?,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isPunching: isPunching ?? this.isPunching,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      snackbarMessage: identical(snackbarMessage, _keep) ? this.snackbarMessage : snackbarMessage as String?,
    );
  }
}
