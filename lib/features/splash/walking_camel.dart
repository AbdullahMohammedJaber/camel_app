import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:camel_market/util/constants/app_colors.dart';

/// A camel walking in place, drawn in code so its legs can move: a sandy
/// coat, one hump and a long curved neck, facing right.
///
/// The legs follow a camel's pace: the front and back leg on the same side
/// move together, left pair then right pair, slowly and heavily. Each foot
/// rolls back along the ground, then lifts and swings forward. The body
/// sways with each step and the head nods on the long neck.
class WalkingCamel extends StatefulWidget {
  const WalkingCamel({
    super.key,
    this.size = 60,
    this.stride = const Duration(milliseconds: 1500),
  });

  /// Width and height of the square the camel is drawn in.
  final double size;

  /// How long one full stride (both pairs of legs) takes.
  final Duration stride;

  @override
  State<WalkingCamel> createState() => _WalkingCamelState();
}

class _WalkingCamelState extends State<WalkingCamel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: widget.stride,
    vsync: this,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _CamelPainter(_controller),
      ),
    );
  }
}

class _CamelPainter extends CustomPainter {
  _CamelPainter(this.stride) : super(repaint: stride);

  final Animation<double> stride;

  // Drawn on a 60 × 60 grid, scaled to the widget's size.
  static const double _grid = 60;
  static const double _ground = 54;
  static const double _upper = 11;
  static const double _lower = 12.2;

  /// Share of a stride each foot spends on the ground.
  static const double _stance = 0.6;

  /// How far a leg swings each way from straight down, in radians.
  static const double _swing = 0.32;

  /// Where the body sways around.
  static const Offset _pivot = Offset(25, 28);

  static const Color _coat = AppColors.primary;
  static final Color _coatFar = Color.lerp(_coat, AppColors.secondary, 0.3)!;
  static const Color _dark = AppColors.secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final t = stride.value;
    canvas.save();
    canvas.scale(size.width / _grid, size.height / _grid);

    // A slight dip with each pair of feet, and a slow sway.
    final rise = 0.7 * math.cos(4 * math.pi * t);
    final sway = 0.025 * math.sin(2 * math.pi * t);
    // The head nods forward and down with each step.
    final nod = math.sin(4 * math.pi * (t - 0.1));
    Offset body(Offset p) => _rotate(p, sway) + Offset(0, rise);

    _drawShadow(canvas);

    // Far-side (left) legs behind the body; a pair moves together.
    _drawLeg(canvas, body(const Offset(14, 31)), t, front: false, far: true);
    _drawLeg(
      canvas,
      body(const Offset(32, 32)),
      t - 0.04,
      front: true,
      far: true,
    );

    canvas.save();
    canvas.translate(0, rise);
    canvas.translate(_pivot.dx, _pivot.dy);
    canvas.rotate(sway);
    canvas.translate(-_pivot.dx, -_pivot.dy);
    _drawTail(canvas, t);
    _drawBody(canvas, nod);
    canvas.restore();

    // Near-side (right) legs in front of the body, half a stride later.
    _drawLeg(
      canvas,
      body(const Offset(17, 32)),
      t - 0.5,
      front: false,
      far: false,
    );
    _drawLeg(
      canvas,
      body(const Offset(35, 33)),
      t - 0.54,
      front: true,
      far: false,
    );

