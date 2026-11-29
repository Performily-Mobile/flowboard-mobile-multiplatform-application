import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/device_status.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_chips.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_colors.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// Icon of a measuring device.
const IconData deviceIcon = Icons.sensors_outlined;

/// Row of a device: code, measured metrics and status.
///
/// Inside a space it also says when the last reading arrived; in the inventory it does not.
class DeviceRow extends StatelessWidget {
  /// Creates the row; [onTap] null makes it read-only.
  const DeviceRow({super.key, required this.device, this.showLastReading = true, this.onTap});

  final Device device;
  final bool showLastReading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.m),
        child: Row(
          spacing: AppSpacing.m,
          children: <Widget>[
            const GlassIconBadge(icon: deviceIcon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  Text(device.code, style: theme.textTheme.bodyLarge),
                  Text(
                    _subtitle(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            WellbeingChip(
              text: switch (device.status) {
                DeviceStatus.linked => 'Vinculado',
                DeviceStatus.inInventory => 'En inventario',
                DeviceStatus.inactive => 'Inactivo',
              },
              containerColor:
                  device.status == DeviceStatus.linked ? WellbeingColors.optimal : AppColors.surfaceContainerHigh,
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle() {
    final String metrics = device.metricsSummary;
    if (!showLastReading) return metrics;
    final DateTime? lastReading = device.lastReadingAt;
    return lastReading == null
        ? '$metrics · sin lecturas'
        : '$metrics · última lectura ${WellbeingFormatters.ago(lastReading)}';
  }
}
