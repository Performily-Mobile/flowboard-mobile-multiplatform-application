import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';

/// Card with a title, a message and an optional action, for the empty and error states.
class WellbeingMessageState extends StatelessWidget {
  /// Creates the state; without [actionLabel] no button is shown.
  const WellbeingMessageState({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final IconData? symbol = icon;
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: <Widget>[
          if (symbol != null) GlassIconBadge(icon: symbol, size: 48, iconSize: 24),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
