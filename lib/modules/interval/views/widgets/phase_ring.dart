import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/interval_plan.dart';

/// Phase colors are fixed so a green user theme never reads as "work".
class IntervalPhaseColors {
  IntervalPhaseColors._();

  static const Color work = Color(0xFF2ECC8F);
  static const Color rest = Color(0xFF8B8FFF);
  static const Color prep = Color(0xFFFFB547);

  static Color of(IntervalPhase phase) {
    switch (phase) {
      case IntervalPhase.work:
        return work;
      case IntervalPhase.rest:
        return rest;
      case IntervalPhase.prep:
        return prep;
    }
  }
}

/// Circular countdown: the arc shows the remaining fraction of the phase.
class PhaseRing extends StatelessWidget {
  const PhaseRing({
    super.key,
    required this.progress,
    required this.color,
    required this.size,
    required this.child,
    this.segmentId = 0,
  });

  /// Remaining fraction, 1.0 at phase start and 0.0 at its end.
  final double progress;
  final Color color;
  final double size;
  final Widget child;

  /// Changes on every new segment so the arc jumps instead of animating back.
  final int segmentId;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(segmentId),
        tween: Tween(end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.linear,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(value, color),
          child: Center(child: child),
        ),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - stroke,
    );
    final track = Paint()
      ..color = color.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (progress <= 0) return;
    final sweep = math.pi * 2 * progress;
    final glow = Paint()
      ..color = color.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, glow);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
