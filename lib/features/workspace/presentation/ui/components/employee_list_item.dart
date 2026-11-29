import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/presentation/ui/components/employee_avatar.dart';
import 'package:flowboard/features/workspace/presentation/ui/components/status_chip.dart';

/// Glass card of the employee list with avatar, name, position, area and status.
///
/// The position and the area go on their own lines, as in the Android app, so a long position
/// ("Practicante de Recursos Humanos") is read whole instead of being cut together with the area.
/// The status chip stays at the top, next to the name.
class EmployeeListItem extends StatelessWidget {
  /// Creates the card.
  const EmployeeListItem({super.key, required this.employee, required this.onClick});

  final Employee employee;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return GlassCard(
      onTap: onClick,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: <Widget>[
          EmployeeAvatar(initials: employee.name.initials),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  employee.name.sortableName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface),
                ),
                Text(
                  employee.positionTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                Text(
                  employee.areaName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          StatusChip(status: employee.status),
        ],
      ),
    );
  }
}
