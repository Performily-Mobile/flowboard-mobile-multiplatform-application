import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_accent.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_formatters.dart';

/// Main card of the employee home: state of today's workday and the button to punch.
///
/// It is the only primary action of the screen. While the workday is open the elapsed time is
/// recomputed with [now], which the screen updates every minute.
class WorkdayCard extends StatelessWidget {
  /// Creates the card; a null [workday] means it could not be loaded.
  const WorkdayCard({
    super.key,
    required this.workday,
    required this.now,
    required this.isPunching,
    required this.onPunch,
    required this.onOpenAttendance,
  });

  final Workday? workday;
  final DateTime now;
  final bool isPunching;
  final VoidCallback onPunch;
  final VoidCallback onOpenAttendance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Workday? day = workday;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              const GlassIconBadge(icon: FlowboardIcons.schedule),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Tu jornada de hoy',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              if (day != null) _WorkdayChip(workday: day),
            ],
          ),
          if (day == null) ..._failed(theme) else ..._content(theme, day),
        ],
      ),
    );
  }

  List<Widget> _failed(ThemeData theme) {
    return <Widget>[
      Text(
        'No se pudo cargar tu jornada.',
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      OutlinedButton(onPressed: onOpenAttendance, child: const Text('Ir a asistencia')),
    ];
  }

  List<Widget> _content(ThemeData theme, Workday day) {
    final ColorScheme scheme = theme.colorScheme;
    final WorkdayPunch? next = day.nextPunch;
    final String headline;
    if (day.checkIn == null) {
      headline = 'Aún no marcas tu entrada';
    } else if (day.isClosed && day.workedHours > 0) {
      headline = '${HomeFormatters.hours(day.workedHours)} trabajadas';
    } else {
      headline = HomeFormatters.duration(day.elapsed(now));
    }

    return <Widget>[
      Text(
        headline,
        style: (day.checkIn == null ? theme.textTheme.titleLarge : theme.textTheme.headlineMedium)
            ?.copyWith(fontWeight: FontWeight.bold, fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]),
      ),
      Row(
        children: <Widget>[
          Expanded(child: _PunchTime(label: 'Entrada', value: HomeFormatters.time(day.checkIn))),
          Expanded(child: _PunchTime(label: 'Salida', value: HomeFormatters.time(day.checkOut))),
        ],
      ),
      if (next == null)
        Text(
          'Registraste tu entrada y tu salida de hoy.',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        )
      else
        FilledButton.icon(
          onPressed: isPunching ? null : onPunch,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          icon: isPunching
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onSurfaceVariant),
                )
              : Icon(next == WorkdayPunch.checkIn ? FlowboardIcons.login : FlowboardIcons.logout),
          label: Text(next == WorkdayPunch.checkIn ? 'Marcar entrada' : 'Marcar salida'),
        ),
    ];
  }
}

/// Label and clock time of one punch.
class _PunchTime extends StatelessWidget {
  const _PunchTime({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      label: '$label: ${value == '--:--' ? 'sin marcar' : value}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: <Widget>[
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Status chip of the workday: without punches, in progress or closed.
class _WorkdayChip extends StatelessWidget {
  const _WorkdayChip({required this.workday});

  final Workday workday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final (String text, DashboardAccent accent) = workday.checkIn == null
        ? ('Sin marcar', DashboardAccent.amber)
        : workday.isOpen
            ? ('En jornada', DashboardAccent.green)
            : ('Jornada cerrada', DashboardAccent.primary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: accent.container(brightness), borderRadius: AppShapes.pill),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: accent.content(brightness)),
      ),
    );
  }
}
