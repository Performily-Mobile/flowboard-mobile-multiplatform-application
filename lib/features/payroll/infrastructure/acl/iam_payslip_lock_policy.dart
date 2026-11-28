import 'package:flowboard/features/iam/application/session/payslip_lock_settings.dart';
import 'package:flowboard/features/payroll/domain/repository/payslip_lock_policy.dart';

/// Anti-corruption layer that reads the protection of the payslips from IAM.
class IamPayslipLockPolicy implements PayslipLockPolicy {
  /// Creates the policy.
  const IamPayslipLockPolicy({required this.settings});

  final PayslipLockSettings settings;

  @override
  Future<bool> isRequired() => settings.isEnabled();

  @override
  void addListener(void Function() listener) => settings.addListener(listener);

  @override
  void removeListener(void Function() listener) => settings.removeListener(listener);
}
