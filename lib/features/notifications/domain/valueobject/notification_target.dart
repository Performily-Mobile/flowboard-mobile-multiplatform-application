/// Screen a notice opens when it is tapped.
sealed class NotificationTarget {
  const NotificationTarget();
}

/// Detail of one of the employee's requests.
class RequestNotificationTarget extends NotificationTarget {
  /// Creates the target of the request [requestId].
  const RequestNotificationTarget(this.requestId);

  final int requestId;
}

/// List of requests waiting for the employee's approval.
class PendingApprovalsNotificationTarget extends NotificationTarget {
  /// Creates the target.
  const PendingApprovalsNotificationTarget();
}

/// Review screen of one request of the HR inbox, where it is approved, rejected or returned.
class ReviewRequestNotificationTarget extends NotificationTarget {
  /// Creates the target of the request [requestId].
  const ReviewRequestNotificationTarget(this.requestId);

  final int requestId;
}

/// The Boletas tab, where the payslip [payslipId] is listed. It goes through the tab so the
/// payslip protection (fingerprint or PIN) still applies.
class PayslipNotificationTarget extends NotificationTarget {
  /// Creates the target of the payslip [payslipId].
  const PayslipNotificationTarget(this.payslipId);

  final int payslipId;
}

/// The employee's benefits.
class MyBenefitsNotificationTarget extends NotificationTarget {
  /// Creates the target.
  const MyBenefitsNotificationTarget();
}
