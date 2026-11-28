/// Port that asks the device to confirm the fingerprint (or face) of the person.
abstract class BiometricAuthenticator {
  /// True when the device has a sensor and at least one fingerprint or face registered.
  Future<bool> isAvailable();

  /// Shows the system prompt with [reason]; true when the person was recognized.
  Future<bool> authenticate(String reason);
}
