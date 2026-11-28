import 'package:local_auth/local_auth.dart';
import 'package:flowboard/features/iam/domain/repository/biometric_authenticator.dart';

/// Fingerprint check of the sign-in with the local_auth plugin. Only biometrics count here: the
/// phone PIN must not open someone's Flowboard account.
class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  /// Creates the authenticator.
  LocalAuthBiometricAuthenticator({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported() || !await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } catch (_) {
      // Cancelled, locked out or not set up.
      return false;
    }
  }
}
