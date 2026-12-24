import 'dart:async';

import '../models/interval_plan.dart';

/// Runs a list of [IntervalSegment]s with a one-second ticker and reports
/// sound cues. UI-agnostic: observe it with [addListener].
class IntervalEngine {
  IntervalEngine(this.segments, {required this.onCue})
      : assert(segments.isNotEmpty),
        _remaining = segments.first.seconds;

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
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _notify();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    _notify();
  }

  /// Continues after [pause] without replaying the current cue.
  void resume() {
    if (_timer != null || _finished || _disposed) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _notify();
  }

  /// Jumps to the next segment, or finishes when already on the last one.
  void skip() {
    if (_finished || _disposed) return;
    _advance();
    _notify();
  }

  void _tick() {
    _remaining--;
    _elapsed++;
    _cue();
    if (_remaining <= 0) _advance();
    _notify();
  }

  void _cue() {
    final cue = IntervalPlan.cueAt(segments, _index, _remaining);
    if (cue == null) return;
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
