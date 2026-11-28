import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flowboard/features/iam/domain/repository/biometric_credential_store.dart';

/// Keeps the fingerprint sign-in credentials in the encrypted storage of the device (Android
/// Keystore, iOS Keychain). They are only read after the fingerprint is confirmed.
class SecureBiometricCredentialStore implements BiometricCredentialStore {
  /// Creates the store.
  const SecureBiometricCredentialStore({required this.storage});

  final FlutterSecureStorage storage;

  static const String _usernameKey = 'flowboard.biometric.username';
  static const String _passwordKey = 'flowboard.biometric.password';

  @override
  Future<bool> hasCredentials() async {
    try {
      return await storage.containsKey(key: _usernameKey) && await storage.containsKey(key: _passwordKey);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<BiometricCredentials?> read() async {
    final String? username = await storage.read(key: _usernameKey);
    final String? password = await storage.read(key: _passwordKey);
    if (username == null || password == null) return null;
    return BiometricCredentials(username: username, password: password);
  }

  @override
  Future<void> save(BiometricCredentials credentials) async {
    await storage.write(key: _usernameKey, value: credentials.username);
    await storage.write(key: _passwordKey, value: credentials.password);
  }

  @override
  Future<void> clear() async {
    await storage.delete(key: _usernameKey);
    await storage.delete(key: _passwordKey);
  }
}
