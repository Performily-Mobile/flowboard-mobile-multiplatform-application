import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/notifications/domain/entity/app_notification.dart';
import 'package:flowboard/features/notifications/domain/valueobject/notification_category.dart';

/// Row of one notice: tinted icon of its category, title, message, time and an unread dot.
///
/// An unread notice has a bolder title and a faint primary tint, so it reads as new without
/// relying on color alone (the dot and the weight change too).
class NotificationItem extends StatelessWidget {
  /// Creates the row.
  const NotificationItem({super.key, required this.notification, required this.time, required this.onTap});

  final AppNotification notification;
  final String time;
  final VoidCallback onTap;

  static (IconData, Color, Color) _style(NotificationCategory category, Brightness brightness) {
    final bool dark = brightness == Brightness.dark;
    return switch (category) {
      NotificationCategory.request => (
          FlowboardIcons.article,
          dark ? const Color(0xFF5A4316) : const Color(0xFFFFF1DC),
          dark ? const Color(0xFFFFDDB3) : const Color(0xFF7A4A00),
        ),
      NotificationCategory.approval => (
          FlowboardIcons.rateReview,
          dark ? const Color(0xFF1C4875) : const Color(0xFFD3E4FF),
          dark ? const Color(0xFFD3E4FF) : const Color(0xFF001C38),
        ),
      NotificationCategory.payslip => (
          FlowboardIcons.receipt,
          dark ? const Color(0xFF2A3A52) : const Color(0xFFD7E3F8),
          dark ? const Color(0xFFD7E3F8) : const Color(0xFF0F1C2B),
        ),
      NotificationCategory.benefit => (
          FlowboardIcons.gift,
          dark ? const Color(0xFF26432A) : const Color(0xFFB9DBB1),
          dark ? const Color(0xFFB9DBB1) : const Color(0xFF1E4620),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool unread = !notification.isRead;
    final (IconData icon, Color container, Color content) = _style(notification.category, theme.brightness);
    return Semantics(
      button: true,
      label: '${unread ? 'Sin leer. ' : ''}${notification.title}. ${notification.message}. $time',
      child: ExcludeSemantics(
        child: Material(
          color: unread ? scheme.primary.withValues(alpha: 0.04) : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.l, 14, AppSpacing.m, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.m,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: container),
                    child: Icon(icon, size: 20, color: content),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          spacing: AppSpacing.s,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                notification.title,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(time, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                          ],
                        ),
                        Text(
                          notification.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 8,
                    child: unread
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
