import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';
import 'package:flowboard/core/designsystem/component/glass_surface.dart';
import 'package:flowboard/core/designsystem/component/liquid_lens_selector.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';
import 'package:flowboard/core/navigation/top_level_destination.dart';

/// Floating liquid glass bottom bar of the app shell.
///
/// The selected tab sits under a glass lens ([LiquidLensSelector]) that the finger can drag along
/// the bar; on release it springs to the nearest tab and opens it. With the motion effects on the
/// lens and the bar get a soft glow.
class FlowboardBottomBar extends StatelessWidget {
  /// Creates the bar with the [destinations] shown, the [selectedIndex] and [onSelect].
  const FlowboardBottomBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<TopLevelDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double _barHeight = 64;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final GlassTokens tokens = GlassTokens.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool glow = AppearanceScope.motionOf(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: LiquidLensSelector(
          count: destinations.length,
          selectedIndex: selectedIndex,
          onSelect: onSelect,
          height: _barHeight,
          padding: 6,
          lensGap: 3,
          minLensWidth: 52,
          glow: glow,
          accent: scheme.primary,
          restFill: Colors.white.withValues(alpha: isDark ? 0.14 : 0.62),
          clearFill: Colors.white.withValues(alpha: isDark ? 0.06 : 0.20),
          tint: scheme.primary.withValues(alpha: isDark ? 0.16 : 0.07),
          labelOf: (int index) => destinations[index].label,
          background: GlassSurface(
            borderRadius: BorderRadius.circular(_barHeight / 2),
            shadows: <BoxShadow>[
              ...tokens.elevation,
              if (glow)
                BoxShadow(
                  color: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
                  blurRadius: 28,
                  spreadRadius: -4,
                ),
            ],
            child: const SizedBox.expand(),
          ),
          itemBuilder: (BuildContext context, int index, bool inLens) => _TabItem(
            destination: destinations[index],
            color: inLens ? scheme.primary : scheme.onSurfaceVariant,
            emphasized: inLens,
          ),
        ),
      ),
    );
  }
}

/// Icon and label of one tab.
class _TabItem extends StatelessWidget {
  const _TabItem({required this.destination, required this.color, required this.emphasized});

  final TopLevelDestination destination;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontSize: 11,
          height: 1.1,
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
        );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(destination.icon, size: 24, color: color),
          const SizedBox(height: 3),
          Text(destination.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ],
      ),
    );
  }
}
