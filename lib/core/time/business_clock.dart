/// Clock of the company, in Lima time (UTC-5, Peru has no daylight saving).
///
/// The backend registers the punches with its own clock in Lima time, so "today" must be the day
/// in Lima even when the phone is set to another time zone (an emulator starts in UTC). Otherwise
/// a punch made at 11 p.m. would be saved on one day and searched on the next.
abstract final class BusinessClock {
  /// Offset of Lima from UTC.
  static const Duration utcOffset = Duration(hours: -5);

  /// Current date and time in Lima, as a local date and time.
  static DateTime now() {
    final DateTime lima = DateTime.now().toUtc().add(utcOffset);
    return DateTime(lima.year, lima.month, lima.day, lima.hour, lima.minute, lima.second, lima.millisecond);
  }

  /// Current day in Lima, at midnight.
  static DateTime today() {
    final DateTime current = now();
    return DateTime(current.year, current.month, current.day);
  }
}
