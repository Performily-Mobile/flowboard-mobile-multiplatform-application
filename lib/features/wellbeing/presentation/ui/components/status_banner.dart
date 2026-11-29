import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_colors.dart';

/// Tone of a [StatusBanner]: a dangerous condition or outdated information.
enum BannerTone { danger, warning }

/// Highlighted notice with a warning icon; the text wraps on as many lines as it needs.
class StatusBanner extends StatelessWidget {
  /// Creates the banner.
  const StatusBanner({super.key, required this.message, required this.tone});

  final String message;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final bool danger = tone == BannerTone.danger;
    final Color content = danger ? WellbeingColors.onDangerBanner : WellbeingColors.onStaleBanner;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: 14),
        decoration: BoxDecoration(
          color: danger ? WellbeingColors.dangerBanner : WellbeingColors.staleBanner,
          borderRadius: AppShapes.medium,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: <Widget>[
            Icon(FlowboardIcons.warning, size: 20, color: content),
            Expanded(
              child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: content)),
            ),
          ],
        ),
      ),
    );
  }
}
