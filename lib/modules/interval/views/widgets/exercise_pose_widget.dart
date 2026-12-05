import 'package:flutter/material.dart';

/// Stick figure joints in a unit square (0..1). Order: head, shoulder, hip,
/// hand L, hand R, foot L, foot R.
class _Pose {
  final List<Offset> p;
  const _Pose(this.p);
}

const _standing = _Pose([
  Offset(.50, .10), Offset(.50, .22), Offset(.50, .55),
  Offset(.40, .50), Offset(.60, .50), Offset(.44, .95), Offset(.56, .95),
]);
const _squat = _Pose([
  Offset(.50, .30), Offset(.50, .42), Offset(.42, .68),
  Offset(.68, .46), Offset(.72, .50), Offset(.40, .95), Offset(.60, .95),
]);
const _armsUp = _Pose([
  Offset(.50, .10), Offset(.50, .22), Offset(.50, .55),
  Offset(.28, .02), Offset(.72, .02), Offset(.30, .95), Offset(.70, .95),
]);
const _knee = _Pose([
  Offset(.50, .10), Offset(.50, .22), Offset(.50, .55),
  Offset(.42, .40), Offset(.58, .40), Offset(.44, .95), Offset(.62, .58),
]);
const _lunge = _Pose([
  Offset(.50, .14), Offset(.50, .26), Offset(.50, .58),
  Offset(.42, .52), Offset(.58, .52), Offset(.20, .95), Offset(.80, .88),
]);
const _plankHigh = _Pose([
  Offset(.14, .42), Offset(.24, .46), Offset(.58, .56),
  Offset(.24, .88), Offset(.30, .88), Offset(.88, .88), Offset(.92, .88),
]);
const _plankLow = _Pose([
  Offset(.14, .64), Offset(.24, .68), Offset(.58, .74),
  Offset(.24, .88), Offset(.30, .88), Offset(.88, .88), Offset(.92, .88),
]);
const _plankKnee = _Pose([
  Offset(.14, .42), Offset(.24, .46), Offset(.58, .56),
  Offset(.24, .88), Offset(.30, .88), Offset(.88, .88), Offset(.40, .66),
]);
const _lying = _Pose([
  Offset(.10, .80), Offset(.22, .82), Offset(.55, .84),
  Offset(.30, .90), Offset(.40, .90), Offset(.90, .84), Offset(.94, .84),
]);
const _bridge = _Pose([
  Offset(.10, .80), Offset(.22, .82), Offset(.55, .58),
  Offset(.30, .90), Offset(.40, .90), Offset(.80, .84), Offset(.86, .84),
]);

const Map<String, List<_Pose>> _poses = {
  'squat': [_standing, _squat],
  'jump_squat': [_squat, _armsUp],
  'wall_sit': [_squat, _squat],
  'jumping_jacks': [_standing, _armsUp],
  'skater_hops': [_lunge, _standing],
  'high_knees': [_standing, _knee],
  'pushup': [_plankHigh, _plankLow],
  'tricep_dips': [_plankHigh, _plankLow],
  'burpee': [_standing, _plankLow],
  'plank': [_plankHigh, _plankHigh],
  'side_plank': [_plankHigh, _plankHigh],
  'mountain_climbers': [_plankHigh, _plankKnee],
  'lunges': [_standing, _lunge],
  'glute_bridge': [_lying, _bridge],
  'bicycle_crunch': [_lying, _bridge],
  'superman': [_lying, _bridge],
};

/// Minimal looping two-pose animation of an exercise, drawn in-house.
/// Unknown ids fall back to a generic icon. [animating] false freezes it.
class ExercisePoseWidget extends StatefulWidget {
  const ExercisePoseWidget({
    super.key,
    required this.exerciseId,
    this.animating = true,
    this.size = 140,
  });

  final String exerciseId;
  final bool animating;
  final double size;

  @override
  State<ExercisePoseWidget> createState() => _ExercisePoseWidgetState();
}

class _ExercisePoseWidgetState extends State<ExercisePoseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ExercisePoseWidget old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.animating && _poses.containsKey(widget.exerciseId)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poses = _poses[widget.exerciseId];
    if (poses == null) {
      return Icon(Icons.fitness_center,
          key: const Key('pose-fallback'), size: widget.size * .6);
    }
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => CustomPaint(
          key: const Key('pose-painter'),
          painter: _PosePainter(poses[0], poses[1], _controller.value, color),
        ),
      ),
    );
  }
}

class _PosePainter extends CustomPainter {
  _PosePainter(this.a, this.b, this.t, this.color);
  final _Pose a;
  final _Pose b;
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [
      for (var i = 0; i < a.p.length; i++)
        Offset.lerp(a.p[i], b.p[i], t)! .scale(size.width, size.height),
    ];
    final line = Paint()
      ..color = color
      ..strokeWidth = size.width * .045
      ..strokeCap = StrokeCap.round;
    // 0 head, 1 shoulder, 2 hip, 3-4 hands, 5-6 feet
    canvas.drawCircle(pts[0], size.width * .07, line..style = PaintingStyle.stroke);
    for (final seg in const [
      [1, 2], [1, 3], [1, 4], [2, 5], [2, 6], [0, 1],
    ]) {
      canvas.drawLine(pts[seg[0]], pts[seg[1]], line);
    }
  }

  @override
  bool shouldRepaint(_PosePainter old) => old.t != t || old.a != a || old.b != b;
}
