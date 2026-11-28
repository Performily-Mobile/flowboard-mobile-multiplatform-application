import 'package:flutter/foundation.dart';
import 'package:flowboard/features/iam/application/session/session_manager.dart';
import 'package:flowboard/features/iam/domain/entity/auth_session.dart';
import 'package:flowboard/features/iam/domain/repository/security_preferences_store.dart';

/// Whether the signed-in account asks to verify the identity (fingerprint or phone PIN) before
/// showing its payslips.
///
/// The protection is on by default. It tells its listeners when it changes, so the Boletas tab
/// locks or unlocks at once when the choice is changed in "Cuenta y seguridad".
class PayslipLockSettings extends ChangeNotifier {
  /// Creates the settings.
  PayslipLockSettings({required this.store, required this.sessionManager});

  final SecurityPreferencesStore store;
  final SessionManager sessionManager;

  /// Value used when the account never chose: the payslips are protected.
  static const bool defaultEnabled = true;

  final Map<String, bool> _cache = <String, bool>{};

  /// True when the payslips of the signed-in account are protected.
  Future<bool> isEnabled() async {
    final String? key = _accountKey;
    if (key == null) return defaultEnabled;
    final bool? cached = _cache[key];
    if (cached != null) return cached;
    final bool enabled = await store.readPayslipLock(key) ?? defaultEnabled;
    _cache[key] = enabled;
    return enabled;
  }

  /// Saves the choice of the signed-in account and tells the listeners.
  Future<void> save({required bool enabled}) async {
    final String? key = _accountKey;
    if (key == null) throw StateError('No hay una sesión iniciada.');
    await store.savePayslipLock(key, enabled: enabled);
    _cache[key] = enabled;
    notifyListeners();
  }

  String? get _accountKey {
    final AuthSession? session = sessionManager.current;
    return session == null ? null : '${session.employeeId.value}';
  }
}
