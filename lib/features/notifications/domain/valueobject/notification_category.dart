/// Kind of notice, which decides its icon and color.
enum NotificationCategory {
  /// A change in one of the employee's own requests.
  request,

  /// Requests waiting for the employee's approval, when they lead a team.
  approval,

  /// A published, paid or observed payslip.
  payslip,

  /// A benefit assigned, about to expire or delivered.
  benefit,
}
