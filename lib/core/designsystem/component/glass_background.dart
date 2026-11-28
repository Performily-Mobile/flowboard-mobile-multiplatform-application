import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/app_background.dart';
import 'package:flowboard/core/designsystem/appearance/app_palette.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_settings.dart';
import 'package:flowboard/core/designsystem/appearance/living_background_clock.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';

/// Colors of the background chosen in "Apariencia", tinted with the chosen color palette.
///
/// Pass [background] to get another background with the current palette and brightness, as the
/// previews of the picker do.
BackgroundPalette backgroundPaletteOf(BuildContext context, {AppBackground? background}) {
  final AppearanceSettings? settings = AppearanceScope.maybeOf(context);
  return BackgroundPalette.of(
    background ?? settings?.background ?? AppBackground.classic,
    Theme.of(context).brightness,
    palette: settings?.palette ?? AppPalette.flowboard,
  );
}

/// Background painted behind every screen.
///
/// It follows the background and the color palette chosen in "Apariencia". The classic one is the same flat color the
/// app always had. With the motion effects on, its soft lights drift slowly; when the phone asks
/// for more contrast it turns into one opaque color.
class GlassBackground extends StatelessWidget {
  /// Creates the background with the screen [child] on top.
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final GlassTokens tokens = GlassTokens.of(context);
    if (MediaQuery.highContrastOf(context)) return ColoredBox(color: tokens.background, child: child);

    final BackgroundPalette palette = backgroundPaletteOf(context);
    final Animation<double>? clock = LivingBackgroundClock.of(context);
    if (palette.isFlat && clock == null) return ColoredBox(color: palette.top, child: child);

    return CustomPaint(
      painter: BackgroundPainter(palette: palette, clock: clock),
      // The screen keeps its own layer, so the moving lights do not repaint its content.
      child: RepaintBoundary(child: child),
    );
  }
}

/// Paints a [BackgroundPalette]; with a [clock] its lights drift and breathe.
///
/// Also used by the previews of the background picker.
class BackgroundPainter extends CustomPainter {
  /// Creates the painter.
  BackgroundPainter({required this.palette, this.clock}) : super(repaint: clock);

  final BackgroundPalette palette;

  /// Shared clock of the living background; null when it is still.
  final Animation<double>? clock;

  /// Largest drift of a light, as a share of the screen.
  static const double _driftX = 0.18;
  static const double _driftY = 0.14;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint base = Paint();
    if (palette.top == palette.bottom) {
      base.color = palette.top;
    } else {
      base.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[palette.top, palette.bottom],
      ).createShader(rect);
    }
    canvas.drawRect(rect, base);

    final Animation<double>? animation = clock;
    final bool alive = animation != null;
    final List<BackgroundField> fields =
        alive ? <BackgroundField>[...palette.fields, ...palette.livingFields] : palette.fields;
    final double t = animation?.value ?? 0;
    final double longest = size.longestSide;

    for (int i = 0; i < fields.length; i++) {
      final BackgroundField field = fields[i];
      Alignment center = field.center;
      double radius = field.radius;
      if (alive) {
        // Whole-number frequencies, so the loop restarts without a jump.
        final double angle = 2 * math.pi * (t + field.phase);
        center = Alignment(
          center.x + _driftX * math.sin(angle + i),
          center.y + _driftY * math.cos(2 * angle + i * 1.7),
        );
        radius *= 1 + 0.08 * math.sin(angle + i * 2.1);
      }
      final Offset origin = center.alongSize(size);
      final double extent = radius * longest;
      final Color color = field.color;
      final Paint light = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color,
            color.withValues(alpha: color.a * 0.45),
            color.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: origin, radius: extent));
      canvas.drawCircle(origin, extent, light);
    }
  }

  @override
  bool shouldRepaint(BackgroundPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.clock != clock;
}
