import 'package:flutter/material.dart';

import '../../../core/services/sound_service.dart';
import '../models/exercise_library.dart';
import '../models/interval_plan.dart';
import '../models/interval_routine.dart';
import '../services/interval_engine.dart';
import 'widgets/exercise_pose_widget.dart';

typedef CuePlayer = void Function(IntervalCue cue);

void _playWithSoundService(IntervalCue cue) {
  SoundService().playIntervalCue(cue).catchError((_) {});
}

/// Pre-start summary and live workout in one screen: it opens idle with the
/// total time and a start button, so confirming the selection never starts
/// the timer by itself.
class IntervalWorkoutScreen extends StatefulWidget {
  const IntervalWorkoutScreen({
    super.key,
    required this.routine,
    CuePlayer? onCue,
  }) : onCue = onCue ?? _playWithSoundService;

  final IntervalRoutine routine;
  final CuePlayer onCue;

  @override
  State<IntervalWorkoutScreen> createState() => _IntervalWorkoutScreenState();
}

class _IntervalWorkoutScreenState extends State<IntervalWorkoutScreen> {
  late final IntervalEngine _engine;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _engine = IntervalEngine(
      IntervalPlan.build(widget.routine),
      onCue: widget.onCue,
    )..addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  String _clock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _phaseLabel(IntervalPhase phase) {
    switch (phase) {
      case IntervalPhase.prep:
        return 'Preparate';
      case IntervalPhase.work:
        return 'Trabajo';
      case IntervalPhase.rest:
        return 'Descanso';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final segment = _engine.segment;
    final exercise =
        segment.exerciseId == null ? null : ExerciseLibrary.byId(segment.exerciseId!);
    final next = segment.nextExerciseId == null
        ? null
        : ExerciseLibrary.byId(segment.nextExerciseId!);

    return Scaffold(
      appBar: AppBar(title: Text(widget.routine.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: !_started ? _summary(theme) : _live(theme, segment, exercise, next),
        ),
      ),
    );
  }

  Widget _summary(ThemeData theme) {
    final r = widget.routine;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(_clock(r.totalSeconds),
            key: const Key('summary-total'),
            style: theme.textTheme.displayMedium),
        const SizedBox(height: 8),
        Text('${r.rounds} rondas · ${r.workSeconds}s trabajo · ${r.restSeconds}s descanso'),
        if (r.showExercises && r.exerciseIds.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            r.exerciseIds
                .map((id) => ExerciseLibrary.byId(id)?.name ?? id)
                .join(' · '),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 32),
        FilledButton(
          key: const Key('start-button'),
          onPressed: () {
            setState(() => _started = true);
            _engine.start();
          },
          child: const Text('Comenzar'),
        ),
      ],
    );
  }

  Widget _live(
    ThemeData theme,
    IntervalSegment segment,
    dynamic exercise,
    dynamic next,
  ) {
    if (_engine.isFinished) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('¡Listo!',
                key: const Key('finished-title'),
                style: theme.textTheme.displayMedium),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Volver'),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Text(_phaseLabel(segment.phase),
            key: const Key('phase-label'), style: theme.textTheme.headlineSmall),
        if (segment.round > 0)
          Text('Ronda ${segment.round}/${widget.routine.rounds}'),
        const SizedBox(height: 16),
        Text(_clock(_engine.remaining),
            key: const Key('remaining'),
            style: theme.textTheme.displayLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        if (exercise != null) ...[
          Text(exercise.name as String,
              key: const Key('current-exercise'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          ExercisePoseWidget(
            exerciseId: exercise.id as String,
            animating: _engine.isRunning && segment.phase == IntervalPhase.work,
          ),
          const SizedBox(height: 8),
          Text(exercise.description as String, textAlign: TextAlign.center),
        ],
        const Spacer(),
        if (next != null)
          Text('Sigue: ${next.name}',
              key: const Key('next-exercise'),
              style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(
              key: const Key('toggle-button'),
              onPressed: _engine.isRunning ? _engine.pause : _engine.resume,
              child: Text(_engine.isRunning ? 'Pausa' : 'Reanudar'),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              key: const Key('skip-button'),
              onPressed: _engine.skip,
              child: const Text('Saltar'),
            ),
          ],
        ),
      ],
    );
  }
}
