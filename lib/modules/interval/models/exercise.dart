/// A bodyweight exercise that can be part of an interval routine.
///
/// Text is authored in-house; no third-party images are bundled
/// (see odd/tasks/interval-training-mode.md, S7).
class Exercise {
  final String id;
  final String name;
  final String description;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
  });
}
