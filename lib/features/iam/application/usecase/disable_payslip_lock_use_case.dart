import 'package:flowboard/features/iam/application/session/payslip_lock_settings.dart';
import 'package:flowboard/features/iam/application/session/session_manager.dart';
import 'package:flowboard/features/iam/domain/entity/auth_session.dart';
import 'package:flowboard/features/iam/domain/repository/iam_repository.dart';

/// Turns off the protection of the payslips after checking the Flowboard password.
///
/// Anyone holding the unlocked phone could switch it off, so the password of the account is asked
/// again and checked with the backend, signing in with the e-mail of the current session.
class DisablePayslipLockUseCase {
  /// Creates the use case.
  const DisablePayslipLockUseCase({
    required this.repository,
    required this.sessionManager,
    required this.settings,
  });

  final IamRepository repository;
  final SessionManager sessionManager;
  final PayslipLockSettings settings;

  /// Checks [password] and stops protecting the payslips.
  ///
  /// Throws [ArgumentError] when the password is blank and an `ApiException` with status 401 when
  /// it is wrong.
  Future<void> execute({required String password}) async {
    if (password.isEmpty) throw ArgumentError('Ingresa tu contraseña de Flowboard.');
    final AuthSession? current = sessionManager.current;
    if (current == null) throw StateError('No hay una sesión iniciada.');

    final AuthSession verified = await repository.signIn(username: current.username, password: password);
    if (verified.employeeId != current.employeeId) {
      throw StateError('La contraseña no corresponde a esta cuenta.');
    }
    // The check opened a new session in the backend; it replaces the current one, so the app keeps
    // a valid token even if the backend allows a single session per account.
    await sessionManager.start(verified);
    await settings.save(enabled: false);
  }
}
