import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/navigation/tab_switcher.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/presentation/state/employee_home_ui_state.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_accent.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_formatters.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_metric_card.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_section.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_skeleton.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_alert_item.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_formatters.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_request_item.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/workday_card.dart';
import 'package:flowboard/features/dashboard/presentation/viewmodel/employee_home_view_model.dart';
import 'package:flowboard/core/time/business_clock.dart';

/// Home of the employee: today's workday, what needs attention, the indicators of the month, the
/// recent requests, the latest payslip and quick actions.
///
/// The content follows the priority of use: punching first, then pending actions, then summaries.
/// Cards that match a tab switch tabs; other screens open on top of the home so that "back" returns
/// to it. Pulling down reloads the data.
class EmployeeHomeScreen extends StatefulWidget {
  /// Creates the screen.
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  late final EmployeeHomeViewModel _viewModel = getIt<EmployeeHomeViewModel>();
  late final Timer _clock;
  DateTime _now = BusinessClock.now();

  @override
  void initState() {
    super.initState();
    _viewModel
      ..addListener(_showMessage)
      ..load();
    _clock = Timer.periodic(const Duration(minutes: 1), (Timer _) {
      if (mounted) setState(() => _now = BusinessClock.now());
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _viewModel
      ..removeListener(_showMessage)
      ..dispose();
    super.dispose();
  }

  /// Shows the pending snackbar message of the view model, once.
  void _showMessage() {
    final String? message = _viewModel.state.snackbarMessage;
    if (message == null || !mounted) return;
    _viewModel.consumeMessage();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _punch() async {
    final bool saved = await _viewModel.punch();
    if (saved) await HapticFeedback.mediumImpact();
  }

  void _switchTab(String route) => getIt<TabSwitcher>().switchTo(route);

  /// Opens [route] on top of the home and reloads it on return, because the screen may change data.
  ///
  /// Returns the result the screen closed with.
  Future<Object?> _push(String route, {Object? arguments, bool rootNavigator = false}) async {
    final Object? result =
        await Navigator.of(context, rootNavigator: rootNavigator).pushNamed(route, arguments: arguments);
    if (mounted) await _viewModel.refresh();
    return result;
  }

  /// Opens the new request form and shows the confirmation it closes with.
  Future<void> _newRequest() async {
    final Object? result = await _push(AppRoutes.newRequest, rootNavigator: true);
    if (!mounted || result is! String) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(result)));
  }

  void _openAlert(HomeAlert alert) {
    switch (alert.kind) {
      case HomeAlertKind.requestNeedsInformation:
        final int? requestId = alert.requestId;
        if (requestId != null) {
          _push(AppRoutes.requestDetail, arguments: requestId);
        } else {
          _switchTab(AppRoutes.requests);
        }
      case HomeAlertKind.attendanceToJustify:
        _switchTab(AppRoutes.attendance);
      case HomeAlertKind.newPayslip:
        _switchTab(AppRoutes.payslips);
      case HomeAlertKind.vacationToTake:
        _push(AppRoutes.myVacationBalance);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, Widget? child) {
          final EmployeeHomeUiState state = _viewModel.state;
          final EmployeeHome? home = state.home;
          final EdgeInsets padding = EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.s,
            AppSpacing.screenHorizontal,
            AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
          );

          return Column(
            children: <Widget>[
              FlowboardTopBar(
                title: DashboardFormatters.greeting(home?.firstName, _now),
                subtitle: _capitalized(DashboardFormatters.dateLabel(_now)),
              ),
              Expanded(
                child: state.isLoading
                    ? DashboardSkeleton(padding: padding, showHero: true)
                    : ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          overscroll: false,
                          physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                        ),
                        child: RefreshIndicator(
                          onRefresh: _viewModel.refresh,
                          child: ListView(
                            padding: padding,
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: AppSpacing.sectionGap,
                                children: <Widget>[
                                  if (state.errorMessage != null)
                                    DashboardErrorBanner(message: state.errorMessage!, onRetry: _viewModel.refresh),
                                  if (home != null) ...<Widget>[
                                    WorkdayCard(
                                      workday: home.attendance?.today,
                                      now: _now,
                                      isPunching: state.isPunching,
                                      onPunch: _punch,
                                      onOpenAttendance: () => _switchTab(AppRoutes.attendance),
                                    ),
                                    _AlertsSection(alerts: home.alerts(_now), onAlertTap: _openAlert),
                                    _MetricsGrid(
                                      home: home,
                                      onVacationTap: () => _push(AppRoutes.myVacationBalance),
                                      onAttendanceTap: () => _switchTab(AppRoutes.attendance),
                                      onRequestsTap: () => _switchTab(AppRoutes.requests),
                                    ),
                                    _RequestsSection(
                                      requests: home.requests,
                                      onSeeAll: () => _switchTab(AppRoutes.requests),
                                      onRequestTap: (int id) => _push(AppRoutes.requestDetail, arguments: id),
                                    ),
                                    _PayslipSection(
                                      payslips: home.payslips,
                                      onOpen: () => _switchTab(AppRoutes.payslips),
                                    ),
                                    _QuickActions(
                                      onNewRequest: _newRequest,
                                      onBenefits: () => _push(AppRoutes.myBenefits),
                                      onRecord: () => _push(AppRoutes.myRecord),
                                    ),
                                    DashboardUpdatedCaption(loadedAt: home.loadedAt, now: _now),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _capitalized(String text) => text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
}

/// "Requiere tu atención": up to three actionable alerts, or a quiet note when there are none.
class _AlertsSection extends StatelessWidget {
  const _AlertsSection({required this.alerts, required this.onAlertTap});

  final List<HomeAlert> alerts;
  final ValueChanged<HomeAlert> onAlertTap;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const HomeUpToDate();
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('Requiere tu atención', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
        for (final HomeAlert alert in alerts) HomeAlertItem(alert: alert, onTap: () => onAlertTap(alert)),
      ],
    );
  }
}

/// Two rows of two indicator cards: vacation, punctuality, requests and hours of the month.
class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.home,
    required this.onVacationTap,
    required this.onAttendanceTap,
    required this.onRequestsTap,
  });

  final EmployeeHome home;
  final VoidCallback onVacationTap;
  final VoidCallback onAttendanceTap;
  final VoidCallback onRequestsTap;

  @override
  Widget build(BuildContext context) {
    final VacationSummary? vacation = home.vacation;
    final MonthAttendance? month = home.attendance?.month;
    final MyRequestsSummary? requests = home.requests;

    return Column(
      spacing: AppSpacing.m,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: <Widget>[
              Expanded(
                child: DashboardMetricCard(
                  label: 'Días de vacaciones',
                  value: vacation == null ? '—' : HomeFormatters.number(vacation.availableDays),
                  icon: FlowboardIcons.beach,
                  accent: DashboardAccent.green,
                  progress: vacation?.usedRatio,
                  supportingText: vacation == null ? 'No disponible' : HomeFormatters.vacationUsage(vacation),
                  onTap: onVacationTap,
                ),
              ),
              Expanded(
                child: DashboardMetricCard(
                  label: 'Puntualidad del mes',
                  value: month == null ? '—' : '${month.punctualityPercentage}%',
                  icon: FlowboardIcons.schedule,
                  accent: DashboardAccent.primary,
                  supportingText: month == null ? 'No disponible' : HomeFormatters.lateness(month.lateCount),
                  onTap: onAttendanceTap,
                ),
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: <Widget>[
              Expanded(
                child: DashboardMetricCard(
                  label: 'Solicitudes en curso',
                  value: DashboardFormatters.count(requests?.openCount),
                  icon: FlowboardIcons.article,
                  accent: DashboardAccent.amber,
                  supportingText: requests == null ? 'No disponible' : HomeFormatters.openRequests(requests),
                  onTap: onRequestsTap,
                ),
              ),
              Expanded(
                child: DashboardMetricCard(
                  label: 'Horas del mes',
                  value: month == null ? '—' : HomeFormatters.hours(month.workedHours),
                  icon: FlowboardIcons.calendar,
                  accent: DashboardAccent.primary,
                  supportingText: month == null ? 'No disponible' : HomeFormatters.overtime(month.overtimeHours),
                  onTap: onAttendanceTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card with the most recent requests of the employee.
class _RequestsSection extends StatelessWidget {
  const _RequestsSection({required this.requests, required this.onSeeAll, required this.onRequestTap});

  final MyRequestsSummary? requests;
  final VoidCallback onSeeAll;
  final ValueChanged<int> onRequestTap;

  @override
  Widget build(BuildContext context) {
    final List<HomeRequest>? recent = requests?.recent;
    final Color divider = GlassTokens.of(context).border;

    return DashboardSectionCard(
      title: 'Mis solicitudes',
      action: 'Ver todas',
      onAction: onSeeAll,
      children: <Widget>[
        if (recent == null)
          const DashboardSectionMessage('No se pudieron cargar tus solicitudes.')
        else if (recent.isEmpty)
          const DashboardSectionMessage('Aún no has enviado solicitudes. Usa "Nueva solicitud" para empezar.')
        else
          for (int i = 0; i < recent.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, thickness: 1, color: divider),
            HomeRequestItem(request: recent[i], onTap: () => onRequestTap(recent[i].id)),
          ],
      ],
    );
  }
}

/// Card with the latest payslip. The amount stays hidden: the payslips tab asks for the identity
/// check before showing it.
class _PayslipSection extends StatelessWidget {
  const _PayslipSection({required this.payslips, required this.onOpen});

  final PayslipSummary? payslips;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final PayslipSummary? summary = payslips;
    final LatestPayslip? latest = summary?.latest;

    return DashboardSectionCard(
      title: 'Última boleta',
      action: 'Ver boletas',
      onAction: onOpen,
      children: <Widget>[
        if (summary == null)
          const DashboardSectionMessage('No se pudo cargar tu última boleta.')
        else if (latest == null)
          const DashboardSectionMessage('Todavía no tienes boletas publicadas.')
        else
          Semantics(
            button: true,
            label: '${HomeFormatters.payslipTitle(latest)}, ${HomeFormatters.payslipDetail(latest)}, monto oculto',
            excludeSemantics: true,
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  spacing: AppSpacing.m,
                  children: <Widget>[
                    const GlassIconBadge(icon: FlowboardIcons.receipt),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: <Widget>[
                          Text(
                            HomeFormatters.payslipTitle(latest),
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            HomeFormatters.payslipDetail(latest),
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Text('S/ ••••', style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
                    Icon(FlowboardIcons.lock, size: 18, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Row of shortcuts to the screens the employee opens most outside the tabs.
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNewRequest, required this.onBenefits, required this.onRecord});

  final VoidCallback onNewRequest;
  final VoidCallback onBenefits;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('Accesos rápidos', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: <Widget>[
              Expanded(child: _QuickAction(icon: FlowboardIcons.add, label: 'Nueva solicitud', onTap: onNewRequest)),
              Expanded(child: _QuickAction(icon: FlowboardIcons.gift, label: 'Mis beneficios', onTap: onBenefits)),
              Expanded(child: _QuickAction(icon: FlowboardIcons.folder, label: 'Mi expediente', onTap: onRecord)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Square shortcut with an icon and a label.
class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: AppSpacing.m),
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Column(
          spacing: AppSpacing.s,
          children: <Widget>[
            GlassIconBadge(icon: icon),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
