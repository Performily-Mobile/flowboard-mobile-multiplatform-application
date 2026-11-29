import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';
import 'package:flowboard/core/designsystem/component/liquid_lens_selector.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';

/// Pill-shaped glass tab selector used for every set of tabs and single-choice switch.
///
/// Up to three options always share the width equally, so every screen draws the same full-width
/// bar (a long label is shortened with an ellipsis). There the selected option sits under a
/// liquid glass lens, the same as the bottom bar: the finger can slide it from one option to
/// another. With more options the row scrolls horizontally and the selected option is a raised
/// pill of stronger glass.
class FlowboardTabs<T> extends StatelessWidget {
  /// Creates the selector with its [options], the [selected] one, the [onSelect] callback and
  /// [labelOf], which returns the text of each option. [enabled] false ignores taps.
  const FlowboardTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    required this.labelOf,
    this.enabled = true,
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onSelect;
  final String Function(T option) labelOf;
  final bool enabled;

  static const int _maxEqualWidthOptions = 3;

  /// Track behind the options: a light shade of whatever is behind it, so it takes the color of
  /// the chosen background and palette instead of a fixed gray. With more contrast it stays solid.
  static Color _track(BuildContext context, GlassTokens tokens) {
    if (MediaQuery.highContrastOf(context)) return tokens.track;
    return Theme.of(context).brightness == Brightness.dark ? const Color(0x59000000) : const Color(0x12101828);
  }

  @override
  Widget build(BuildContext context) {
    final GlassTokens tokens = GlassTokens.of(context);
    final List<String> labels = options.map(labelOf).toList();
    final bool fillWidth = options.length <= _maxEqualWidthOptions;
    if (fillWidth && options.isNotEmpty) return _buildLens(context, tokens, labels);

    final Row row = Row(
      mainAxisSize: fillWidth ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < options.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 4),
          if (fillWidth)
            Expanded(child: _buildPill(labels[i], options[i]))
          else
            _buildPill(labels[i], options[i]),
        ],
      ],
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: _track(context, tokens),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: fillWidth ? row : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row),
      ),
    );
  }

  Widget _buildLens(BuildContext context, GlassTokens tokens, List<String> labels) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final int selectedIndex = options.indexOf(selected);
    return LiquidLensSelector(
      count: options.length,
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      onSelect: (int index) => onSelect(options[index]),
      enabled: enabled,
      height: 48,
      padding: 4,
      lensGap: 2,
      growth: 0.18,
      magnify: 0.06,
      glow: AppearanceScope.motionOf(context),
      accent: scheme.primary,
      restFill: tokens.surface,
      clearFill: isDark ? tokens.surface.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.35),
      labelOf: (int index) => labels[index],
      background: DecoratedBox(
        decoration: ShapeDecoration(color: _track(context, tokens), shape: const StadiumBorder()),
      ),
      itemBuilder: (BuildContext context, int index, bool inLens) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            labels[index],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: inLens ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: inLens ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String text, T option) {
    return _TabPill(
      text: text,
      selected: option == selected,
      enabled: enabled,
      onTap: () => onSelect(option),
    );
  }
}

/// Index-based version of [FlowboardTabs] for screens that keep the selected tab as a number.
class FlowboardIndexTabs extends StatelessWidget {
  /// Creates the selector with the [labels] of each tab, the [selectedIndex] and [onSelect].
  const FlowboardIndexTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return FlowboardTabs<int>(
      options: List<int>.generate(labels.length, (int index) => index),
      selected: selectedIndex,
      onSelect: onSelect,
      labelOf: (int index) => labels[index],
    );
  }
}

/// One option of the selector: a pill that turns into a raised glass chip when selected.
class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.text,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final GlassTokens tokens = GlassTokens.of(context);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: selected ? tokens.surface : Colors.transparent,
            shape: const StadiumBorder(),
            shadows: selected ? tokens.raised : null,
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
