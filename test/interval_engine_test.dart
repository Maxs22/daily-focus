import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/services/interval_engine.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

IntervalEngine make(List<IntervalCue> cues, {int rounds = 2}) => IntervalEngine(
      IntervalPlan.build(IntervalRoutine(
        name: 'r',
        exerciseIds: const ['a', 'b'],
        workSeconds: 5,
        restSeconds: 4,
        rounds: rounds,
        prepSeconds: 2,
      )),
      onCue: cues.add,
    );

void main() {
  test('does nothing until started', () {
    fakeAsync((async) {
      final cues = <IntervalCue>[];
      final e = make(cues);
      async.elapse(const Duration(seconds: 10));
      expect(cues, isEmpty);
      expect(e.segmentIndex, 0);
      expect(e.remaining, 2);
      expect(e.isRunning, isFalse);
      e.dispose();
    });
  });

  test('runs prep -> work -> rest -> work and ends with finished cue', () {
    fakeAsync((async) {
      final cues = <IntervalCue>[];
      final e = make(cues);
      e.start();
      // prep 2s, work 5s, rest 4s, work 5s = 16s
      async.elapse(const Duration(seconds: 16));
      expect(e.isFinished, isTrue);
      expect(e.isRunning, isFalse);
      expect(cues, [
        IntervalCue.countdown, // prep 2
        IntervalCue.countdown, // prep 1
        IntervalCue.workStart,
        IntervalCue.countdown, // work 3
        IntervalCue.countdown,
        IntervalCue.countdown,
        IntervalCue.restStart,
        IntervalCue.countdown, // rest 3
        IntervalCue.countdown,
        IntervalCue.countdown,
        IntervalCue.workStart,
        IntervalCue.countdown,
        IntervalCue.countdown,
        IntervalCue.countdown,
        IntervalCue.finished,
      ]);
      e.dispose();
    });
  });

  test('pause freezes time and resume continues without losing seconds', () {
    fakeAsync((async) {
      final e = make([]);
      e.start();
      async.elapse(const Duration(seconds: 3)); // prep done, work at 4
      expect(e.segmentIndex, 1);
      expect(e.remaining, 4);
      e.pause();
      async.elapse(const Duration(seconds: 30));
      expect(e.remaining, 4);
      expect(e.isRunning, isFalse);
      e.resume();
      async.elapse(const Duration(seconds: 1));
      expect(e.remaining, 3);
      e.dispose();
    });
  });

  test('skip jumps to the next segment and plays its start cue', () {
    fakeAsync((async) {
      final cues = <IntervalCue>[];
      final e = make(cues);
      e.start();
      e.skip(); // prep -> work1
      expect(e.segmentIndex, 1);
      expect(e.remaining, 5);
      expect(cues.last, IntervalCue.workStart);
      e.dispose();
    });
  });

  test('skip on the last segment finishes the workout', () {
    fakeAsync((async) {
      final cues = <IntervalCue>[];
      final e = make(cues, rounds: 1);
      e.start();
      e.skip(); // prep -> work (last)
      e.skip(); // finish
      expect(e.isFinished, isTrue);
      expect(cues.last, IntervalCue.finished);
      e.dispose();
    });
  });

  test('start twice does not double the tick speed', () {
    fakeAsync((async) {
      final e = make([]);
      e.start();
      e.start();
      async.elapse(const Duration(seconds: 1));
      expect(e.remaining, 1);
      e.dispose();
    });
  });

  test('counts trained seconds, not paused or skipped time', () {
    fakeAsync((async) {
      final e = make(<IntervalCue>[]);
      e.start();
      async.elapse(const Duration(seconds: 4)); // prep 2 + work 2
      e.pause();
      async.elapse(const Duration(seconds: 10));
      e.resume();
      async.elapse(const Duration(seconds: 1));
      e.skip(); // rest, unplayed seconds do not count
      expect(e.elapsedSeconds, 5);
      e.dispose();
    });
  });

  test('rounds reached counts work rounds entered', () {
    fakeAsync((async) {
      final e = make(<IntervalCue>[], rounds: 3);
      expect(e.roundsReached, 0);
      e.start();
      async.elapse(const Duration(seconds: 2)); // work round 1
      expect(e.roundsReached, 1);
      e.skip(); // rest 1
      expect(e.roundsReached, 1);
      e.skip(); // work 2
      expect(e.roundsReached, 2);
      e.dispose();
    });
  });

  test('a full run reports every round and the whole duration', () {
    fakeAsync((async) {
      final e = make(<IntervalCue>[]);
      e.start();
      async.elapse(const Duration(seconds: 16));
      expect(e.isFinished, isTrue);
      expect(e.elapsedSeconds, 16);
      expect(e.roundsReached, 2);
      e.dispose();
    });
  });
}
