import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';

/// Placeholder of the dashboard while it loads: four indicator cards and two section cards.
///
/// With [showHero] it starts with the workday card of the employee home.
class DashboardSkeleton extends StatelessWidget {
  /// Creates the placeholder with the same outer [padding] as the real list.
  const DashboardSkeleton({super.key, required this.padding, this.showHero = false});

  final EdgeInsets padding;

  /// Whether to draw the placeholder of the workday card first.
  final bool showHero;

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sectionGap,
          children: <Widget>[
            if (showHero) const _HeroPlaceholder(),
            const Column(
              spacing: AppSpacing.m,
              children: <Widget>[
                Row(spacing: AppSpacing.m, children: <Widget>[Expanded(child: _MetricPlaceholder()), Expanded(child: _MetricPlaceholder())]),
                Row(spacing: AppSpacing.m, children: <Widget>[Expanded(child: _MetricPlaceholder()), Expanded(child: _MetricPlaceholder())]),
              ],
            ),
            _SectionPlaceholder(rows: 3),
            _SectionPlaceholder(rows: 3),
          ],
        ),
      ),
    );
  }
}

class _MetricPlaceholder extends StatelessWidget {
  const _MetricPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: <Widget>[
          SkeletonCircle(size: 36),
          SkeletonBox(width: 48, height: 28),
          SkeletonBox(height: 14),
        ],
      ),
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.l,
        children: <Widget>[
          const SkeletonBox(width: 160, height: 18),
          for (int i = 0; i < rows; i++) const SkeletonBox(height: 14),
        ],
      ),
    );
  }
}

/// Placeholder of the workday card: title, large value, two punch times and the button.
class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(spacing: AppSpacing.m, children: <Widget>[SkeletonCircle(), SkeletonBox(width: 140, height: 18)]),
          SkeletonBox(width: 120, height: 30),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(width: 70, height: 16)),
              Expanded(child: SkeletonBox(width: 70, height: 16)),
            ],
          ),
          SkeletonBox(height: 48, radius: 24),
        ],
      ),
    );
  }
}
