import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/ads_service.dart';
import '../../../core/services/sound_service.dart';
import '../models/exercise.dart';
import '../models/exercise_library.dart';
import '../models/interval_plan.dart';
import '../models/interval_routine.dart';
import '../services/get_storage_routine_store.dart';
import '../services/interval_engine.dart';
import '../services/phase_alerts.dart';
import '../services/routine_repository.dart';
import '../services/watch_detector.dart';
import 'widgets/completion_badge.dart';
import 'widgets/exercise_pose_widget.dart';
import 'widgets/phase_ring.dart';
import 'package:daily_focus/core/widgets/app_button.dart';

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
    Future<void> Function()? onFinished,
    this.alerts,
    this.settings,
    this.hasWatch,
  })  : onCue = onCue ?? _playWithSoundService,
        onFinished = onFinished ?? _showCompletionInterstitial;

  final IntervalRoutine routine;
  final CuePlayer onCue;

  /// Phase notifications for watches; null uses the local notifications.
  final PhaseAlertScheduler? alerts;

  /// Where the watch option is remembered; null uses GetStorage.
  final RoutineStore? settings;

  /// Whether a watch is paired; null asks [WatchDetector].
  final Future<bool> Function()? hasWatch;

  /// Runs once when the routine completes; never while it is in progress.
  final Future<void> Function() onFinished;

  static Future<void> _showCompletionInterstitial() async {
    if (!Get.isRegistered<AdsService>()) return;
    await Get.find<AdsService>().showCompletionInterstitial();
  }

  @override
  State<IntervalWorkoutScreen> createState() => _IntervalWorkoutScreenState();
}

