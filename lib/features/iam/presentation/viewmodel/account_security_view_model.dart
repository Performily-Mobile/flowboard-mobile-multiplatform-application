import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/iam/application/session/payslip_lock_settings.dart';
import 'package:flowboard/features/iam/application/session/session_manager.dart';
import 'package:flowboard/features/iam/application/usecase/disable_payslip_lock_use_case.dart';
import 'package:flowboard/features/iam/application/usecase/enable_payslip_lock_use_case.dart';
import 'package:flowboard/features/iam/application/usecase/sign_out_use_case.dart';
import 'package:flowboard/features/iam/domain/entity/auth_session.dart';
import 'package:flowboard/features/iam/domain/valueobject/account_role.dart';
import 'package:flowboard/features/iam/presentation/state/account_security_ui_state.dart';
import 'package:flowboard/features/iam/presentation/viewmodel/iam_error_messages.dart';

/// Handles the account and security screen: profile, protection of the payslips, preferences and
/// sign out.
class AccountSecurityViewModel extends ViewModel<AccountSecurityUiState> {
  /// Creates the view model with the data of the current session and reads the protection of the
  /// payslips.
  AccountSecurityViewModel({
    required this.signOut,
    required SessionManager sessionManager,
    required this.payslipLockSettings,
    required this.enablePayslipLock,
    required this.disablePayslipLock,
  }) : super(_initialState(sessionManager.current)) {
    // Every screen with the switch has its own view model, so each one listens to the shared
    // settings: changing the protection in one place updates the others at once.
    payslipLockSettings.addListener(_loadPayslipLock);
    _loadPayslipLock();
  }

  final SignOutUseCase signOut;
  final PayslipLockSettings payslipLockSettings;
  final EnablePayslipLockUseCase enablePayslipLock;
  final DisablePayslipLockUseCase disablePayslipLock;

  static AccountSecurityUiState _initialState(AuthSession? session) {
    return AccountSecurityUiState(
      username: session?.username ?? '',
      role: session?.role ?? AccountRole.employee,
    );
  }

  Future<void> _loadPayslipLock() async {
    final bool enabled = await payslipLockSettings.isEnabled();
    update((AccountSecurityUiState s) => s.copyWith(payslipLockEnabled: enabled, isLoadingPayslipLock: false));
  }

  @override
  void dispose() {
    payslipLockSettings.removeListener(_loadPayslipLock);
    super.dispose();
  }

  /// Opens [dialog]; [AccountDialog.none] closes the open one.
  void openDialog(AccountDialog dialog) =>
      update((AccountSecurityUiState s) => s.copyWith(activeDialog: dialog, errorMessage: null));

  void closeDialog() => update((AccountSecurityUiState s) => s.copyWith(
        activeDialog: AccountDialog.none,
        errorMessage: null,
        password: '',
        isPasswordVisible: false,
        passwordError: null,
      ));

  /// Switch of "Proteger mis boletas": turning it on is immediate; turning it off asks for the
  /// Flowboard password first.
  Future<void> onPayslipLockChanged(bool enabled) async {
    if (state.isSavingPayslipLock || enabled == state.payslipLockEnabled) return;
    if (!enabled) {
      update((AccountSecurityUiState s) => s.copyWith(
            activeDialog: AccountDialog.disablePayslipLock,
            password: '',
            isPasswordVisible: false,
            passwordError: null,
          ));
      return;
    }
    update((AccountSecurityUiState s) => s.copyWith(isSavingPayslipLock: true));
    try {
      await enablePayslipLock.execute();
      update((AccountSecurityUiState s) => s.copyWith(
            isSavingPayslipLock: false,
            payslipLockEnabled: true,
            snackbarMessage: 'Tus boletas volverán a pedir tu huella o PIN.',
          ));
    } catch (_) {
      update((AccountSecurityUiState s) => s.copyWith(
            isSavingPayslipLock: false,
            snackbarMessage: 'No se pudo guardar el cambio. Inténtalo de nuevo.',
          ));
    }
  }

  void onPasswordChange(String value) =>
      update((AccountSecurityUiState s) => s.copyWith(password: value, passwordError: null));

  void togglePasswordVisibility() =>
      update((AccountSecurityUiState s) => s.copyWith(isPasswordVisible: !s.isPasswordVisible));

  /// "Desactivar" of the password dialog: checks the password and turns off the protection.
  Future<void> confirmDisablePayslipLock() async {
    if (state.isSavingPayslipLock) return;
    update((AccountSecurityUiState s) => s.copyWith(isSavingPayslipLock: true, passwordError: null));
    try {
      await disablePayslipLock.execute(password: state.password);
      update((AccountSecurityUiState s) => s.copyWith(
            isSavingPayslipLock: false,
            payslipLockEnabled: false,
            activeDialog: AccountDialog.none,
            password: '',
            isPasswordVisible: false,
            snackbarMessage: 'Tus boletas ya no pedirán verificación.',
          ));
    } catch (error) {
      update((AccountSecurityUiState s) => s.copyWith(
            isSavingPayslipLock: false,
            passwordError: iamErrorMessage(error, IamAction.verifyPassword, 'No se pudo verificar tu contraseña.'),
          ));
    }
  }

  /// Clears the message once it was shown.
  void consumeMessage() => update((AccountSecurityUiState s) => s.copyWith(snackbarMessage: null));

  /// Signs out; the app goes back to the login when the session ends.
  Future<void> confirmSignOut() async {
    if (state.isSigningOut) return;
    update((AccountSecurityUiState s) => s.copyWith(activeDialog: AccountDialog.none, isSigningOut: true));
    try {
      await signOut.execute();
    } catch (error) {
      update((AccountSecurityUiState s) => s.copyWith(
            isSigningOut: false,
            errorMessage: iamErrorMessage(error, IamAction.signOut, 'No se pudo cerrar la sesión.'),
          ));
    }
  }
}
