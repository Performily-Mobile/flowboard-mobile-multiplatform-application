import 'package:local_auth/local_auth.dart';
import 'package:flowboard/features/payroll/domain/repository/identity_verifier.dart';

/// Verifies the employee with Face ID / Touch ID / fingerprint, or the lock of the device, through
/// `local_auth` (MA-64, MA-06 of the user flow UF-03).
class LocalAuthIdentityVerifier implements IdentityVerifier {
  /// Creates the verifier.
  LocalAuthIdentityVerifier({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;
  bool _unlocked = false;

  static const String _reason = 'Verifica tu identidad para ver tu remuneración y descargar tus boletas.';

  @override
  bool get isUnlocked => _unlocked;

  @override
  Future<IdentityVerification> verify({required bool allowDeviceCredential}) async {
    try {
      // No PIN, pattern or password on the phone: neither option can verify the employee.
      if (!await _auth.isDeviceSupported()) return IdentityVerification.noScreenLock;
      if (!allowDeviceCredential) {
        // The sensor may exist without any fingerprint registered (the emulator starts that way).
        final bool hasSensor = await _auth.canCheckBiometrics;
        final List<BiometricType> enrolled = hasSensor ? await _auth.getAvailableBiometrics() : const <BiometricType>[];
        if (enrolled.isEmpty) return IdentityVerification.unavailable;
      }
      final bool verified = await _auth.authenticate(
        localizedReason: _reason,
        biometricOnly: !allowDeviceCredential,
      );
      _unlocked = verified;
      return verified ? IdentityVerification.verified : IdentityVerification.failed;
    } catch (_) {
      // Cancelled, locked out or not set up: the screen offers to retry or to use the password.
      return IdentityVerification.failed;
    }
  }
}
