import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_offices_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/presentation/state/offices_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/wellbeing_error_messages.dart';

/// View model of the list of spaces with their overall indicator.
class OfficesViewModel extends ViewModel<OfficesUiState> {
  /// Creates the view model; the screen starts the first load.
  OfficesViewModel({required this.getOffices}) : super(const OfficesUiState());

  final GetOfficesUseCase getOffices;
  int _request = 0;

  /// Loads the spaces; the screen calls it on entry and periodically.
  ///
  /// The loading indicator only shows before the first answer: reloads update the list silently
  /// and never replace an error screen with a spinner.
  Future<void> load() => _fetch(manual: false);

  /// Reloads after the user taps "Reintentar", showing the loading indicator again.
  Future<void> retry() => _fetch(manual: true);

  /// Starts a load; only the answer of the latest request is applied.
  Future<void> _fetch({required bool manual}) async {
    final int request = ++_request;
    update((OfficesUiState s) => s.copyWith(
          isLoading: !s.hasLoaded && (manual || s.errorMessage == null),
          errorMessage: manual ? null : s.errorMessage,
        ));
    try {
      final List<OfficeStatus> offices = await getOffices.execute();
      if (request != _request) return;
      update((OfficesUiState s) => s.copyWith(isLoading: false, hasLoaded: true, offices: offices, errorMessage: null));
    } catch (error) {
      if (request != _request) return;
      update((OfficesUiState s) => s.copyWith(
            isLoading: false,
            errorMessage: wellbeingErrorMessage(error, fallback: 'No se pudieron cargar los espacios.'),
          ));
    }
  }
}
