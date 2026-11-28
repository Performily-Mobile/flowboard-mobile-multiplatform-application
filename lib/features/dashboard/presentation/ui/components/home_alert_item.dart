import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_accent.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_formatters.dart';

/// Row of the "Requiere tu atención" section; the whole row opens where the alert is solved.
///
/// The card stays neutral like the rest of the app and only the icon badge carries the color of
/// the alert, so three alerts together do not turn the screen into a block of colors. Each kind
/// has its own icon besides its color, so the meaning does not depend on color alone.
class HomeAlertItem extends StatelessWidget {
  /// Creates the row.
  const HomeAlertItem({super.key, required this.alert, required this.onTap});

  final HomeAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final (IconData icon, DashboardAccent accent) = switch (alert.kind) {
      HomeAlertKind.requestNeedsInformation => (FlowboardIcons.rateReview, DashboardAccent.amber),
      HomeAlertKind.attendanceToJustify => (FlowboardIcons.eventBusy, DashboardAccent.red),
      HomeAlertKind.newPayslip => (FlowboardIcons.receipt, DashboardAccent.primary),
      HomeAlertKind.vacationToTake => (FlowboardIcons.beach, DashboardAccent.green),
    };
    final String text = HomeFormatters.alert(alert);

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.m, AppSpacing.s, AppSpacing.m),
      semanticLabel: text,
      child: ExcludeSemantics(
        child: Row(
          spacing: AppSpacing.m,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent.container(brightness)),
              child: Icon(icon, size: 20, color: accent.content(brightness)),
            ),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Icon(FlowboardIcons.chevronRight, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Quiet row shown instead of the alerts when nothing needs the employee.
class HomeUpToDate extends StatelessWidget {
  /// Creates the row.
  const HomeUpToDate({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: 14),
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          Icon(FlowboardIcons.checkCircle, size: 22, color: DashboardAccent.green.content(brightness)),
          Expanded(
            child: Text(
              'Estás al día. No tienes pendientes por ahora.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
