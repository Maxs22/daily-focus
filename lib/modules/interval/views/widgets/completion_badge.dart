import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Celebration badge for a finished workout: scalloped seal with a check,
/// laurel branches on both sides, confetti and a soft glow. It pops in once.
class CompletionBadge extends StatelessWidget {
  const CompletionBadge({super.key, this.size = 200});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Entrenamiento completo',
      image: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutBack,
        builder: (context, t, _) => SizedBox(
          width: size,
          height: size * .85,
          child: CustomPaint(
            painter: _BadgePainter(
              progress: t,
              accent: scheme.primary,
              leaf: Color.lerp(scheme.primary, scheme.onSurfaceVariant, .55)!,
              confetti: [scheme.primary, scheme.tertiary, scheme.onSurface],
              check: Color.lerp(scheme.primary, Colors.black, .78)!,
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter({
    required this.progress,
    required this.accent,
    required this.leaf,
    required this.confetti,
    required this.check,
  });

  /// 0..1 entry animation (may overshoot slightly with easeOutBack).
  final double progress;
  final Color accent;
  final Color leaf;
  final List<Color> confetti;
  final Color check;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200; // design grid is 200 x 170
    final c = Offset(size.width / 2, size.height / 2 + 4 * s);
    final appear = progress.clamp(0.0, 1.0);

    // Glow behind everything.
    canvas.drawCircle(
      c,
      90 * s,
      Paint()
        ..shader = RadialGradient(colors: [
          accent.withValues(alpha: .38 * appear),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: c, radius: 90 * s)),
    );

    _confetti(canvas, c, s, appear);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(progress);
    _laurel(canvas, s, left: true);
    _laurel(canvas, s, left: false);
    _seal(canvas, s);
    canvas.restore();
  }

  void _laurel(Canvas canvas, double s, {required bool left}) {
    final dir = left ? -1.0 : 1.0;
    final radius = 62 * s;
    // Branch sweeps from the bottom (near the seal) up the side.
    const start = math.pi * .62, end = math.pi * 1.18;
    Offset at(double a) =>
        Offset(dir * -math.cos(a) * radius, math.sin(a) * radius * -1);
    final stem = Paint()
      ..color = leaf
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(at(start).dx, at(start).dy);
    for (var i = 1; i <= 24; i++) {
      final p = at(start + (end - start) * i / 24);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, stem);

    final fill = Paint()..color = leaf;
    const leaves = 7;
    for (var i = 0; i < leaves; i++) {
      final a = start + (end - start) * (i + .5) / leaves;
      final p = at(a);
      // Tangent of the branch, pointing upward along it.
      final next = at(a + .01);
      final tangent = math.atan2(next.dy - p.dy, next.dx - p.dx);
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(tangent + side * .75);
        final len = (17 - i * .9) * s;
        canvas.drawPath(_leafPath(len, len * .42), fill);
        canvas.restore();
      }
    }
    // Leaf at the tip.
    final tip = at(end);
    final beforeTip = at(end - .01);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(math.atan2(tip.dy - beforeTip.dy, tip.dx - beforeTip.dx));
    canvas.drawPath(_leafPath(12 * s, 5 * s), fill);
    canvas.restore();
  }

  /// Leaf along +x from the origin.
  Path _leafPath(double length, double width) => Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(length * .5, -width, length, 0)
    ..quadraticBezierTo(length * .5, width, 0, 0)
    ..close();

  void _seal(Canvas canvas, double s) {
    const bumps = 12;
    final outer = Path();
    for (var i = 0; i <= 180; i++) {
      final a = i / 180 * math.pi * 2;
      final r = (41 + 3.6 * math.cos(bumps * a)) * s;
      final p = Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? outer.moveTo(p.dx, p.dy) : outer.lineTo(p.dx, p.dy);
    }
    outer.close();
    final bounds = Rect.fromCircle(center: Offset.zero, radius: 45 * s);

    canvas.drawPath(
      outer.shift(Offset(0, 3 * s)),
      Paint()
        ..color = Colors.black.withValues(alpha: .35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * s),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, Colors.white, .55)!,
            accent,
            Color.lerp(accent, Colors.black, .25)!,
          ],
        ).createShader(bounds),
    );
    // Inner disc with a soft rim.
    canvas.drawCircle(
      Offset.zero,
      29 * s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(accent, Colors.white, .25)!,
            Color.lerp(accent, Colors.black, .12)!,
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 29 * s)),
    );
    canvas.drawCircle(
      Offset.zero,
      29 * s,
      Paint()
        ..color = Colors.white.withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * s,
    );
    // Check mark.
    final tick = Path()
      ..moveTo(-13 * s, 1 * s)
      ..lineTo(-4 * s, 10 * s)
      ..lineTo(14 * s, -9 * s);
    canvas.drawPath(
      tick,
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  // Fixed layout so the badge looks the same every time.
  static const _bits = <(double, double, double, int, bool)>[
    // angle (deg), distance, rotation (deg), color index, isStreamer
    (-112, 78, 20, 0, true),
    (-70, 86, -30, 1, true),
    (-40, 80, 0, 2, false),
    (-150, 84, 0, 2, false),
    (-20, 92, 60, 0, true),
    (-165, 92, -50, 1, true),
    (-90, 92, 0, 0, false),
    (10, 90, 0, 1, false),
    (195, 88, 0, 0, false),
    (30, 84, -20, 2, true),
    (150, 84, 25, 0, true),
  ];

  void _confetti(Canvas canvas, Offset c, double s, double t) {
    for (final (angle, dist, rot, color, streamer) in _bits) {
      final a = angle * math.pi / 180;
      // Bits drift outward as the badge appears.
      final d = dist * (.75 + .25 * t) * s;
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d);
      final paint = Paint()
        ..color = confetti[color].withValues(alpha: .85 * t);
      if (!streamer) {
        canvas.drawCircle(p, 2.6 * s, paint);
        continue;
      }
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(rot * math.pi / 180);
      final squiggle = Path()
        ..moveTo(0, -6 * s)
        ..quadraticBezierTo(4 * s, -2 * s, 0, 1 * s)
        ..quadraticBezierTo(-4 * s, 4 * s, 0, 7 * s);
      canvas.drawPath(
        squiggle,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * s
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.progress != progress ||
      old.accent != accent ||
      old.leaf != leaf ||
      old.check != check;
}
