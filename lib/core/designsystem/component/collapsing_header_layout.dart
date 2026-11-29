import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/app_background.dart';
import 'package:flowboard/core/designsystem/appearance/living_background_clock.dart';
import 'package:flowboard/core/designsystem/component/glass_background.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';

/// Layout whose header (search box, filters, tabs) slides away while the list scrolls down and
/// comes back as soon as the user scrolls up, like the search bar of Gmail.
///
/// While the list is at the top the header is fully clear, so it does not draw a band under the
/// title. As soon as content scrolls under it, it fades into a blurred glass strip (like the bars
/// of iOS), so the list stays readable behind it. Over a flat background the glass also gets a
/// veil of the background color; over a background with lights the veil is left almost clear,
/// because a flat color would show as a band against those lights. The content
/// must be scrollable (usually a [ListView]) and must apply the padding given by
/// [contentBuilder] so its first item starts below the header.
class CollapsingHeaderLayout extends StatefulWidget {
  /// Creates the layout.
  ///
  /// [header] is the collapsing block, [contentBuilder] builds the scrollable content with the
  /// padding that leaves room for the header, whenever [showHeaderKey] changes the header is
  /// shown again (pass something that changes when the content may stop being scrollable), and
  /// [onHeaderVisibilityChanged] tells when at least half of the header is visible, which is
  /// useful to expand or shrink a floating button.
  const CollapsingHeaderLayout({
    super.key,
    required this.header,
    required this.contentBuilder,
    this.showHeaderKey,
    this.onHeaderVisibilityChanged,
  });

  final Widget header;
  final Widget Function(BuildContext context, EdgeInsets contentPadding) contentBuilder;
  final Object? showHeaderKey;
  final ValueChanged<bool>? onHeaderVisibilityChanged;

  @override
  State<CollapsingHeaderLayout> createState() => _CollapsingHeaderLayoutState();
}

class _CollapsingHeaderLayoutState extends State<CollapsingHeaderLayout> {
  final GlobalKey _headerKey = GlobalKey();
  double _offset = 0;
  double _height = 0;
  bool _headerVisible = true;
  bool _scrolledUnder = false;

  @override
  void didUpdateWidget(CollapsingHeaderLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showHeaderKey != widget.showHeaderKey) {
      _offset = 0;
      // This runs while the screen is being built, so the screen is told after the frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportVisibility();
      });
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      final bool under = notification.metrics.extentBefore > 0.5;
      if (under != _scrolledUnder) setState(() => _scrolledUnder = under);
    }
    if (notification is ScrollUpdateNotification &&
        notification.depth == 0 &&
        notification.metrics.axis == Axis.vertical) {
      final double delta = notification.scrollDelta ?? 0;
      final double next = (_offset - delta).clamp(-_height, 0.0);
      if (next != _offset) {
        setState(() => _offset = next);
        _reportVisibility();
      }
    }
    return false;
  }

  void _reportVisibility() {
    final bool visible = _height == 0 || _offset > -_height / 2;
    if (visible != _headerVisible) {
      _headerVisible = visible;
      widget.onHeaderVisibilityChanged?.call(visible);
    }
  }

  void _measureHeader() {
    final double? measured = _headerKey.currentContext?.size?.height;
    if (measured != null && measured != _height) {
      setState(() => _height = measured);
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlassTokens tokens = GlassTokens.of(context);
    final Color veil = _veil(context, tokens);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measureHeader();
    });

    return ClipRect(
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: <Widget>[
            widget.contentBuilder(context, EdgeInsets.only(top: _height)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Transform.translate(
                offset: Offset(0, _offset),
                child: ClipRect(
                  key: _headerKey,
                  child: TweenAnimationBuilder<double>(
                    // With more contrast the header keeps its opaque veil, as before.
                    tween: Tween<double>(end: _scrolledUnder || tokens.blurSigma == 0 ? 1 : 0),
                    // Without animations (reduced motion) the glass just appears.
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: widget.header,
                    builder: (BuildContext context, double t, Widget? header) {
                      final double sigma = tokens.blurSigma * t;
                      // The filter stays in the tree (only disabled) so the header, which may
                      // hold a focused search field, is never rebuilt from scratch.
                      return BackdropFilter(
                        enabled: sigma > 0,
                        filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: veil.withValues(alpha: veil.a * t)),
                          child: header,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Background-colored veil behind the header.
  ///
  /// It uses the base color of the current background (already tinted by the palette), so it
  /// matches what is painted behind it. The full [GlassTokens.headerOpacity] is only safe over a
  /// flat background; with lights under the header any flat veil leaves a visible band, so it is
  /// almost clear and the blur alone keeps the list readable behind it.
  Color _veil(BuildContext context, GlassTokens tokens) {
    if (MediaQuery.highContrastOf(context)) return tokens.background;
    final BackgroundPalette palette = backgroundPaletteOf(context);
    final bool flat = palette.isFlat && LivingBackgroundClock.of(context) == null;
    return palette.top.withValues(alpha: flat ? tokens.headerOpacity : 0.12);
  }
}
