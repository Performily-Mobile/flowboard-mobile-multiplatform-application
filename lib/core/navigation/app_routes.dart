/// Route names of the app.
///
/// Names have a single segment so a nested [Navigator] can open them as its initial route.
class AppRoutes {
  const AppRoutes._();

  static const String panel = '/panel';
  static const String home = '/home';
  static const String employees = '/employees';
  static const String requests = '/requests';
  static const String attendance = '/attendance';
  static const String payslips = '/payslips';
  static const String more = '/more';
  static const String myProfile = '/my-profile';

  static const String organization = '/organization';
  static const String payroll = '/payroll';
  static const String wellbeing = '/wellbeing';
  static const String benefits = '/benefits';
  static const String myBenefits = '/my-benefits';
  static const String myVacationBalance = '/my-vacation-balance';
  static const String requestTypes = '/request-types';
  static const String myRequests = '/my-requests';
  static const String myAttendance = '/my-attendance';
  static const String account = '/account';

  /// Background and motion effects; both roles open it from "Más".
  static const String appearance = '/appearance';
  static const String notifications = '/notifications';

  /// Reports and detail screens opened from the dashboard; their bounded contexts register them.
  static const String attendanceAreaReport = '/attendance-area-report';
  static const String vacationBalances = '/vacation-balances';

  /// Review of a pending request; receives the request identifier as the route argument.
  static const String reviewRequest = '/review-request';

  /// Screens of other bounded contexts opened from the employee home; their contexts register them.
  static const String newRequest = '/new-request';

  /// Detail of one of the viewer's requests; receives the request identifier as the route argument.
  static const String requestDetail = '/request-detail';
  static const String myRecord = '/my-record';
  static const String organizationChart = '/organization-chart';

  /// Temporary screen; receives the title as the route argument.
  static const String pendingFeature = '/pending';
}
