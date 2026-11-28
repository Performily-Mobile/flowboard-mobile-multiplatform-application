import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslip_download_link_use_case.dart';
import 'package:flowboard/features/payroll/application/usecase/get_my_payslips_use_case.dart';
import 'package:flowboard/features/payroll/application/usecase/unlock_my_payslips_use_case.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip_download_link.dart';
import 'package:flowboard/features/payroll/domain/repository/identity_verifier.dart';
import 'package:flowboard/features/payroll/presentation/state/my_payslips_ui_state.dart';
import 'package:flowboard/features/payroll/presentation/viewmodel/payroll_error_messages.dart';

/// View model of "Mis boletas" of the employee (MA-64, MA-65, US41, US42).
///
/// The payslips stay hidden until the employee verifies their identity (UF-03), unless the
/// protection was turned off in "Cuenta y seguridad"; then the published payslips of the selected
/// year are listed and each one can be downloaded. A change of that choice applies at once.
class MyPayslipsViewModel extends ViewModel<MyPayslipsUiState> {
  /// Creates the view model; it loads the payslips at once when they were already unlocked or the
  /// protection is off.
  MyPayslipsViewModel({
    required this.unlockMyPayslips,
    required this.getMyPayslips,
    required this.getDownloadLink,
    DateTime? today,
  }) : super(_initialState(today ?? DateTime.now(), unlockMyPayslips.isUnlocked)) {
    unlockMyPayslips.policy.addListener(_onLockPolicyChanged);
    if (state.isLocked) {
      _applyLockPolicy();
    } else {
      load();
    }
  }

  final UnlockMyPayslipsUseCase unlockMyPayslips;
  final GetMyPayslipsUseCase getMyPayslips;
  final GetMyPayslipDownloadLinkUseCase getDownloadLink;

  /// Years offered in the chips of MA-65: the current one and the two before it.
  static const int _yearsShown = 3;

  int _request = 0;

  static MyPayslipsUiState _initialState(DateTime today, bool unlocked) {
    return MyPayslipsUiState(
      isLocked: !unlocked,
      isCheckingLock: !unlocked,
      selectedYear: today.year,
      years: <int>[for (int i = 0; i < _yearsShown; i++) today.year - i],
    );
  }

  void _onLockPolicyChanged() => _applyLockPolicy();

  /// Locks or unlocks the list according to the protection chosen by the employee.
  Future<void> _applyLockPolicy() async {
    final bool required = await unlockMyPayslips.isLockRequired();
    if (required) {
      update((MyPayslipsUiState s) => s.copyWith(
            isCheckingLock: false,
            isLocked: true,
            payslips: s.isLocked ? null : const <Payslip>[],
            lockMessage: s.isLocked ? s.lockMessage : null,
          ));
      return;
    }
    final bool wasLocked = state.isLocked;
    update((MyPayslipsUiState s) => s.copyWith(isCheckingLock: false, isLocked: false));
    if (wasLocked) load();
  }

  @override
  void dispose() {
    unlockMyPayslips.policy.removeListener(_onLockPolicyChanged);
    super.dispose();
  }

  /// "Desbloquear con huella" ([withPassword] false) or "Usar contraseña" ([withPassword] true).
  Future<void> unlock({required bool withPassword}) async {
    if (state.isVerifying) return;
    update((MyPayslipsUiState s) => s.copyWith(isVerifying: true, lockMessage: null));
    final IdentityVerification result = await unlockMyPayslips.execute(withPassword: withPassword);
    switch (result) {
      case IdentityVerification.verified:
        update((MyPayslipsUiState s) => s.copyWith(isVerifying: false, isLocked: false));
        load();
      case IdentityVerification.failed:
        update((MyPayslipsUiState s) => s.copyWith(
              isVerifying: false,
              lockMessageIsError: true,
              lockMessage: withPassword
                  ? 'No pudimos verificar tu identidad. Inténtalo de nuevo.'
                  : 'No pudimos verificar tu huella. Reintenta o usa el PIN de tu teléfono.',
            ));
      case IdentityVerification.unavailable:
        update((MyPayslipsUiState s) => s.copyWith(
              isVerifying: false,
              preferPassword: true,
              lockMessageIsError: false,
              lockMessage: 'Tu teléfono no tiene una huella registrada. Entra con el PIN, patrón o contraseña '
                  'con que lo desbloqueas.',
            ));
      case IdentityVerification.noScreenLock:
        update((MyPayslipsUiState s) => s.copyWith(
              isVerifying: false,
              preferPassword: true,
              lockMessageIsError: false,
              lockMessage: 'Tu teléfono no tiene bloqueo de pantalla. Configura un PIN o contraseña en '
                  'Ajustes > Seguridad y vuelve a intentarlo.',
            ));
    }
  }

  /// Loads the payslips of the selected year; an answer of an older request is ignored.
  Future<void> load() async {
    final int request = ++_request;
    update((MyPayslipsUiState s) => s.copyWith(isLoading: true, errorMessage: null));
    try {
      final List<Payslip> payslips = await getMyPayslips.execute(state.selectedYear);
      if (request != _request) return;
      update((MyPayslipsUiState s) => s.copyWith(isLoading: false, payslips: payslips));
    } catch (error) {
      if (request != _request) return;
      update((MyPayslipsUiState s) => s.copyWith(
            isLoading: false,
            errorMessage: payrollMessage(error, PayrollAction.load, 'No se pudieron cargar tus boletas.'),
          ));
    }
  }

  /// Selects the [year] chip and loads its payslips.
  void onYearSelected(int year) {
    if (year == state.selectedYear) return;
    update((MyPayslipsUiState s) => s.copyWith(selectedYear: year, payslips: const <Payslip>[]));
    load();
  }

  /// Asks the temporary link of [payslip] and reports it: "Boleta de agosto 2026 descargada · Abrir".
  Future<void> download(Payslip payslip) async {
    if (state.downloadingId != null) return;
    update((MyPayslipsUiState s) => s.copyWith(downloadingId: payslip.id));
    try {
      final PayslipDownloadLink link = await getDownloadLink.execute(payslip.id);
      update((MyPayslipsUiState s) => s.copyWith(
            downloadingId: null,
            snackbar: PayslipsSnackbar(
              message: 'Boleta de ${payslip.period.inlineLabel} descargada',
              openUrl: link.downloadUrl,
            ),
          ));
    } catch (error) {
      update((MyPayslipsUiState s) => s.copyWith(
            downloadingId: null,
            snackbar: PayslipsSnackbar(
              message: payrollMessage(error, PayrollAction.download, 'No se pudo descargar la boleta.'),
            ),
          ));
    }
  }

  /// Filters the list with the text of the search box.
  void onQueryChange(String query) => update((MyPayslipsUiState s) => s.copyWith(query: query));

  /// Clears the snackbar once it was shown.
  void onSnackbarShown() => update((MyPayslipsUiState s) => s.copyWith(snackbar: null));
}
