import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flowboard/features/iam/domain/repository/security_preferences_store.dart';

/// Keeps the security preferences encrypted on the device, next to the session.
///
/// Each account has its own key, so two people who share a phone keep their own choice.
class SecureSecurityPreferencesStore implements SecurityPreferencesStore {
  /// Creates the store.
  const SecureSecurityPreferencesStore({required this.storage});

  final FlutterSecureStorage storage;

  static const String _prefix = 'flowboard.payslipLock.';

  @override
  Future<bool?> readPayslipLock(String accountKey) async {
    try {
      final String? raw = await storage.read(key: '$_prefix$accountKey');
      if (raw == null) return null;
      return raw == 'true';
    } catch (_) {
      // An unreadable value counts as "never chose", so the payslips stay protected.
      return null;
    }
  }

  @override
  Future<void> savePayslipLock(String accountKey, {required bool enabled}) {
    return storage.write(key: '$_prefix$accountKey', value: enabled.toString());
  }
}
