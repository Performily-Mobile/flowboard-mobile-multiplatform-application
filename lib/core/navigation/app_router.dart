import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_background.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/navigation/appearance_page.dart';
import 'package:flowboard/core/navigation/feature_route_registry.dart';
import 'package:flowboard/core/navigation/more_page.dart';
import 'package:flowboard/core/navigation/pending_feature_page.dart';
import 'package:flowboard/core/navigation/restricted_access_page.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/core/session/user_role.dart';

/// Builds the page of every route.
///
/// The bounded contexts resolve their own routes through the [FeatureRouteRegistry]; routes not
/// integrated yet show a temporary screen. Every page is painted over the glass background.
class AppRouter {
  const AppRouter._();

  static const Map<String, String> _pendingTitles = <String, String>{
    AppRoutes.panel: 'Panel',
    AppRoutes.home: 'Inicio',
    AppRoutes.employees: 'Personal',
    AppRoutes.requests: 'Solicitudes',
    AppRoutes.attendance: 'Asistencia',
    AppRoutes.payslips: 'Boletas',
    AppRoutes.myProfile: 'Mi perfil',
    AppRoutes.organization: 'Organización',
    AppRoutes.payroll: 'Boletas y pagos',
    AppRoutes.wellbeing: 'Bienestar',
    AppRoutes.benefits: 'Beneficios',
    AppRoutes.myBenefits: 'Mis beneficios',
    AppRoutes.myVacationBalance: 'Mi saldo de vacaciones',
    AppRoutes.requestTypes: 'Tipos de solicitud',
    AppRoutes.account: 'Cuenta y seguridad',
    AppRoutes.attendanceAreaReport: 'Asistencia por área',
    AppRoutes.vacationBalances: 'Saldos de vacaciones',
    AppRoutes.reviewRequest: 'Revisar solicitud',
  };

  /// Creates the route for [settings].
  ///
  /// Routes are untyped so a page can close with a result (for example the id of a new record);
  /// callers push them without a type argument and read the result as an [Object].
  /// Screens only HR staff can open. An employee who reaches one (an old link, a notification)
  /// sees the restricted access page instead of someone else's data.
  static const Set<String> _hrOnly = <String>{
    AppRoutes.panel,
    AppRoutes.employees,
    AppRoutes.organization,
    AppRoutes.payroll,
    AppRoutes.wellbeing,
    AppRoutes.benefits,
    AppRoutes.requestTypes,
    AppRoutes.attendanceAreaReport,
    AppRoutes.vacationBalances,
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = _isRestricted(settings.name)
        ? const RestrictedAccessPage()
        : getIt<FeatureRouteRegistry>().resolve(settings) ?? _corePage(settings);
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (BuildContext context) => GlassBackground(child: page),
    );
  }

  static bool _isRestricted(String? name) {
    if (name == null || !_hrOnly.contains(name)) return false;
    try {
      return getIt<CurrentEmployeeProvider>().currentRole() == UserRole.employee;
    } catch (_) {
      return false;
    }
  }

  static Widget _corePage(RouteSettings settings) {
    final String? name = settings.name;
    if (name == AppRoutes.more) return const MorePage();
    if (name == AppRoutes.appearance) return const AppearancePage();
    if (name == AppRoutes.pendingFeature) {
      return PendingFeaturePage(title: settings.arguments as String? ?? 'Sección');
    }
    if (name != null && _pendingTitles.containsKey(name)) {
      return PendingFeaturePage(title: _pendingTitles[name]!);
    }
    return const PendingFeaturePage(title: 'Flowboard');
  }
}
