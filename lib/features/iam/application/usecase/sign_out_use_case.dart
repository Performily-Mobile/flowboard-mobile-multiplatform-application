import 'package:flowboard/features/iam/application/session/session_manager.dart';
import 'package:flowboard/features/iam/domain/repository/biometric_credential_store.dart';
import 'package:flowboard/features/iam/domain/repository/iam_repository.dart';

/// Signs out: revokes the token on the backend and ends the session on the device.
class SignOutUseCase {
  /// Creates the use case.
  const SignOutUseCase({required this.repository, required this.sessionManager, this.biometricStore});

  final IamRepository repository;
  final SessionManager sessionManager;

  /// Saved fingerprint sign-in, removed with the session as in the native app.
  final BiometricCredentialStore? biometricStore;

  /// Signs out; the session always ends on the device, even when the backend cannot be reached.
  Future<void> execute() async {
    try {
      await repository.signOut();
    } on Exception {
      // The token expires by itself on the backend; the device must not keep it.
    } finally {
      try {
        await biometricStore?.clear();
      } catch (_) {
        // A storage failure must not keep the person signed in.
      }
      await sessionManager.end();
    }
  }
}
