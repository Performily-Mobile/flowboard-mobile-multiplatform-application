/// Security preferences of each account kept on the device.
abstract class SecurityPreferencesStore {
  /// True when the account [accountKey] asks to verify the identity before showing the payslips;
  /// null when the account never chose.
  Future<bool?> readPayslipLock(String accountKey);

  /// Saves whether the account [accountKey] protects its payslips.
  Future<void> savePayslipLock(String accountKey, {required bool enabled});
}
