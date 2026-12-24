import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../models/interval_plan.dart';

/// Runs a list of [IntervalSegment]s with a one-second ticker and reports
/// sound cues. UI-agnostic: observe it with [addListener].
class IntervalEngine {
  IntervalEngine(this.segments, {required this.onCue, DateTime Function()? now})
      : assert(segments.isNotEmpty),
        _now = now ?? DateTime.now,
        _remaining = segments.first.seconds;

  final DateTime Function() _now;
  late DateTime _lastTick;
  bool _muted = false;

  final List<IntervalSegment> segments;
  final void Function(IntervalCue cue) onCue;

  final List<void Function()> _listeners = [];
  Timer? _timer;
  int _index = 0;
  int _remaining;
  bool _finished = false;
  bool _disposed = false;

  int get segmentIndex => _index;
  int get remaining => _remaining;
  IntervalSegment get segment => segments[_index];
  bool get isRunning => _timer != null;
  bool get isFinished => _finished;

  /// Seconds actually trained: paused and skipped time does not count.
  int get elapsedSeconds => _elapsed;

  /// Highest work round entered, for the completion summary.
  int get roundsReached => _roundsReached;
  int _elapsed = 0;
  int _roundsReached = 0;

  void _trackRound() {
    final current = segments[_index];
    if (current.phase == IntervalPhase.work && current.round > _roundsReached) {
      _roundsReached = current.round;
    }
  }

  void addListener(void Function() listener) => _listeners.add(listener);
  void removeListener(void Function() listener) => _listeners.remove(listener);

  void _notify() {
    if (_disposed) return;
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  /// Starts from the beginning. Calling it while running is a no-op.
  void start() {
    if (_timer != null || _finished || _disposed) return;
    _trackRound();
    _cue();
    _run();
    _notify();
  }

  void _run() {
    _lastTick = _now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    _notify();
  }

  /// Continues after [pause] without replaying the current cue.
  void resume() {
    if (_timer != null || _finished || _disposed) return;
    _run();
    _notify();
  }

  /// Jumps to the next segment, or finishes when already on the last one.
  void skip() {
    if (_finished || _disposed) return;
    _advance();
    _notify();
  }

  /// One timer step. Android can stall the timer with the screen off, so it
  /// consumes every second of wall clock since the previous step.
  @visibleForTesting
  void tick() {
    final now = _now();
    final late = (now.difference(_lastTick).inMilliseconds / 1000).round();
    _lastTick = now;
    final steps = late > 1 ? late : 1;
    for (var i = 0; i < steps && !_finished; i++) {
      // Cues of seconds that already went by stay silent.
      _muted = i < steps - 1;
      _remaining--;
      _elapsed++;
      _cue();
      if (_remaining <= 0) _advance();
    }
    _muted = false;
    _notify();
  }

  void _cue() {
    final cue = IntervalPlan.cueAt(segments, _index, _remaining);
    if (cue == null) return;
    if (_muted && cue != IntervalCue.finished) return;
    if (cue == IntervalCue.finished) {
      if (_finishedCueSent) return;
      _finishedCueSent = true;
    }
    onCue(cue);
  }

  void _advance() {
    if (_index == segments.length - 1) {
      _remaining = 0;
      _finished = true;
      _timer?.cancel();
      _timer = null;
      // Emitted once: a natural finish already sent it from _tick.
      _cue();
      return;
    }
    _index++;
    _remaining = segments[_index].seconds;
    _trackRound();
    _cue();
  }

  bool _finishedCueSent = false;

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _listeners.clear();
  }
}
