import 'package:daily_focus/modules/interval/models/exercise_library.dart';
import 'package:daily_focus/modules/interval/models/interval_presets.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/services/routine_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements RoutineStore {
  final Map<String, String> data = {};
  @override
  String? read(String key) => data[key];
  @override
  void write(String key, String value) => data[key] = value;
}

IntervalRoutine routine(String name, {int rounds = 4}) => IntervalRoutine(
      name: name,
      exerciseIds: const ['squat'],
      workSeconds: 30,
      restSeconds: 10,
      rounds: rounds,
    );

void main() {
  group('IntervalPresets', () {
    test('tabata is 20s work, 10s rest, 8 rounds', () {
      final t = IntervalPresets.all.firstWhere((p) => p.id == 'tabata').routine;
      expect([t.workSeconds, t.restSeconds, t.rounds], [20, 10, 8]);
    });

    test('every preset only references known exercises and has a unique id', () {
      final ids = IntervalPresets.all.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final p in IntervalPresets.all) {
        expect(p.routine.exerciseIds, isNotEmpty);
        for (final id in p.routine.exerciseIds) {
          expect(ExerciseLibrary.byId(id), isNotNull, reason: '${p.id}:$id');
        }
      }
    });
  });

  group('RoutineRepository', () {
    test('starts empty', () {
      expect(RoutineRepository(MemoryStore()).list(), isEmpty);
    });

    test('save then list keeps order and fields', () {
      final repo = RoutineRepository(MemoryStore());
      repo.save(routine('A'));
      repo.save(routine('B', rounds: 6));
      final all = repo.list();
      expect(all.map((r) => r.name), ['A', 'B']);
      expect(all[1].rounds, 6);
    });

    test('saving an existing name replaces it instead of duplicating', () {
      final repo = RoutineRepository(MemoryStore());
      repo.save(routine('A', rounds: 2));
      repo.save(routine('A', rounds: 9));
      expect(repo.list().length, 1);
      expect(repo.list().single.rounds, 9);
    });

    test('delete removes only the named routine and ignores unknown names', () {
      final repo = RoutineRepository(MemoryStore());
      repo.save(routine('A'));
      repo.save(routine('B'));
      repo.delete('A');
      repo.delete('nope');
      expect(repo.list().map((r) => r.name), ['B']);
    });

    test('corrupt stored data yields an empty list and does not throw', () {
      final store = MemoryStore()..write('interval_routines', '{not json');
      expect(RoutineRepository(store).list(), isEmpty);
    });

    test('a corrupt entry is skipped, valid ones survive', () {
      final store = MemoryStore();
      final repo = RoutineRepository(store);
      repo.save(routine('A'));
      store.write('interval_routines',
          '[${store.read('interval_routines')!.substring(1, store.read('interval_routines')!.length - 1)},{"name":"bad"}]');
      expect(repo.list().map((r) => r.name), ['A']);
    });
  });
}
