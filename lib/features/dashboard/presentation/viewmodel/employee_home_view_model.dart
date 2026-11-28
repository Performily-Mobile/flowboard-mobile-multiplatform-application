import 'package:flowboard/core/network/api_exception.dart';
import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/dashboard/application/usecase/get_employee_home_use_case.dart';
import 'package:flowboard/features/dashboard/application/usecase/register_home_punch_use_case.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/presentation/state/employee_home_ui_state.dart';

/// Holds the state of the employee home, reloads it on demand and registers punches.
class EmployeeHomeViewModel extends ViewModel<EmployeeHomeUiState> {
  /// Creates the view model.
  EmployeeHomeViewModel({required this.getEmployeeHome, required this.registerPunch})
      : super(const EmployeeHomeUiState());

  final GetEmployeeHomeUseCase getEmployeeHome;
  final RegisterHomePunchUseCase registerPunch;

  static const String _noDataMessage = 'No se pudo cargar tu inicio. Revisa tu conexión e inténtalo de nuevo.';

  bool _loading = false;

  /// Loads the home when the tab is entered.
  ///
  /// The first time it shows the loading skeleton; afterwards it updates without blocking the screen.
  Future<void> load() => _fetch(isRefresh: false);

  /// Reloads the home after a pull-to-refresh, a retry or a return from another screen.
  Future<void> refresh() => _fetch(isRefresh: true);

  /// Registers the next punch of today and reloads the home.
  ///
  /// Returns true when the punch was saved, so the screen can confirm it with a haptic.
  Future<bool> punch() async {
    final WorkdayPunch? next = state.home?.attendance?.today.nextPunch;
    if (next == null || state.isPunching) return false;
    update((EmployeeHomeUiState s) => s.copyWith(isPunching: true));
    try {
      await registerPunch.execute(next);
      update((EmployeeHomeUiState s) => s.copyWith(
            isPunching: false,
            snackbarMessage: next == WorkdayPunch.checkIn ? 'Entrada registrada.' : 'Salida registrada.',
          ));
      await refresh();
      return true;
    } catch (error) {
      update((EmployeeHomeUiState s) => s.copyWith(isPunching: false, snackbarMessage: _punchError(error)));
      return false;
    }
  }

  /// Clears the snackbar message once it was shown.
  void consumeMessage() => update((EmployeeHomeUiState s) => s.copyWith(snackbarMessage: null));

  /// Fetches the home unless a request is already running.
  Future<void> _fetch({required bool isRefresh}) async {
    if (_loading) return;
    _loading = true;
    update((EmployeeHomeUiState s) => s.copyWith(
          isLoading: !isRefresh && s.home == null,
          isRefreshing: isRefresh,
          errorMessage: null,
        ));
    final EmployeeHome home = await getEmployeeHome.execute();
    _loading = false;
    update((EmployeeHomeUiState s) => s.copyWith(
          home: home,
          isLoading: false,
          isRefreshing: false,
          errorMessage: home.hasNoData ? _noDataMessage : null,
        ));
  }

  /// Message for a punch that could not be registered.
  static String _punchError(Object error) {
    if (error is ApiException && error.statusCode == null && error.code == null) {
      return 'No se pudo conectar con el servidor.';
    }
    return 'No se pudo registrar la marcación. Inténtalo de nuevo.';
  }
}
