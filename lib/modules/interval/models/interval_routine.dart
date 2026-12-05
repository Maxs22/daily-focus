import 'dart:convert';

/// An interval routine: prep, then [rounds] of work separated by rest.
class IntervalRoutine {
  final String name;
  final List<String> exerciseIds;
  final int workSeconds;
  final int restSeconds;
  final int rounds;
  final int prepSeconds;

  /// When false the workout screen behaves as a pure interval timer.
  final bool showExercises;

  IntervalRoutine({
    required this.name,
    required List<String> exerciseIds,
    required this.workSeconds,
    required this.restSeconds,
    required this.rounds,
    this.prepSeconds = 5,
    this.showExercises = true,
  }) : exerciseIds = List.unmodifiable(exerciseIds) {
    if (workSeconds <= 0) {
      throw ArgumentError.value(workSeconds, 'workSeconds', 'must be > 0');
    }
    if (restSeconds < 0) {
      throw ArgumentError.value(restSeconds, 'restSeconds', 'must be >= 0');
    }
    if (prepSeconds < 0) {
      throw ArgumentError.value(prepSeconds, 'prepSeconds', 'must be >= 0');
    }
    if (rounds <= 0) {
      throw ArgumentError.value(rounds, 'rounds', 'must be > 0');
    }
  }

  /// prep + rounds * work + (rounds - 1) * rest (no rest after the last round).
  int get totalSeconds =>
      prepSeconds + rounds * workSeconds + (rounds - 1) * restSeconds;

  Map<String, dynamic> toMap() => {
        'name': name,
        'exercise_ids': jsonEncode(exerciseIds),
        'work_seconds': workSeconds,
        'rest_seconds': restSeconds,
        'rounds': rounds,
        'prep_seconds': prepSeconds,
        'show_exercises': showExercises ? 1 : 0,
      };

  factory IntervalRoutine.fromMap(Map<String, dynamic> map) {
    return IntervalRoutine(
      name: map['name'] as String,
      exerciseIds:
          (jsonDecode(map['exercise_ids'] as String) as List).cast<String>(),
      workSeconds: map['work_seconds'] as int,
      restSeconds: map['rest_seconds'] as int,
      rounds: map['rounds'] as int,
      prepSeconds: map['prep_seconds'] as int? ?? 5,
      showExercises: (map['show_exercises'] as int? ?? 1) == 1,
    );
  }
}
