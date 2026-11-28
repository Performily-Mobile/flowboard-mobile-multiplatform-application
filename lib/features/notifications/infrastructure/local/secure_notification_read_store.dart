import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/features/notifications/domain/repository/notification_read_store.dart';

/// Keeps the identifiers of the read notices on the device, one list per account, so two people
/// who share a phone keep their own inbox.
class SecureNotificationReadStore implements NotificationReadStore {
  /// Creates the store.
  const SecureNotificationReadStore({required this.storage, required this.currentEmployeeProvider});

  final FlutterSecureStorage storage;
  final CurrentEmployeeProvider currentEmployeeProvider;

  static const String _prefix = 'flowboard.notifications.read.';

  /// The newest read ids kept; older ones belong to notices outside the 60-day window anyway.
  static const int _maxKept = 400;

  String get _key => '$_prefix${currentEmployeeProvider.currentEmployeeId().value}';

  @override
  Future<Set<String>> readIds() async {
    try {
      final String? raw = await storage.read(key: _key);
      if (raw == null) return <String>{};
      return (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  @override
  Future<void> markAsRead(Iterable<String> ids) async {
    final List<String> merged = <String>{...await readIds(), ...ids}.toList();
    final List<String> kept = merged.length > _maxKept ? merged.sublist(merged.length - _maxKept) : merged;
    await storage.write(key: _key, value: jsonEncode(kept));
  }
}
