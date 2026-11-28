import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_accent.dart';

/// Indicator card of the dashboard: tinted icon, large value, title, an optional progress bar and an
/// optional note.
class DashboardMetricCard extends StatelessWidget {
  /// Creates the card; [onTap] opens the detail behind the indicator.
  const DashboardMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.supportingText,
    this.progress,
  });

  final String label;
  final String value;
  final IconData icon;
  final DashboardAccent accent;
  final VoidCallback onTap;
  final String? supportingText;

  /// Share from 0 to 1 drawn as a bar under the title, for values measured against a limit.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final String? note = supportingText;
    final double? share = progress;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.l),
      semanticLabel: <String>[label, value, ?note].join(', '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent.container(brightness)),
              child: Icon(icon, size: 20, color: accent.content(brightness)),
            ),
            Text(value, style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            if (share != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: LinearProgressIndicator(
                  value: share.clamp(0, 1).toDouble(),
                  minHeight: 6,
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                  color: accent.content(brightness),
                  backgroundColor: accent.container(brightness),
                ),
              ),
            if (note != null)
              Text(note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
