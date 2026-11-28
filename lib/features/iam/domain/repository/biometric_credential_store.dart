/// Credentials saved for the fingerprint sign-in, kept encrypted on the device.
abstract class BiometricCredentialStore {
  /// True when the fingerprint sign-in is enabled on this device.
  Future<bool> hasCredentials();

  /// The saved e-mail and password; null when there are none.
  Future<BiometricCredentials?> read();

  /// Saves the credentials of the account that enabled the fingerprint sign-in.
  Future<void> save(BiometricCredentials credentials);

  /// Removes the saved credentials (sign out, wrong password, turned off).
  Future<void> clear();
}

/// E-mail and password of the fingerprint sign-in.
class BiometricCredentials {
  /// Creates the credentials.
  const BiometricCredentials({required this.username, required this.password});

  final String username;
  final String password;
}
