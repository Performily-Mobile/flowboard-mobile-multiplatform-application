import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/domain/entity/hr_dashboard.dart';

/// Highlighted card at the top of the HR dashboard with today's attendance.
///
/// It answers the first question of the day, "how is attendance going today?", with one large
/// figure, a progress bar and a short context line, like the Android app. It uses the same white
/// surface as the other cards, and the primary color only on the figure and the bar, so the
/// figure is what stands out and the card does not compete with the pending requests banner.
class TodayAttendanceHero extends StatelessWidget {
  /// Creates the card; [attendance] null means it could not be loaded.
  const TodayAttendanceHero({super.key, required this.attendance, required this.onTap});

  final List<AreaAttendance>? attendance;
  final VoidCallback onTap;

  /// Average share of the areas, or null when there is nothing to average.
  int? get _average {
    final List<AreaAttendance>? areas = attendance;
    if (areas == null || areas.isEmpty) return null;
    final int total = areas.fold<int>(0, (int sum, AreaAttendance area) => sum + area.percentage);
    return (total / areas.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int? average = _average;
    final String caption = _caption(attendance);
    final bool animate = !MediaQuery.disableAnimationsOf(context);
    final String figure = average == null ? '—' : '$average%';

    return GlassCard(
      onTap: onTap,
      radius: AppShapes.extraLargeRadius,
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.l + AppSpacing.xs, AppSpacing.l, AppSpacing.l + AppSpacing.xs),
      semanticLabel: 'Asistencia de hoy: $figure marcó entrada. $caption',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: <Widget>[
            Row(
              spacing: AppSpacing.s,
              children: <Widget>[
                Icon(FlowboardIcons.schedule, size: 22, color: scheme.primary),
                Expanded(
                  child: Text(
                    'Asistencia de hoy',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(FlowboardIcons.chevronRight, color: scheme.onSurfaceVariant),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: AppSpacing.s,
              children: <Widget>[
                Text(
                  figure,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
                Flexible(child: Text('marcó entrada', style: theme.textTheme.bodyLarge)),
              ],
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: (average ?? 0) / 100),
              duration: animate ? const Duration(milliseconds: 700) : Duration.zero,
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) => ClipRRect(
                borderRadius: AppShapes.pill,
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  color: scheme.primary,
                  backgroundColor: scheme.primaryContainer.withValues(alpha: 0.55),
                ),
              ),
            ),
            Text(caption, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  /// Short sentence that explains the figure.
  static String _caption(List<AreaAttendance>? attendance) {
    if (attendance == null) return 'No se pudo cargar la asistencia de hoy.';
    if (attendance.isEmpty) return 'Todavía no hay áreas con colaboradores activos.';
    if (attendance.every((AreaAttendance area) => area.percentage == 0)) {
      return 'Nadie ha marcado entrada todavía en las ${attendance.length} áreas.';
    }
    final AreaAttendance best = attendance.reduce(
      (AreaAttendance a, AreaAttendance b) => b.percentage > a.percentage ? b : a,
    );
    final int waiting = attendance.where((AreaAttendance area) => area.percentage == 0).length;
    final String lead =
        'Promedio de ${attendance.length} áreas. ${best.areaName} lidera con ${best.percentage}%';
    if (waiting == 0) return '$lead.';
    if (waiting == 1) return '$lead y 1 área aún no marca.';
    return '$lead y $waiting áreas aún no marcan.';
  }
}
