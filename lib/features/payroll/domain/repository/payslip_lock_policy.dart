/// Port that tells whether the employee chose to verify their identity before seeing the payslips.
///
/// The choice is made in "Cuenta y seguridad" (IAM); Payroll only reads it and is told when it
/// changes, so the Boletas tab locks or unlocks at once.
abstract class PayslipLockPolicy {
  /// True when the payslips must stay hidden until the identity is verified.
  Future<bool> isRequired();

  /// Calls [listener] each time the choice changes.
  void addListener(void Function() listener);

  /// Stops calling [listener].
  void removeListener(void Function() listener);
}
