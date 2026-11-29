import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';

const Object _keep = Object();

/// State of the list of spaces.
///
/// [hasLoaded] is true after the first answer of the backend, even when the list is empty, and
/// [errorMessage] with spaces on screen means the data shown is stale.
class OfficesUiState {
  /// Creates the state.
  const OfficesUiState({
    this.isLoading = false,
    this.hasLoaded = false,
    this.offices = const <OfficeStatus>[],
    this.errorMessage,
  });

  final bool isLoading;
  final bool hasLoaded;
  final List<OfficeStatus> offices;
  final String? errorMessage;

  /// Copy with the given values replaced.
  OfficesUiState copyWith({
    bool? isLoading,
    bool? hasLoaded,
    List<OfficeStatus>? offices,
    Object? errorMessage = _keep,
  }) {
    return OfficesUiState(
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      offices: offices ?? this.offices,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
    );
  }
}
