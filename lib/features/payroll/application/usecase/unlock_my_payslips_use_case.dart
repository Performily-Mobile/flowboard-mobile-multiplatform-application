import 'package:flowboard/features/payroll/domain/repository/identity_verifier.dart';
import 'package:flowboard/features/payroll/domain/repository/payslip_lock_policy.dart';

/// Unlocks the payslips of the employee after verifying their identity (MA-64, US41).
///
/// The employee can turn the protection off in "Cuenta y seguridad"; then nothing is asked.
class UnlockMyPayslipsUseCase {
  /// Creates the use case.
  const UnlockMyPayslipsUseCase({required this.verifier, required this.policy});

  final IdentityVerifier verifier;
  final PayslipLockPolicy policy;

  /// True when the payslips were already unlocked in this session.
  bool get isUnlocked => verifier.isUnlocked;

  /// True when the payslips must be unlocked before showing them: the protection is on and the
  /// identity was not verified yet in this session.
  Future<bool> isLockRequired() async => !verifier.isUnlocked && await policy.isRequired();

  /// Verifies with biometrics, or with the device password when [withPassword] is true.
  Future<IdentityVerification> execute({required bool withPassword}) =>
      verifier.verify(allowDeviceCredential: withPassword);
}
