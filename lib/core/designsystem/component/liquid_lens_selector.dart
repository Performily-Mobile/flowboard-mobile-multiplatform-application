import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Row of equal options with a liquid glass lens on the selected one.
///
/// Used by the bottom bar and by the tab selectors. Sliding a finger along the row drags the lens:
/// it follows the finger with a short, liquid delay, stretches in the direction it moves, grows and
/// turns clear while held, and magnifies and tints the option under it. On release it springs to
/// the nearest option (or the next one on a quick flick). A tap also works.
///
/// Every option is drawn twice by [itemBuilder]: plain outside the lens and highlighted inside it,
/// so an option half covered by the lens is half highlighted. Only the plain copy is read by
/// screen readers, with [labelOf] as its name. When the phone asks to reduce animations the lens
/// moves without stretching or bouncing.
class LiquidLensSelector extends StatefulWidget {
  /// Creates the selector.
  const LiquidLensSelector({
    super.key,
    required this.count,
    required this.selectedIndex,
    required this.onSelect,
    required this.itemBuilder,
    required this.labelOf,
    required this.background,
    required this.restFill,
    required this.clearFill,
    required this.accent,
    this.tint = Colors.transparent,
    this.height = 64,
    this.padding = 6,
    this.lensGap = 3,
    this.minLensWidth = 0,
    this.growth = 0.26,
    this.magnify = 0.12,
    this.glow = false,
    this.enabled = true,
  });

  final int count;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Draws option [index]; [inLens] is true for the highlighted copy seen through the lens.
  final Widget Function(BuildContext context, int index, bool inLens) itemBuilder;

  /// Name of each option for screen readers.
  final String Function(int index) labelOf;

  /// Surface under the options (glass bar or track); it fills the selector.
  final Widget background;

  /// Body of the lens while it rests.
  final Color restFill;

  /// Body of the lens while the finger holds it.
  final Color clearFill;

  /// Color of the glow and of the faint tint at rest.
  final Color accent;

  /// Tint laid on the lens while it rests.
  final Color tint;

  final double height;

  /// Space between the edge of the selector and the options.
  final double padding;

  /// Space between the lens and the edges of its option.
  final double lensGap;
  final double minLensWidth;

  /// How much the lens grows while held (0.26 is 26 %).
  final double growth;

  /// How much the option under the lens is magnified while held.
  final double magnify;

  /// Soft halo of [accent] around the lens (motion effects).
  final bool glow;
  final bool enabled;

  @override
  State<LiquidLensSelector> createState() => _LiquidLensSelectorState();
}

class _LiquidLensSelectorState extends State<LiquidLensSelector> with TickerProviderStateMixin {
  /// Slightly bouncy spring: the lens overshoots a little and settles, like a drop of liquid.
  static const SpringDescription _spring = SpringDescription(mass: 1, stiffness: 420, damping: 30);

  /// Position of the lens in options: 0 is the first one, 1.5 is halfway between the second and third.
  late final AnimationController _position =
      AnimationController.unbounded(vsync: this, value: widget.selectedIndex.toDouble());