    canvas.restore();
  }

  Offset _rotate(Offset p, double angle) {
    final d = p - _pivot;
    final c = math.cos(angle);
    final s = math.sin(angle);
    return _pivot + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  }

  void _drawShadow(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(25, _ground + 1.8),
        width: 38,
        height: 3.2,
      ),
      Paint()..color = _dark.withValues(alpha: 0.14),
    );
  }

  /// One long leg from [hip], with a wide padded foot.
  void _drawLeg(
    Canvas canvas,
    Offset hip,
    double phase, {
    required bool front,
    required bool far,
  }) {
    final p = phase % 1.0;
    Offset knee;
    Offset foot;
    if (p < _stance) {
      // On the ground: the foot stays planted and rolls back.
      final angle = lerpDouble(_swing, -_swing, p / _stance)!;
      final target = Offset(
        hip.dx + (_upper + _lower) * math.sin(angle),
        _ground,
      );
      // Front knees point forward, hocks point back.
      (knee, foot) = _reachFor(hip, target, front ? -1 : 1);
    } else {
      // In the air: lift with a bent knee, swing forward, set down.
      final s = (p - _stance) / (1 - _stance);
      final angle = lerpDouble(-_swing, _swing, Curves.easeInOut.transform(s))!;
      final bend = (front ? 1.0 : 0.7) * math.sin(math.pi * s);
      knee = hip + Offset(math.sin(angle), math.cos(angle)) * _upper;
      final shin = angle - bend;
      foot = knee + Offset(math.sin(shin), math.cos(shin)) * _lower;
      if (foot.dy > _ground) foot = Offset(foot.dx, _ground);
    }

    final color = far ? _coatFar : _coat;
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(hip, knee, paint..strokeWidth = 3.6);
    canvas.drawLine(knee, foot, paint..strokeWidth = 2.4);
    // Knee callus.
    canvas.drawCircle(knee, 1.5, Paint()..color = color);
    // Wide soft foot.
    canvas.drawOval(
      Rect.fromCenter(
        center: foot + const Offset(0.6, 0),
        width: 4.4,
        height: 1.8,
      ),
      Paint()..color = far ? _dark.withValues(alpha: 0.6) : _dark,
    );
  }

  /// Knee and foot for a leg from [hip] reaching [target]; [side] picks
  /// which way the joint bends.
  (Offset, Offset) _reachFor(Offset hip, Offset target, double side) {
    var delta = target - hip;
    var dist = delta.distance;
    const longest = _upper + _lower - 0.01;
    if (dist > longest) {
      target = hip + delta / dist * longest;
      delta = target - hip;
      dist = longest;
    }
    final cosA =
        (_upper * _upper + dist * dist - _lower * _lower) / (2 * _upper * dist);
    final a = math.acos(cosA.clamp(-1.0, 1.0));
    final toKnee = math.atan2(delta.dy, delta.dx) + side * a;
    final knee = hip + Offset(math.cos(toKnee), math.sin(toKnee)) * _upper;
    return (knee, target);
  }

  /// Body and hump, then the long neck that dips forward and rises to the
  /// head, which nods by [nod] (-1 to 1).
  void _drawBody(Canvas canvas, double nod) {
    Path oval(Offset c, double w, double h) =>
        Path()..addOval(Rect.fromCenter(center: c, width: w, height: h));

    var shape = oval(const Offset(25, 27.5), 28, 12);
    for (final part in [
      oval(const Offset(23, 19.5), 16, 14), // hump
      oval(const Offset(14, 26.5), 10, 10), // rump
      oval(const Offset(35, 28), 11, 11), // chest
    ]) {
      shape = Path.combine(PathOperation.union, shape, part);
    }
    final coat = Paint()..color = _coat;
    canvas.drawPath(shape, coat);

    // The head moves forward and down on a nod; the neck follows it.
    final head = Offset(51 + 0.8 * nod, 14 + 0.9 * nod);
    canvas.drawPath(
      Path()
        ..moveTo(35, 24)
        ..quadraticBezierTo(45, 34, head.dx - 4, head.dy + 5)
        ..lineTo(head.dx - 2.5, head.dy + 0.5),
      Paint()
        ..color = _coat
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(0.18 + 0.05 * nod);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 11, height: 5.6),
        const Radius.circular(2.8),
      ),
      coat,
    );
    // Ear.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-3.5, -3), width: 2.2, height: 3),
      coat,
    );
    canvas.drawCircle(const Offset(-1, -1), 0.8, Paint()..color = _dark);
    // Mouth line on the muzzle.
    canvas.drawLine(
      const Offset(3, 1.8),
      const Offset(5.2, 1.6),
      Paint()
        ..color = _dark.withValues(alpha: 0.6)
        ..strokeWidth = 0.6,
    );
    canvas.restore();
  }

  /// Thin tail with a dark tuft, swinging a little.
  void _drawTail(Canvas canvas, double t) {
    final swing = 1.2 * math.sin(2 * math.pi * t);
    final end = Offset(9.5 + swing, 35);
    canvas.drawPath(
      Path()
        ..moveTo(10, 24)
        ..quadraticBezierTo(8, 29, end.dx, end.dy),
      Paint()
        ..color = _coatFar
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: end + const Offset(0, 1.2),
        width: 2.4,
        height: 3.4,
      ),
      Paint()..color = _dark,
    );
  }

  @override
  bool shouldRepaint(_CamelPainter oldDelegate) => oldDelegate.stride != stride;
}
