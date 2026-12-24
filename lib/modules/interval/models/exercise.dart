/// Family an exercise belongs to; the builder groups by it, in this order.
enum ExerciseSection {
  squats('Sentadillas'),
  pushups('Flexiones y brazos'),
  crab('Cangrejos'),
  palof('Palof (con banda)'),
  legs('Piernas y glúteos'),
  core('Core'),
  cardio('Cardio');

  const ExerciseSection(this.label);

  final String label;
}

/// A bodyweight exercise that can be part of an interval routine.
///
/// Text is authored in-house; no third-party images are bundled
/// (see odd/tasks/interval-training-mode.md, S7).
class Exercise {
  final String id;
  final String name;
  final String description;
  final ExerciseSection section;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.section,
  });
}