  /// 0 while the lens rests, 1 while the finger holds it.
  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 280),
  );

  /// Moves the lens toward the finger every frame while dragging.
  late final _follower = createTicker(_onFollowTick);

  late int _target = widget.selectedIndex;
  double _itemWidth = 1;
  double _fingerTarget = 0;
  int _fingerIndex = 0;
  bool _dragging = false;
  Duration _lastTick = Duration.zero;

  /// Smoothed speed of the lens while dragging, in pixels per second.
  double _dragSpeed = 0;

  int get _count => widget.count;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didUpdateWidget(LiquidLensSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The selection changed from outside (back button, another screen).
    if (!_dragging && widget.selectedIndex != _target) _settleAt(widget.selectedIndex, 0);
  }

  @override
  void dispose() {
    _follower.dispose();
    _position.dispose();
    _lift.dispose();
    super.dispose();
  }

  double _positionAt(double dx) =>
      ((dx - widget.padding) / _itemWidth - 0.5).clamp(0.0, (_count - 1).toDouble());

  int _indexAt(double dx) => ((dx - widget.padding) / _itemWidth).floor().clamp(0, _count - 1);

  void _settleAt(int index, double velocity) {
    _target = index;
    if (_reduceMotion) {
      _position.animateTo(index.toDouble(), duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
      return;
    }
    _position.animateWith(SpringSimulation(_spring, _position.value, index.toDouble(), velocity));
  }

  void _select(int index, {double velocity = 0}) {
    _settleAt(index, velocity);
    widget.onSelect(index);
  }

  void _onTapDown(TapDownDetails details) => _lift.forward();

  void _onTapUp(TapUpDetails details) {
    final int index = _indexAt(details.localPosition.dx);
    if (index != widget.selectedIndex) HapticFeedback.selectionClick();
    _select(index);
    _lift.forward().whenCompleteOrCancel(() {
      if (mounted && !_dragging) _lift.reverse();
    });
  }

  void _onTapCancel() {
    if (!_dragging) _lift.reverse();
  }

  void _onDragStart(DragStartDetails details) {
    _dragging = true;
    _position.stop();
    _lift.forward();
    _fingerTarget = _positionAt(details.localPosition.dx);
    _fingerIndex = _fingerTarget.round();
    _dragSpeed = 0;
    _lastTick = Duration.zero;
    if (!_follower.isActive) _follower.start();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _fingerTarget = _positionAt(details.localPosition.dx);
    final int index = _fingerTarget.round();
    if (index != _fingerIndex) {
      _fingerIndex = index;
      HapticFeedback.selectionClick();
    }
  }

  void _onDragEnd(DragEndDetails details) => _endDrag(details.velocity.pixelsPerSecond.dx / _itemWidth);

  void _endDrag(double velocity) {
    if (!_dragging) return;
    _dragging = false;
    _follower.stop();
    _lift.reverse();
    // A quick flick carries the lens one option further than where the finger left it.
    final double projected = _fingerTarget + velocity * 0.1;
    final int index = projected.round().clamp(0, _count - 1);
    _dragSpeed = 0;
    _select(index, velocity: _reduceMotion ? 0 : velocity);
  }

  void _onFollowTick(Duration elapsed) {
    final double dt =
        ((elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond).clamp(1 / 240, 1 / 20);
    _lastTick = elapsed;
    final double before = _position.value;
    final double follow = _reduceMotion ? 1 : 1 - math.exp(-dt * 22);
    final double next = before + (_fingerTarget - before) * follow;
    final double speed = (next - before) * _itemWidth / dt;
    _dragSpeed += (speed - _dragSpeed) * 0.35;
    _position.value = next;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          _itemWidth = (constraints.maxWidth - widget.padding * 2) / _count;
          final bool enabled = widget.enabled;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: enabled ? _onTapDown : null,
            onTapUp: enabled ? _onTapUp : null,
            onTapCancel: enabled ? _onTapCancel : null,
            onHorizontalDragStart: enabled ? _onDragStart : null,
            onHorizontalDragUpdate: enabled ? _onDragUpdate : null,
            onHorizontalDragEnd: enabled ? _onDragEnd : null,
            onHorizontalDragCancel: enabled ? () => _endDrag(0) : null,
            child: AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[_position, _lift]),
              builder: (BuildContext context, Widget? child) => _buildContent(context, constraints.maxWidth),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, double width) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool reduceMotion = _reduceMotion;
    final double height = widget.height;

    final double lift = Curves.easeOut.transform(_lift.value);
    final double position = _position.value.clamp(-0.2, _count - 0.8);
    final double speed = _dragging ? _dragSpeed : _position.velocity * _itemWidth;
    final double stretch = reduceMotion ? 0 : (speed.abs() / 2200).clamp(0.0, 0.42);

    // The lens grows while held, a little past the edges, and stretches as it moves.
    final double grow = 1 + widget.growth * lift;
    final double lensWidth =
        math.max(_itemWidth - widget.lensGap * 2, widget.minLensWidth) * grow * (1 + stretch);
    final double lensHeight = (height - widget.padding * 2) * grow * (1 - stretch * 0.22);
    final double centerX = widget.padding + _itemWidth * (position + 0.5);
    final Rect lens = Rect.fromCenter(center: Offset(centerX, height / 2), width: lensWidth, height: lensHeight);
    final RRect lensShape = RRect.fromRectAndRadius(lens, Radius.circular(lens.height / 2));
    final double magnify = 1 + widget.magnify * lift + 0.04 * stretch;
    final Alignment lensAlignment = Alignment(centerX / width * 2 - 1, 0);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(child: widget.background),
        // Options outside the lens.
        Positioned.fill(
          child: ClipPath(
            clipper: _OutsideLensClipper(lensShape),
            child: _row(context, inLens: false),
          ),
        ),
        Positioned.fromRect(
          rect: lens,
          child: IgnorePointer(
            child: CustomPaint(
              painter: LiquidLensPainter(
                lift: lift,
                isDark: isDark,
                glow: widget.glow,
                accent: widget.accent,
                restFill: widget.restFill,
                clearFill: widget.clearFill,
                tint: widget.tint,
              ),
            ),
          ),
        ),
        // Options seen through the lens: highlighted and slightly magnified.
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _LensClipper(lensShape),
                child: Transform.scale(
                  scale: magnify,
                  alignment: lensAlignment,
                  child: _row(context, inLens: true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, {required bool inLens}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.padding),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _count; i++)
            Expanded(
              child: inLens
                  ? widget.itemBuilder(context, i, true)
                  : Semantics(
                      button: true,
                      selected: i == widget.selectedIndex,
                      enabled: widget.enabled,
                      label: widget.labelOf(i),
                      excludeSemantics: true,
                      onTap: widget.enabled ? () => _select(i) : null,
                      child: widget.itemBuilder(context, i, false),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Paints a glass lens: translucent body, top gloss, specular rim and, while held, a faint prism
/// edge. With [glow] it also gets a soft halo of the [accent] color.
class LiquidLensPainter extends CustomPainter {
  /// Creates the painter.
  LiquidLensPainter({
    required this.lift,
    required this.isDark,
    required this.glow,
    required this.accent,
    required this.restFill,
    required this.clearFill,
    this.tint = Colors.transparent,
  });

  /// 0 at rest, 1 while held.
  final double lift;
  final bool isDark;
  final bool glow;
  final Color accent;
  final Color restFill;
  final Color clearFill;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect shape = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));

    // Shadow and glow only outside the lens, so its clear body does not turn grey.
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(48))
        ..addRRect(shape),
    );
    if (glow) {
      canvas.drawRRect(
        shape.inflate(2),
        Paint()
          ..color = accent.withValues(alpha: (isDark ? 0.38 : 0.24) * (0.6 + 0.4 * lift))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }
    canvas.drawRRect(
      shape.shift(Offset(0, 2 + 3 * lift)),
      Paint()
        ..color = Colors.black.withValues(alpha: (isDark ? 0.35 : 0.10) * (0.5 + 0.5 * lift))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 8 * lift),
    );
    canvas.restore();

    // Body: frosted while resting, clear while held.
    canvas.drawRRect(shape, Paint()..color = Color.lerp(restFill, clearFill, lift)!);
    if (tint.a > 0) {
      canvas.drawRRect(shape, Paint()..color = tint.withValues(alpha: tint.a * (1 - lift)));
    }

    canvas.save();
    canvas.clipRRect(shape);
    // Gloss on the top half and a bright line at the bottom, like light bent by the glass.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.white.withValues(alpha: (isDark ? 0.18 : 0.45) * (0.7 + 0.3 * lift)),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.55],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[
            Colors.white.withValues(alpha: (isDark ? 0.06 : 0.12) + 0.25 * lift),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.25],
        ).createShader(rect),
    );
    canvas.restore();

    // Specular rim, brighter at the top left and bottom right.
    final double rimWidth = 1.2 + 0.4 * lift;
    canvas.drawRRect(
      shape.deflate(rimWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? <Color>[const Color(0x8CFFFFFF), const Color(0x1AFFFFFF), const Color(0x66FFFFFF)]
              : <Color>[const Color(0xF2FFFFFF), const Color(0x40FFFFFF), const Color(0xBFFFFFFF)],
        ).createShader(rect),
    );

    // Prism edge while held: a faint rainbow, as light splits at the border of the glass.
    if (lift > 0.01) {
      final double alpha = (glow ? 0.5 : 0.3) * lift;
      canvas.drawRRect(
        shape.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..shader = SweepGradient(
            colors: <Color>[
              const Color(0xFF7FB7FF).withValues(alpha: alpha),
              const Color(0xFFFF9EC7).withValues(alpha: alpha),
              const Color(0xFF8CF0D8).withValues(alpha: alpha),
              const Color(0xFFFFE29A).withValues(alpha: alpha),
              const Color(0xFF7FB7FF).withValues(alpha: alpha),
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(LiquidLensPainter oldDelegate) =>
      oldDelegate.lift != lift ||
      oldDelegate.isDark != isDark ||
      oldDelegate.glow != glow ||
      oldDelegate.accent != accent ||
      oldDelegate.restFill != restFill ||
      oldDelegate.clearFill != clearFill ||
      oldDelegate.tint != tint;
}

class _LensClipper extends CustomClipper<Path> {
  _LensClipper(this.shape);

  final RRect shape;

  @override
  Path getClip(Size size) => Path()..addRRect(shape);

  @override
  bool shouldReclip(_LensClipper oldClipper) => oldClipper.shape != shape;
}

class _OutsideLensClipper extends CustomClipper<Path> {
  _OutsideLensClipper(this.shape);

  final RRect shape;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(shape);

  @override
  bool shouldReclip(_OutsideLensClipper oldClipper) => oldClipper.shape != shape;
}
