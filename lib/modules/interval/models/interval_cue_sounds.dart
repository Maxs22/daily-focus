import 'interval_plan.dart';

/// Bundled sound for each interval cue, relative to the `assets/` folder.
String intervalCueSound(IntervalCue cue) {
  switch (cue) {
    case IntervalCue.countdown:
      return 'sounds/interval_countdown.wav';
    case IntervalCue.workStart:
      return 'sounds/interval_work_start.wav';
    case IntervalCue.restStart:
      return 'sounds/interval_rest_start.wav';
    case IntervalCue.finished:
      return 'sounds/interval_finished.wav';
  }
}
