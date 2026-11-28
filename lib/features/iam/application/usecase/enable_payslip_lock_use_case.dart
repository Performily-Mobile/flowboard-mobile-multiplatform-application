import 'package:flowboard/features/iam/application/session/payslip_lock_settings.dart';

/// Turns on the protection of the payslips. Making the account safer needs no password.
class EnablePayslipLockUseCase {
  /// Creates the use case.
  const EnablePayslipLockUseCase({required this.settings});

  final PayslipLockSettings settings;

  /// Protects the payslips of the signed-in account.
  Future<void> execute() => settings.save(enabled: true);
}
