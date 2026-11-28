/// Identifiers of the notices the signed-in employee already read, kept on the device.
abstract class NotificationReadStore {
  /// Identifiers already read.
  Future<Set<String>> readIds();

  /// Adds [ids] to the ones already read.
  Future<void> markAsRead(Iterable<String> ids);
}
