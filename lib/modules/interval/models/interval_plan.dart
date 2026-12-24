import 'interval_routine.dart';

enum IntervalPhase { prep, work, rest }

/// Sound cues emitted while a workout runs.
enum IntervalCue { countdown, workStart, restStart, finished }

/// One timed step of a workout.
class IntervalSegment {
  final IntervalPhase phase;
  final int seconds;

  /// 1-based round. Prep is 0; rest keeps the round it follows.
  final int round;

  /// Exercise being performed (work only). Null when hidden or unassigned.
  final String? exerciseId;

  /// Exercise that comes next. Null when hidden, unassigned or at the end.
  final String? nextExerciseId;

  const IntervalSegment({
    required this.phase,
    required this.seconds,
    required this.round,
    this.exerciseId,
    this.nextExerciseId,
  });
}

/// Pure functions that expand a routine into segments and decide sound cues.
class IntervalPlan {
  IntervalPlan._();

  static List<IntervalSegment> build(IntervalRoutine routine) {
    final ids = routine.showExercises ? routine.exerciseIds : const <String>[];
    // Round r (1-based) uses ids[(r - 1) % n]; null when nothing to show.
    String? exerciseFor(int round) =>
        ids.isEmpty ? null : ids[(round - 1) % ids.length];

    final segments = <IntervalSegment>[];
    if (routine.prepSeconds > 0) {
      segments.add(IntervalSegment(
        phase: IntervalPhase.prep,
        seconds: routine.prepSeconds,
        round: 0,
        nextExerciseId: exerciseFor(1),
      ));
    }
    for (var round = 1; round <= routine.rounds; round++) {
      final isLast = round == routine.rounds;
      segments.add(IntervalSegment(
        phase: IntervalPhase.work,
        seconds: routine.workSeconds,
        round: round,
        exerciseId: exerciseFor(round),
        nextExerciseId: isLast ? null : exerciseFor(round + 1),
      ));
      if (!isLast && routine.restSeconds > 0) {
        segments.add(IntervalSegment(
          phase: IntervalPhase.rest,
          seconds: routine.restSeconds,
          round: round,
          nextExerciseId: exerciseFor(round + 1),
        ));
      }
    }
    return segments;
  }

  /// Cue to play when segment [index] has [remaining] seconds left, if any.
  /// A phase-start cue wins over the countdown.
  static IntervalCue? cueAt(
    List<IntervalSegment> segments,
    int index,
    int remaining,
  ) {
    final segment = segments[index];
    if (remaining == 0) {
      return index == segments.length - 1 ? IntervalCue.finished : null;
    }
    if (remaining == segment.seconds) {
      switch (segment.phase) {
        case IntervalPhase.work:
          return IntervalCue.workStart;
        case IntervalPhase.rest:
          return IntervalCue.restStart;
        case IntervalPhase.prep:
          break;
      }
    }
    if (remaining >= 1 && remaining <= 3) return IntervalCue.countdown;
    return null;
  }
}
