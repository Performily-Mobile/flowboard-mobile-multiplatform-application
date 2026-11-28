import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_area_summary.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_employee.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_employee_hours.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_record.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_totals.dart';
import 'package:flowboard/features/attendance/domain/valueobject/punch_type.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_colors.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_common.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_formatters.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_labels.dart';

const EdgeInsets _cardPadding = EdgeInsets.all(AppSpacing.l);

/// Card of one attendance record: day, punches, hours and status.
class AttendanceRecordCard extends StatelessWidget {
  /// Creates the card; [showEmployee] adds the name of the employee for the HR lists.
  const AttendanceRecordCard({super.key, required this.record, this.showEmployee = false, this.onTap});

  final AttendanceRecord record;
  final bool showEmployee;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final String? reason = record.justificationReason;
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          if (showEmployee) AttendanceAvatar(name: record.displayName),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                if (showEmployee)
                  Text(
                    AttendanceFormatters.shortName(record.displayName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  ),
                Text(
                  AttendanceFormatters.day(record.workDate),
                  style: showEmployee
                      ? theme.textTheme.bodyMedium?.copyWith(color: muted)
                      : theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  AttendanceFormatters.punches(record),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                if (reason != null && reason.trim().isNotEmpty)
                  Text(
                    reason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted, fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
          AttendanceStatusChip(status: record.status),
        ],
      ),
    );
  }
}

/// Card of today: the punches already made and the button for the next one.
class AttendanceTodayCard extends StatelessWidget {
  /// Creates the card; [nextPunch] null means the work day is closed.
  const AttendanceTodayCard({
    super.key,
    required this.today,
    required this.record,
    required this.nextPunch,
    required this.isPunching,
    required this.onPunch,
  });

  final DateTime today;

  /// Record of today; null when the employee has not punched yet.
  final AttendanceRecord? record;
  final PunchType? nextPunch;
  final bool isPunching;
  final VoidCallback onPunch;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final DateTime? checkIn = record?.checkIn;
    final DateTime? checkOut = record?.checkOut;
    final PunchType? punch = nextPunch;
    return GlassCard(
      strong: true,
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              const AttendanceIconCircle(icon: FlowboardIcons.schedule),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text('Hoy', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                    Text(
                      AttendanceFormatters.longDay(today),
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              if (record != null) AttendanceStatusChip(status: record!.status),
            ],
          ),
          Row(
            spacing: AppSpacing.s,
            children: <Widget>[
              Expanded(child: _PunchValue(label: 'Entrada', icon: FlowboardIcons.login, time: checkIn)),
              Expanded(child: _PunchValue(label: 'Salida', icon: FlowboardIcons.logout, time: checkOut)),
            ],
          ),
          if (punch == null)
            const AttendanceBanner(
              message: 'Ya registraste tu entrada y tu salida de hoy.',
              icon: FlowboardIcons.check,
              containerColor: AttendanceColors.dayClosed,
            )
          else
            FilledButton.icon(
              onPressed: isPunching ? null : onPunch,
              icon: isPunching ? const AttendanceButtonProgress() : const Icon(FlowboardIcons.schedule),
              label: Text(punch.actionLabel),
            ),
        ],
      ),
    );
  }
}

/// Tonal tile with the icon, label and time of one punch of today, or a dash when it is missing.
class _PunchValue extends StatelessWidget {
  const _PunchValue({required this.label, required this.icon, required this.time});

