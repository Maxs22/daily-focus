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
///
/// The engine ticks once a second, so while [running] the arc sweeps linearly
/// towards the next tick's value and never rests in between.
class PhaseRing extends StatefulWidget {
  const PhaseRing({
    super.key,
    required this.progress,
    required this.color,
    required this.size,
    required this.child,
    this.segmentId = 0,
    this.step = 0,
    this.running = false,
  });

  /// Remaining fraction, 1.0 at phase start and 0.0 at its end.
  final double progress;
  final Color color;
  final double size;
  final Widget child;

  /// Changes on every new segment, even when [progress] does not.
  final int segmentId;

  /// Fraction consumed by one second of the phase.
  final double step;

  /// False while paused, which freezes the arc where it is.
  final bool running;

  @override
  State<PhaseRing> createState() => _PhaseRingState();
}

class _PhaseRingState extends State<PhaseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arc = AnimationController(
    vsync: this,
    value: widget.progress.clamp(0.0, 1.0),
  );

  @override
  void initState() {
    super.initState();
    _sweep();
  }

  @override
  void didUpdateWidget(PhaseRing old) {
    super.didUpdateWidget(old);
    final ticked = old.progress != widget.progress ||
        old.segmentId != widget.segmentId;
    if (ticked) _arc.value = widget.progress.clamp(0.0, 1.0);
    if (ticked || old.running != widget.running) _sweep();
  }

  void _sweep() {
    if (!widget.running) {
      _arc.stop();
      return;
    }
    _arc.animateTo(
      (widget.progress - widget.step).clamp(0.0, 1.0),
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _arc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _arc,
        builder: (context, child) => CustomPaint(
          painter: _RingPainter(_arc.value, widget.color),
          child: Center(child: child),
        ),
        child: widget.child,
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
