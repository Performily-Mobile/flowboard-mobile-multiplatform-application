/// Texts of the notifications screen: relative time of each notice and the day groups.
class NotificationFormatters {
  const NotificationFormatters._();

  static const List<String> _shortMonths = <String>[
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  static DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  /// "Ahora", "Hace 5 min", "Hace 2 h", "Hoy" (events without time), "Ayer" or "3 nov".
  static String relativeTime(DateTime at, DateTime now) {
    final DateTime day = _day(at);
    final DateTime today = _day(now);
    final int minutes = now.difference(at).inMinutes.clamp(0, 1 << 31);
    final bool midnight = at.hour == 0 && at.minute == 0 && at.second == 0;
    if (day == today && midnight) return 'Hoy';
    if (day == today && minutes < 1) return 'Ahora';
    if (day == today && minutes < 60) return 'Hace $minutes min';
    if (day == today) return 'Hace ${minutes ~/ 60} h';
    if (day == today.subtract(const Duration(days: 1))) return 'Ayer';
    return '${day.day} ${_shortMonths[day.month - 1]}';
  }

  /// Group of a notice: "Hoy", "Ayer", "Esta semana" or "Anteriores".
  static String group(DateTime at, DateTime now) {
    final DateTime day = _day(at);
    final DateTime today = _day(now);
    if (!day.isBefore(today)) return 'Hoy';
    if (day == today.subtract(const Duration(days: 1))) return 'Ayer';
    if (day.isAfter(today.subtract(const Duration(days: 7)))) return 'Esta semana';
    return 'Anteriores';
  }
}
