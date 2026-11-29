import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';

/// Flowboard logo: a blue rounded square with three white bars, the same drawing as the app icon.
///
/// [barProgress] grows each bar from its left edge, from 0 (hidden) to 1 (full length); the intro of
/// the sign-in screen uses it to draw the bars one after another.
class FlowboardLogo extends StatelessWidget {
  /// Creates the logo with its [size] and, optionally, how much of each bar is drawn.
  const FlowboardLogo({super.key, this.size = 24, this.barProgress = const <double>[1, 1, 1]});

  final double size;

  /// Length of the top, middle and bottom bars, each between 0 and 1 (a little above 1 while it
  /// bounces).
  final List<double> barProgress;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _FlowboardLogoPainter(barProgress)),
    );
  }
}

/// Draws the logo on a 30 x 30 grid scaled to the canvas.
class _FlowboardLogoPainter extends CustomPainter {
  const _FlowboardLogoPainter(this.barProgress);

  final List<double> barProgress;

  static const List<List<double>> _bars = <List<double>>[
    <double>[7, 8.05, 15],
    <double>[7, 13.85, 11],
    <double>[7, 19.65, 7],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.width / 30;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(9 * unit)),
      Paint()..color = AppColors.primary,
    );
    final Paint bar = Paint()..color = Colors.white;
    for (int i = 0; i < _bars.length; i++) {
      final List<double> b = _bars[i];
      final double progress = i < barProgress.length ? barProgress[i] : 1;
      if (progress <= 0) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(b[0] * unit, b[1] * unit, b[2] * unit * progress, 2.3 * unit),
          Radius.circular(1.15 * unit),
        ),
        bar,
      );
    }
  }

  @override
  bool shouldRepaint(_FlowboardLogoPainter oldDelegate) => !listEquals(oldDelegate.barProgress, barProgress);
}
