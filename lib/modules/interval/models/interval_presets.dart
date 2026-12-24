import 'interval_routine.dart';

/// A ready-made routine the user can start with one tap.
class IntervalPreset {
  final String id;
  final String title;
  final String subtitle;
  final IntervalRoutine routine;

  const IntervalPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.routine,
  });
}

class IntervalPresets {
  IntervalPresets._();

  static final List<IntervalPreset> all = [
    IntervalPreset(
      id: 'tabata',
      title: 'Tabata piernas',
      subtitle: '20 s trabajo / 10 s descanso x 8',
      routine: IntervalRoutine(
        name: 'Tabata piernas',
        exerciseIds: const ['squat', 'jump_squat'],
        workSeconds: 20,
        restSeconds: 10,
        rounds: 8,
      ),
    ),
    IntervalPreset(
      id: 'full_body',
      title: 'Cuerpo completo',
      subtitle: '40 s trabajo / 20 s descanso x 10',
      routine: IntervalRoutine(
        name: 'Cuerpo completo',
        exerciseIds: const [
          'jumping_jacks',
          'squat',
          'pushup',
          'mountain_climbers',
          'lunges',
        ],
        workSeconds: 40,
        restSeconds: 20,
        rounds: 10,
      ),
    ),
    IntervalPreset(
      id: 'core',
      title: 'Core',
      subtitle: '30 s trabajo / 15 s descanso x 8',
      routine: IntervalRoutine(
        name: 'Core',
        exerciseIds: const [
          'plank',
          'bicycle_crunch',
          'side_plank',
          'superman',
        ],
        workSeconds: 30,
        restSeconds: 15,
        rounds: 8,
      ),
    ),
  ];
}