  final String label;
  final IconData icon;
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final DateTime? value = time;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.m),
      decoration: BoxDecoration(color: GlassTokens.of(context).track, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Row(
            spacing: AppSpacing.xs,
            children: <Widget>[
              Icon(icon, size: 16, color: muted),
              Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
            ],
          ),
          Text(
            value == null ? '--:--' : AttendanceFormatters.time(value),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              color: value == null ? muted : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary of the period for the employee: a punctuality ring and the late days, absences and hours.
///
/// One card instead of four tiles, so the numbers read as one summary and the ring shows at a
/// glance whether the period is healthy (green), needs care (amber) or is worrying (red).
class AttendanceSummaryCard extends StatelessWidget {
  /// Creates the card with the [totals] of the period.
  const AttendanceSummaryCard({super.key, required this.totals});

  final AttendanceTotals totals;

  static Color _ringColor(int percentage, ColorScheme scheme) {
    if (percentage >= 85) return const Color(0xFF2E7D32);
    if (percentage >= 60) return const Color(0xFFB26A00);
    return scheme.error;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color muted = scheme.onSurfaceVariant;
    final int percentage = totals.punctualityPercentage;
    final String daysText = totals.total == 0
        ? 'Aún no hay días registrados en este periodo'
        : '${totals.onTime} de ${totals.total} días llegaste a tiempo';
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      semanticLabel: 'Puntualidad ${AttendanceFormatters.percent(percentage)}. $daysText. '
          'Tardanzas ${totals.late}, faltas ${totals.absent}, '
          'horas trabajadas ${AttendanceFormatters.hours(totals.workedHours)}.',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.l,
          children: <Widget>[
            Row(
              spacing: AppSpacing.l,
              children: <Widget>[
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      CircularProgressIndicator(
                        value: totals.total == 0 ? 0 : percentage / 100,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor: GlassTokens.of(context).track,
                        color: _ringColor(percentage, scheme),
                      ),
                      Center(
                        child: Text(
                          AttendanceFormatters.percent(percentage),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: <Widget>[
                      Text('Puntualidad', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text(daysText, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 1, thickness: 1, color: GlassTokens.of(context).border),
            IntrinsicHeight(
              child: Row(
                children: <Widget>[
                  Expanded(child: _SummaryStat(label: 'Tardanzas', value: '${totals.late}', alert: totals.late > 0)),
                  VerticalDivider(width: 1, thickness: 1, color: GlassTokens.of(context).border),
                  Expanded(child: _SummaryStat(label: 'Faltas', value: '${totals.absent}', alert: totals.absent > 0)),
                  VerticalDivider(width: 1, thickness: 1, color: GlassTokens.of(context).border),
                  Expanded(
                    child: _SummaryStat(label: 'Horas', value: AttendanceFormatters.hours(totals.workedHours)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Value and label of one column of the [AttendanceSummaryCard]; [alert] colors the value as an error.
class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value, this.alert = false});

  final String label;
  final String value;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      spacing: 2,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            color: alert ? theme.colorScheme.error : theme.colorScheme.onSurface,
          ),
        ),
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Records of the period grouped in one card, one row per day separated by hairlines.
///
/// A day that can be justified shows "Justificar" under its punches and the whole row opens the
/// form, so the action is visible where it applies instead of being explained in a banner.
class AttendanceDayList extends StatelessWidget {
  /// Creates the list; [onJustify] opens the justification form of a record.
  const AttendanceDayList({super.key, required this.records, required this.onJustify});

  final List<AttendanceRecord> records;
  final ValueChanged<AttendanceRecord> onJustify;

  @override
  Widget build(BuildContext context) {
    final Color border = GlassTokens.of(context).border;
    return GlassCard(
      child: Column(
        children: <Widget>[
          for (int i = 0; i < records.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 76, color: border),
            _DayRow(
              key: ValueKey<String>('${records[i].id}-${records[i].workDate}'),
              record: records[i],
              isFirst: i == 0,
              isLast: i == records.length - 1,
              onJustify: records[i].canBeJustified ? () => onJustify(records[i]) : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// One day of the [AttendanceDayList]: date block, punches and status.
class _DayRow extends StatelessWidget {
  const _DayRow({super.key, required this.record, required this.isFirst, required this.isLast, this.onJustify});

  final AttendanceRecord record;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onJustify;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color muted = scheme.onSurfaceVariant;
    final String? reason = record.justificationReason;
    const Radius corner = Radius.circular(AppShapes.mediumRadius);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onJustify,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? corner : Radius.zero,
          bottom: isLast ? corner : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.m, AppSpacing.m),
          child: Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              SizedBox(
                width: 44,
                child: Column(
                  children: <Widget>[
                    Text(
                      '${record.workDate.day}',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.1),
                    ),
                    Text(
                      AttendanceFormatters.weekdayShort(record.workDate),
                      style: theme.textTheme.labelSmall?.copyWith(color: muted, letterSpacing: 0.8),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(
                      AttendanceFormatters.punches(record),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                    if (reason != null && reason.trim().isNotEmpty)
                      Text(
                        reason,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: muted, fontStyle: FontStyle.italic),
                      ),
                    if (onJustify != null)
                      Text(
                        'Justificar',
                        style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              AttendanceStatusChip(status: record.status),
              if (onJustify != null) Icon(FlowboardIcons.chevronRight, size: 20, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label and value of one tile of an [AttendanceMetricGrid].
class AttendanceMetric {
  /// Creates the metric.
  const AttendanceMetric(this.label, this.value);

  final String label;
  final String value;
}

/// Grid of small tiles with a label and a big value, two per row.
class AttendanceMetricGrid extends StatelessWidget {
  /// Creates the grid with [metrics].
  const AttendanceMetricGrid({super.key, required this.metrics});

  /// Grid of the totals of a list of records.
  factory AttendanceMetricGrid.totals(AttendanceTotals totals, {Key? key}) {
    return AttendanceMetricGrid(
      key: key,
      metrics: <AttendanceMetric>[
        AttendanceMetric('Puntualidad', AttendanceFormatters.percent(totals.punctualityPercentage)),
        AttendanceMetric('Tardanzas', '${totals.late}'),
        AttendanceMetric('Faltas', '${totals.absent}'),
        AttendanceMetric('Horas trabajadas', AttendanceFormatters.hours(totals.workedHours)),
      ],
    );
  }

  /// Grid of the totals of an area.
  factory AttendanceMetricGrid.area(AttendanceAreaSummary summary, {Key? key}) {
    return AttendanceMetricGrid(
      key: key,
      metrics: <AttendanceMetric>[
        AttendanceMetric('Puntualidad', AttendanceFormatters.percent(summary.punctualityPercentage)),
        AttendanceMetric('Tardanzas', '${summary.late}'),
        AttendanceMetric('Faltas', '${summary.absent}'),
        AttendanceMetric('Justificadas', '${summary.justified}'),
        AttendanceMetric('Horas trabajadas', AttendanceFormatters.hours(summary.workedHours)),
        AttendanceMetric('Sobretiempo', AttendanceFormatters.hours(summary.overtimeHours)),
      ],
    );
  }

  final List<AttendanceMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s,
      children: <Widget>[
        for (int start = 0; start < metrics.length; start += 2)
          Row(
            spacing: AppSpacing.s,
            children: <Widget>[
              Expanded(child: _MetricTile(metric: metrics[start])),
              Expanded(
                child: start + 1 < metrics.length ? _MetricTile(metric: metrics[start + 1]) : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final AttendanceMetric metric;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.l),
      semanticLabel: '${metric.label}: ${metric.value}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          Text(metric.value, maxLines: 1, style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}

/// Row of an employee of an area with their punctuality and absences in the period.
class AttendanceEmployeeRow extends StatelessWidget {
  /// Creates the row.
  const AttendanceEmployeeRow({super.key, required this.employee, required this.totals, required this.onTap});

  final AttendanceEmployee employee;
  final AttendanceTotals totals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final String detail = totals.total == 0
        ? 'Sin registros en el periodo'
        : '${AttendanceFormatters.percent(totals.punctualityPercentage)} puntual · '
            '${totals.late} tardanzas · ${totals.absent} faltas';
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          AttendanceAvatar(name: employee.name),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  AttendanceFormatters.shortName(employee.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  employee.positionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ],
            ),
          ),
          Icon(FlowboardIcons.chevronRight, color: muted),
        ],
      ),
    );
  }
}

/// Row of the hours report: employee, worked hours and overtime.
class AttendanceHoursRow extends StatelessWidget {
  /// Creates the row.
  const AttendanceHoursRow({super.key, required this.row, this.onTap});

  final AttendanceEmployeeHours row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final double overtime = row.hours.overtimeHours;
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          AttendanceAvatar(name: row.employee.name),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  AttendanceFormatters.shortName(row.employee.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  row.employee.positionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 2,
            children: <Widget>[
              Text(AttendanceFormatters.hours(row.hours.workedHours), style: theme.textTheme.titleMedium),
              Text(
                overtime > 0 ? '+${AttendanceFormatters.hours(overtime)} extra' : 'Sin sobretiempo',
                style: theme.textTheme.bodySmall?.copyWith(color: overtime > 0 ? theme.colorScheme.primary : muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
