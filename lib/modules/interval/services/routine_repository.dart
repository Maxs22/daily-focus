import 'dart:convert';

import '../models/interval_routine.dart';

/// Minimal string key-value store so the repository is testable without
/// platform plugins. Production uses [GetStorageRoutineStore].
abstract class RoutineStore {
  String? read(String key);
  void write(String key, String value);
}

/// Saves user routines as one JSON list. Names are unique (case-sensitive).
class RoutineRepository {
  RoutineRepository(this._store);

  static const _key = 'interval_routines';
  final RoutineStore _store;

  List<IntervalRoutine> list() {
    final raw = _store.read(_key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final routines = <IntervalRoutine>[];
      for (final item in decoded) {
        try {
          routines.add(
              IntervalRoutine.fromMap(Map<String, dynamic>.from(item as Map)));
        } catch (_) {
          // Skip a corrupt entry; keep the valid ones.
        }
      }
      return routines;
    } catch (_) {
      return [];
    }
  }

  void save(IntervalRoutine routine) {
    final all = list();
    final index = all.indexWhere((r) => r.name == routine.name);
    if (index >= 0) {
      all[index] = routine;
    } else {
      all.add(routine);
    }
    _persist(all);
  }

  void delete(String name) {
    final all = list();
    final remaining = all.where((r) => r.name != name).toList();
    if (remaining.length != all.length) _persist(remaining);
  }

  void _persist(List<IntervalRoutine> routines) {
    _store.write(_key, jsonEncode(routines.map((r) => r.toMap()).toList()));
  }
}
