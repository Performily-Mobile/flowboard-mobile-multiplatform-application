import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/domain/entity/employee_home.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/home_formatters.dart';

/// Row of one of the recent requests of the employee: type, period and status.
///
/// The status colors are the same ones of the Solicitudes tab, so a request looks alike in both.
class HomeRequestItem extends StatelessWidget {
  /// Creates the row.
  const HomeRequestItem({super.key, required this.request, required this.onTap});

  final HomeRequest request;
  final VoidCallback onTap;

  static Color _statusColor(HomeRequestStatus status) => switch (status) {
        HomeRequestStatus.pending => AppColors.awaitingContainer,
        HomeRequestStatus.underReview => AppColors.primaryContainer,
        HomeRequestStatus.approved => AppColors.activeContainer,
        HomeRequestStatus.rejected => const Color(0xFFFFCBC5),
        HomeRequestStatus.cancelled => AppColors.surfaceContainerHigh,
      };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String period = HomeFormatters.requestPeriod(request);
    final String status = HomeFormatters.requestStatus(request.status);

    return Semantics(
      button: true,
      label: '${request.typeName}, $period, $status',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              spacing: AppSpacing.m,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: <Widget>[
                      Text(
                        request.typeName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        period,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _statusColor(request.status), borderRadius: AppShapes.pill),
                  child: Text(
                    status,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
