import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:flutter_test/flutter_test.dart';

IntervalRoutine routine({
  List<String> ids = const ['a', 'b'],
  int work = 20,
  int rest = 10,
  int rounds = 3,
  int prep = 5,
  bool show = true,
}) =>
    IntervalRoutine(
      name: 'r',
      exerciseIds: ids,
      workSeconds: work,
      restSeconds: rest,
      rounds: rounds,
      prepSeconds: prep,
      showExercises: show,
    );

void main() {
  group('IntervalPlan.build', () {
    test('tabata: prep + 8 work + 7 rest, total matches routine', () {
      final r = routine(rounds: 8);
      final segs = IntervalPlan.build(r);
      expect(segs.length, 1 + 8 + 7);
      expect(segs.first.phase, IntervalPhase.prep);
      expect(segs.last.phase, IntervalPhase.work);
      expect(segs.fold<int>(0, (s, e) => s + e.seconds), r.totalSeconds);
    });

    test('omits prep when 0 and rest when 0', () {
      final segs = IntervalPlan.build(routine(prep: 0, rest: 0, rounds: 3));
      expect(segs.map((s) => s.phase), everyElement(IntervalPhase.work));
      expect(segs.length, 3);
    });

    test('exercises cycle across rounds', () {
      final work = IntervalPlan.build(routine(rounds: 3))
          .where((s) => s.phase == IntervalPhase.work)
          .map((s) => s.exerciseId)
          .toList();
      expect(work, ['a', 'b', 'a']);
    });

    test('next exercise is the upcoming work; null after the last round', () {
      final segs = IntervalPlan.build(routine(rounds: 3));
      final work =
          segs.where((s) => s.phase == IntervalPhase.work).toList();
      final rest =
          segs.where((s) => s.phase == IntervalPhase.rest).toList();
      expect(work.map((s) => s.nextExerciseId), ['b', 'a', null]);
      expect(rest.map((s) => s.nextExerciseId), ['b', 'a']);
      expect(rest.map((s) => s.exerciseId), [null, null]);
      expect(segs.first.nextExerciseId, 'a'); // prep announces the first one
    });

    test('showExercises false hides every exercise reference', () {
      final segs = IntervalPlan.build(routine(show: false));
      for (final s in segs) {
        expect(s.exerciseId, isNull);
        expect(s.nextExerciseId, isNull);
      }
    });

    test('empty exercise list yields no exercise references', () {
      final segs = IntervalPlan.build(routine(ids: const []));
      for (final s in segs) {
        expect(s.exerciseId, isNull);
        expect(s.nextExerciseId, isNull);
      }
    });

    test('round numbers are 1-based and rest keeps the finished round', () {
      final segs = IntervalPlan.build(routine(rounds: 2));
      expect(segs.map((s) => '${s.phase.name}${s.round}'),
          ['prep0', 'work1', 'rest1', 'work2']);
    });
  });

  group('IntervalPlan.cueAt', () {
    final segs = IntervalPlan.build(routine(rounds: 2));
    // prep(5) work1(20) rest1(10) work2(20)

    test('phase start cues: work and rest, none for prep', () {
      expect(IntervalPlan.cueAt(segs, 0, 5), isNull);
      expect(IntervalPlan.cueAt(segs, 1, 20), IntervalCue.workStart);
      expect(IntervalPlan.cueAt(segs, 2, 10), IntervalCue.restStart);
    });

    test('countdown on the last 3 seconds of any segment', () {
      for (final r in [3, 2, 1]) {
        expect(IntervalPlan.cueAt(segs, 0, r), IntervalCue.countdown);
        expect(IntervalPlan.cueAt(segs, 1, r), IntervalCue.countdown);
      }
      expect(IntervalPlan.cueAt(segs, 1, 4), isNull);
    });

    test('finished cue only when the last segment reaches 0', () {
      expect(IntervalPlan.cueAt(segs, 3, 0), IntervalCue.finished);
      expect(IntervalPlan.cueAt(segs, 1, 0), isNull);
    });
  });
}
