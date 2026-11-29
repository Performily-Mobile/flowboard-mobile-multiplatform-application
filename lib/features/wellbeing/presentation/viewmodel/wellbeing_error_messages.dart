import 'package:flowboard/core/network/api_exception.dart';

/// Spanish text of an error of the Wellbeing context.
///
/// For VALIDATION_ERROR and BUSINESS_RULE_VIOLATION the backend sends the concrete reason in the
/// details; when there is no dedicated text that reason is used and, as a last resort, [fallback].
String wellbeingErrorMessage(Object error, {required String fallback}) {
  if (error is ArgumentError) return error.message?.toString() ?? fallback;
  if (error is! ApiException) return fallback;
  final String? details = (error.details?.trim().isEmpty ?? true) ? null : error.details;
  return switch (error.code) {
    'OFFICE_CONFLICT' => 'Ya existe un espacio con este nombre.',
    'OFFICE_NOT_FOUND' => 'Este espacio ya no existe.',
    'DEVICE_NOT_FOUND' => 'Ese código no existe en el inventario.',
    'DEVICE_CONFLICT' => _deviceConflictMessage(details),
    'BUSINESS_RULE_VIOLATION' => _businessRuleMessage(details) ?? fallback,
    'VALIDATION_ERROR' => details ?? fallback,
    _ => error.message.trim().isEmpty ? fallback : error.message,
  };
}

/// Message for a device already linked; names the space when the details include it.
String _deviceConflictMessage(String? details) {
  const String marker = 'is already linked to ';
  final int start = details?.indexOf(marker) ?? -1;
  final String office = start < 0 ? '' : details!.substring(start + marker.length).trim();
  return office.isEmpty
      ? 'Este dispositivo ya está vinculado a otro espacio.'
      : 'Este dispositivo ya está vinculado a $office.';
}

/// Spanish text of the known business rules, the raw reason when unknown, or null without one.
String? _businessRuleMessage(String? details) {
  if (details == null) return null;
  if (details.contains('active offices')) return 'Solo se pueden vincular dispositivos a espacios activos.';
  if (details.contains('not linked to this office')) return 'Ese dispositivo no está vinculado a este espacio.';
  return details;
}
