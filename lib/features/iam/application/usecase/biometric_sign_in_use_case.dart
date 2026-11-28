import 'package:flowboard/core/network/api_exception.dart';
import 'package:flowboard/features/iam/application/usecase/sign_in_use_case.dart';
import 'package:flowboard/features/iam/domain/entity/auth_session.dart';
import 'package:flowboard/features/iam/domain/repository/biometric_authenticator.dart';
import 'package:flowboard/features/iam/domain/repository/biometric_credential_store.dart';

/// Fingerprint sign-in, as in the native app: the person turns on "Activar ingreso con huella"
/// once while signing in with the password, confirms the fingerprint, and from then on enters with
/// "Ingresar con huella". Signing out removes the saved credentials.
class BiometricSignInUseCase {
  /// Creates the use case.
  const BiometricSignInUseCase({required this.signIn, required this.store, required this.authenticator});

  final SignInUseCase signIn;
  final BiometricCredentialStore store;
  final BiometricAuthenticator authenticator;

  /// True when the device can read a fingerprint.
  Future<bool> isAvailable() => authenticator.isAvailable();

  /// True when the fingerprint sign-in is already enabled on this device.
  Future<bool> isEnabled() => store.hasCredentials();

  /// Asks for the fingerprint, signs in with [username] and [password] and saves them for the next
  /// sign-ins. Throws [StateError] when the fingerprint is not confirmed; nothing is saved then.
  Future<AuthSession> signInAndEnable({required String username, required String password}) async {
    final bool confirmed = await authenticator.authenticate('Confirma tu huella para usarla en tus próximos ingresos');
    if (!confirmed) throw StateError('No se pudo verificar tu huella. Intenta de nuevo.');
    final AuthSession session = await signIn.execute(username: username, password: password);
    await store.save(BiometricCredentials(username: username.trim(), password: password));
    return session;
  }

  /// Asks for the fingerprint and signs in with the saved credentials.
  ///
  /// When the password changed (401) the saved credentials are removed, so the person signs in
  /// with the new password and enables the fingerprint again.
  Future<AuthSession> execute() async {
    final bool confirmed = await authenticator.authenticate('Usa tu huella para entrar a Flowboard');
    if (!confirmed) throw StateError('No se pudo verificar tu huella. Intenta de nuevo.');
    final BiometricCredentials? credentials = await store.read();
    if (credentials == null) {
      throw StateError('Ingresa con tu contraseña para activar de nuevo el ingreso con huella.');
    }
    try {
      return await signIn.execute(username: credentials.username, password: credentials.password);
    } on ApiException catch (error) {
      if (error.statusCode == 401) await store.clear();
      rethrow;
    }
  }
}
