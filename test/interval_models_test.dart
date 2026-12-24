import 'package:daily_focus/modules/interval/models/exercise.dart';
import 'package:daily_focus/modules/interval/models/exercise_library.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExerciseLibrary', () {
    test('every section has the variants of its family', () {
      const minimums = {
        ExerciseSection.squats: 9,
        ExerciseSection.pushups: 10,
        ExerciseSection.crab: 6,
        ExerciseSection.palof: 8,
        ExerciseSection.legs: 2,
        ExerciseSection.core: 5,
        ExerciseSection.cardio: 7,
      };
      for (final section in ExerciseSection.values) {
        expect(ExerciseLibrary.inSection(section).length,
            greaterThanOrEqualTo(minimums[section]!),
            reason: section.name);
      }
    });

    test('has unique ids, unique names and visible text', () {
      final all = ExerciseLibrary.all;
      expect(all.map((e) => e.name).toSet().length, all.length);
      expect(all.map((e) => e.id).toSet().length, all.length);
      for (final e in all) {
        expect(e.name.trim(), isNotEmpty);
        expect(e.description.trim(), isNotEmpty);
      }
    });

    test('includes crab walk and shoulder tap plank', () {
      expect(ExerciseLibrary.byId('crab_walk')?.name, 'Caminata de cangrejo');
      expect(ExerciseLibrary.byId('shoulder_taps')?.name,
          'Plancha con toque de hombro');
    });

    test('includes alternating rope waves and step jumps', () {
      expect(ExerciseLibrary.byId('rope_waves')?.name,
          'Ondas alternas con cuerda');
      expect(ExerciseLibrary.byId('step_jumps')?.name, 'Saltos al step');
    });

    test('byId resolves known ids and returns null for unknown ones', () {
      final first = ExerciseLibrary.all.first;
      expect(ExerciseLibrary.byId(first.id), same(first));
      expect(ExerciseLibrary.byId('does-not-exist'), isNull);
    });
  });

  group('IntervalRoutine', () {
    IntervalRoutine build({bool showExercises = true}) => IntervalRoutine(
          name: 'Tabata',
          exerciseIds: const ['squat', 'plank'],
          workSeconds: 20,
          restSeconds: 10,
          rounds: 8,
          prepSeconds: 5,
          showExercises: showExercises,
        );

    test('showExercises defaults to true', () {
      final r = IntervalRoutine(
        name: 'x',
        exerciseIds: const [],
        workSeconds: 20,
        restSeconds: 10,
        rounds: 1,
      );
      expect(r.showExercises, isTrue);
      expect(r.prepSeconds, 5);
    });

    test('toMap/fromMap roundtrip keeps every field, including hidden exercises',
        () {
      for (final show in [true, false]) {
        final copy = IntervalRoutine.fromMap(build(showExercises: show).toMap());
        expect(copy.name, 'Tabata');
        expect(copy.exerciseIds, ['squat', 'plank']);
        expect(copy.workSeconds, 20);
        expect(copy.restSeconds, 10);
        expect(copy.rounds, 8);
        expect(copy.prepSeconds, 5);
        expect(copy.showExercises, show);
      }
    });

    test('totalSeconds = prep + rounds * work + (rounds - 1) * rest', () {
      expect(build().totalSeconds, 5 + 8 * 20 + 7 * 10);
    });

    test('rejects non-positive work, negative rest/prep and zero rounds', () {
      IntervalRoutine make({int work = 20, int rest = 10, int rounds = 1, int prep = 5}) =>
          IntervalRoutine(
            name: 'x',
            exerciseIds: const [],
            workSeconds: work,
            restSeconds: rest,
            rounds: rounds,
            prepSeconds: prep,
          );
      expect(() => make(work: 0), throwsArgumentError);
      expect(() => make(rest: -1), throwsArgumentError);
      expect(() => make(prep: -1), throwsArgumentError);
      expect(() => make(rounds: 0), throwsArgumentError);
    });
  });
}
