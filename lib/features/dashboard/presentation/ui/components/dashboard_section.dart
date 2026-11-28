import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/dashboard/presentation/ui/components/dashboard_formatters.dart';

/// Card with a title, a text button on the right and free content below.
///
/// Shared by the HR dashboard and the employee home.
class DashboardSectionCard extends StatelessWidget {
  /// Creates the card.
  const DashboardSectionCard({
    super.key,
    required this.title,
    required this.action,
    required this.onAction,
    required this.children,
  });

  final String title;
  final String action;
  final VoidCallback onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.only(
        left: AppSpacing.l,
        right: AppSpacing.l,
        top: AppSpacing.s,
        bottom: AppSpacing.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
              TextButton(onPressed: onAction, child: Text(action)),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Short muted message shown in place of a section that has no content.
class DashboardSectionMessage extends StatelessWidget {
  /// Creates the message.
  const DashboardSectionMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
  }
}

/// Banner shown when nothing could be loaded, with a retry button.
class DashboardErrorBanner extends StatelessWidget {
  /// Creates the banner.
  const DashboardErrorBanner({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return GlassCard(
      tint: scheme.errorContainer,
      borderColor: scheme.errorContainer,
      padding: const EdgeInsets.only(left: AppSpacing.l, right: AppSpacing.s, top: AppSpacing.s, bottom: AppSpacing.s),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(message, style: text.bodyMedium?.copyWith(color: scheme.onErrorContainer))),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

/// Small note at the end of a dashboard telling how fresh the data is.
class DashboardUpdatedCaption extends StatelessWidget {
  /// Creates the caption.
  const DashboardUpdatedCaption({super.key, required this.loadedAt, required this.now});

  final DateTime loadedAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      DashboardFormatters.updatedLabel(loadedAt, now),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