class _IntervalWorkoutScreenState extends State<IntervalWorkoutScreen>
    with WidgetsBindingObserver {
  late final IntervalEngine _engine;
  bool _started = false;
  bool _finishPending = false;

  static const _watchKey = 'interval_watch_alerts';
  late final PhaseAlertScheduler _alerts =
      widget.alerts ?? NotificationPhaseAlerts();
  late final RoutineStore? _settings = widget.settings ?? _defaultSettings();
  bool _watch = false;
  bool _watchPaired = false;
  bool _wasRunning = false;

  Future<void> _detectWatch() async {
    final remembered = _settings?.read(_watchKey) == 'true';
    // Drops alerts left behind if the app was killed mid-workout.
    if (remembered) _alerts.cancel();
    final paired = await (widget.hasWatch ?? WatchDetector.hasWatch)();
    if (!mounted || !paired) return;
    setState(() {
      _watchPaired = true;
      _watch = remembered;
    });
    // In case the workout started while the answer was on its way.
    if (_engine.isRunning) _syncAlerts();
  }

  static RoutineStore? _defaultSettings() {
    try {
      return GetStorageRoutineStore();
    } catch (_) {
      return null; // Storage not ready: the option just is not remembered.
    }
  }

  void _setWatch(bool value) {
    setState(() => _watch = value);
    _settings?.write(_watchKey, '$value');
  }

  void _syncAlerts() {
    if (!_watch) return;
    if (!_engine.isRunning) {
      _alerts.cancel();
      return;
    }
    _alerts.schedule(buildPhaseAlerts(
      _engine.segments,
      _engine.segmentIndex,
      _engine.remaining,
      (id) => ExerciseLibrary.byId(id)?.name ?? id,
    ));
  }

  @override
  void initState() {
    super.initState();
    _engine = IntervalEngine(
      IntervalPlan.build(widget.routine),
      onCue: widget.onCue,
    )..addListener(_refresh);
    _detectWatch();
    WidgetsBinding.instance.addObserver(this);
  }

  bool _finishReported = false;

  void _skip() {
    _engine.skip();
    if (!_watch) return;
    // Skipping past the end must not leave alerts ringing.
    _engine.isFinished ? _alerts.cancel() : _syncAlerts();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    // A natural finish keeps its last alert; only start and pause resync.
    if (_engine.isRunning != _wasRunning) {
      _wasRunning = _engine.isRunning;
      if (!_engine.isFinished) _syncAlerts();
    }
    if (_engine.isFinished && !_finishReported) {
      _finishReported = true;
      _reportFinished();
    }
  }

  /// Ads cannot show over a locked screen: wait until the user is back.
  void _reportFinished() {
    final state = WidgetsBinding.instance.lifecycleState;
    _finishPending = state != null && state != AppLifecycleState.resumed;
    // An ad problem must never break the completion summary.
    if (!_finishPending) widget.onFinished().catchError((Object _) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _finishPending) {
      _reportFinished();
    }
  }

  @override
  void dispose() {
    if (_watch && _inProgress) _alerts.cancel();
    WidgetsBinding.instance.removeObserver(this);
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
        return 'PREPARATE';
      case IntervalPhase.work:
        return 'TRABAJO';
      case IntervalPhase.rest:
        return 'DESCANSO';
    }
  }

  bool get _inProgress => _started && !_engine.isFinished;

  Future<void> _requestClose() async {
    if (!_inProgress) {
      Navigator.of(context).pop();
      return;
    }
    final wasRunning = _engine.isRunning;
    _engine.pause();
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir del entrenamiento?'),
        content: const Text('Vas a perder el progreso de esta sesión.'),
        actions: [
          AppButton.text(
            label: 'Seguir',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          AppButton.primary(
            label: 'Salir',
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (leave == true) {
      Navigator.of(context).pop();
    } else if (wasRunning) {
      _engine.resume();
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

    return PopScope(
      canPop: !_inProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.routine.name),
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: IconButton(
            key: const Key('close-button'),
            tooltip: 'Cerrar',
            icon: const Icon(Icons.close),
            onPressed: _requestClose,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: !_started
                ? SizedBox(width: double.infinity, child: _summary(theme))
                : _live(theme, segment, exercise, next),
          ),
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
        const SizedBox(height: 16),
        if (_watchPaired) SwitchListTile(
          key: const Key('watch-alerts-switch'),
          title: const Text('Avisar en el reloj'),
          subtitle: const Text(
              'Vibra en cada cambio de fase. Activá Daily Focus en las '
              'notificaciones del reloj y bloqueá el celular.'),
          value: _watch,
          onChanged: _setWatch,
        ),
        const SizedBox(height: 16),
        AppButton.primary(
          key: const Key('start-button'),
          label: 'Comenzar',
          icon: Icons.play_arrow_rounded,
          onPressed: () {
            setState(() => _started = true);
            if (Get.isRegistered<AdsService>()) {
              // Warm up the ad shown when the routine ends.
              Get.find<AdsService>().preloadInterstitial();
            }
            _engine.start();
          },
        ),
      ],
    );
  }

  Widget _live(
    ThemeData theme,
    IntervalSegment segment,
    Exercise? exercise,
    Exercise? next,
  ) {
    if (_engine.isFinished) return _finishedView(theme);
    final color = IntervalPhaseColors.of(segment.phase);
    final isWork = segment.phase == IntervalPhase.work;
    return Column(
      children: [
        _RoundBar(
          rounds: widget.routine.rounds,
          segment: segment,
          color: color,
        ),
        const SizedBox(height: 20),
        _PhaseChip(
          label: _phaseLabel(segment.phase),
          round: segment.round > 0
              ? 'Ronda ${segment.round}/${widget.routine.rounds}'
              : null,
          color: color,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ringSize =
                  (constraints.maxWidth * .68).clamp(160.0, 280.0).toDouble();
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      PhaseRing(
                        key: const Key('phase-ring'),
                        progress: segment.seconds == 0
                            ? 0
                            : _engine.remaining / segment.seconds,
                        color: color,
                        size: ringSize,
                        segmentId: _engine.segmentIndex,
                        step: segment.seconds == 0 ? 0 : 1 / segment.seconds,
                        running: _engine.isRunning,
                        child: FittedBox(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              _clock(_engine.remaining),
                              key: const Key('remaining'),
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (isWork && exercise != null)
                        _current(theme, exercise, next)
                      else if (next != null)
                        _nextCard(theme, next),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        _controls(theme, color),
      ],
    );
  }

  Widget _finishedView(ThemeData theme) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CompletionBadge(key: Key('finished-badge')),
                  const SizedBox(height: 16),
                  Text(
                    '¡Entrenamiento completo!',
                    key: const Key('finished-title'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.timer_outlined,
                          value: _clock(_engine.elapsedSeconds),
                          valueKey: const Key('summary-time'),
                          label: 'Tiempo total',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.repeat_rounded,
                          value:
                              '${_engine.roundsReached} / ${widget.routine.rounds}',
                          valueKey: const Key('summary-rounds'),
                          label: 'Rondas',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        AppButton.primary(
          key: const Key('finish-back-button'),
          label: 'Volver',
          isExpanded: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _current(ThemeData theme, Exercise exercise, Exercise? next) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                exercise.name,
                key: const Key('current-exercise'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              key: const Key('exercise-info'),
              tooltip: 'Cómo se hace',
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showDescription(exercise),
            ),
          ],
        ),
        ExercisePoseWidget(
          exerciseId: exercise.id,
          animating: _engine.isRunning,
          size: 132,
        ),
        if (next != null) ...[
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Sigue: ${next.name}',
                key: const Key('next-exercise'),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _nextCard(ThemeData theme, Exercise next) {
    return Container(
      key: const Key('next-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            'Sigue: ${next.name}',
            key: const Key('next-exercise'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ExercisePoseWidget(exerciseId: next.id, animating: false, size: 112),
          const SizedBox(height: 8),
          Text(
            'Prepárate para el siguiente ejercicio',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  void _showDescription(Exercise exercise) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(exercise.name,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(
                exercise.description,
                key: const Key('exercise-description'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls(ThemeData theme, Color color) {
    final running = _engine.isRunning;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 92),
        SizedBox.square(
          dimension: 84,
          child: FilledButton(
            key: const Key('toggle-button'),
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              backgroundColor: color,
              foregroundColor: Colors.black,
            ),
            onPressed: running ? _engine.pause : _engine.resume,
            child: Icon(
              running ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 44,
              semanticLabel: running ? 'Pausa' : 'Reanudar',
            ),
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 56,
                child: OutlinedButton(
                  key: const Key('skip-button'),
                  style: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: _skip,
                  child: const Icon(Icons.skip_next_rounded,
                      size: 28, semanticLabel: 'Saltar'),
                ),
              ),
              const SizedBox(height: 4),
              Text('Saltar', style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.label, required this.color, this.round});

  final String label;
  final String? round;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: .8,
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, key: const Key('phase-label'), style: style),
          if (round != null) Text(' · $round', style: style),
        ],
      ),
    );
  }
}

/// One segment per round: done, current (work) or still to do.
class _RoundBar extends StatelessWidget {
  const _RoundBar({
    required this.rounds,
    required this.segment,
    required this.color,
  });

  final int rounds;
  final IntervalSegment segment;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: .12);
    return Row(
      children: [
        for (var r = 1; r <= rounds; r++) ...[
          if (r > 1) const SizedBox(width: 4),
          Expanded(child: _segment(r, muted)),
        ],
      ],
    );
  }

  Widget _segment(int round, Color muted) {
    final current = segment.round;
    final done = round < current ||
        (round == current && segment.phase == IntervalPhase.rest);
    final active = round == current && segment.phase == IntervalPhase.work;
    final key = done
        ? const Key('round-done')
        : active
            ? const Key('round-current')
            : const Key('round-todo');
    return AnimatedContainer(
      key: key,
      duration: const Duration(milliseconds: 250),
      height: 6,
      decoration: BoxDecoration(
        color: done
            ? color.withValues(alpha: .55)
            : active
                ? color
                : muted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.valueKey,
    required this.label,
  });

  final IconData icon;
  final String value;
  final Key valueKey;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              value,
              key: valueKey,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
