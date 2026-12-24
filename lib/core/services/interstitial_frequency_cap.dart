/// Pure rule deciding whether an interstitial may be shown.
///
/// After a selection: once every [minRoutines] confirmed routines AND at least
/// [minGap] apart, never in the first session. After a finished routine it
/// always shows. Neither shows with ads disabled or without consent. State is per app run on purpose: a restart only makes
/// the cap stricter, never looser than the first-session rule.
class InterstitialFrequencyCap {
  InterstitialFrequencyCap({
    DateTime Function()? clock,
    this.minRoutines = 2,
    this.minGap = const Duration(minutes: 3),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final int minRoutines;
  final Duration minGap;

  int _routinesSinceShown = 0;
  DateTime? _lastShown;

  /// Call once each time the user confirms a routine selection.
  void registerRoutine() => _routinesSinceShown++;

  /// Call when an interstitial was actually displayed.
  void markShown() {
    _routinesSinceShown = 0;
    _lastShown = _clock();
  }

  /// Read-only: asking never consumes the counters.
  bool shouldShow({
    required bool isFirstSession,
    required bool adsEnabled,
    required bool consentReady,
    bool requireRoutineCount = true,
  }) {
    if (!adsEnabled || !consentReady) return false;
    // requireRoutineCount is false for a completed routine.
    if (!requireRoutineCount) return true;
    if (isFirstSession || _routinesSinceShown < minRoutines) return false;
    final last = _lastShown;
    if (last != null && _clock().difference(last) < minGap) return false;
    return true;
  }
}
