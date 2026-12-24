import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/services/interval_engine.dart';
import 'package:daily_focus/modules/interval/services/phase_alerts.dart';
import 'package:daily_focus/modules/interval/services/routine_repository.dart';
import 'package:daily_focus/modules/interval/services/watch_detector.dart';
import 'package:daily_focus/modules/interval/views/interval_workout_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final routine = IntervalRoutine(
  name: 'Demo',
  exerciseIds: const ['squat', 'plank'],
  workSeconds: 20,
  restSeconds: 10,
  rounds: 2,
  prepSeconds: 5,
);

class FakeScheduler implements PhaseAlertScheduler {
  final calls = <String>[];
  List<PhaseAlert> last = const [];

  @override
  Future<void> schedule(List<PhaseAlert> alerts) async {
    calls.add('schedule');
    last = alerts;
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
}

class MemoryStore implements RoutineStore {
  final values = <String, String>{};
  @override
  String? read(String key) => values[key];
  @override
  void write(String key, String value) => values[key] = value;
}

void main() {
  test('one alert per upcoming phase change, timed from now', () {
    final segments = IntervalPlan.build(routine);
    final alerts = buildPhaseAlerts(segments, 0, 5, (id) => id);
    expect(alerts.map((a) => a.delay.inSeconds), [5, 25, 35, 55]);
    expect(alerts.map((a) => a.title),
        ['Trabajo', 'Descanso', 'Trabajo', 'Rutina completa']);
    expect(alerts[0].body, 'squat');
    expect(alerts[1].body, 'Sigue: plank');
    expect(alerts[0].timeout.inSeconds, 20);
  });

  test('from the middle of a phase only the rest of it is counted', () {
    final alerts =
        buildPhaseAlerts(IntervalPlan.build(routine), 1, 7, (id) => id);
    expect(alerts.map((a) => a.delay.inSeconds), [7, 17, 37]);
  });

  test('engine catches up with the wall clock after being stalled', () {
    var now = DateTime(2026);
    final cues = <IntervalCue>[];
    final engine = IntervalEngine(IntervalPlan.build(routine),
        onCue: cues.add, now: () => now);
    engine.start();
    cues.clear();
    now = now.add(const Duration(seconds: 28));
    engine.tick();
    // prep 5 + work 20 + 3s into the rest
    expect(engine.segment.phase, IntervalPhase.rest);
    expect(engine.remaining, 7);
    expect(cues.length, lessThanOrEqualTo(1));
    now = now.add(const Duration(minutes: 5));
    engine.tick();
    expect(engine.isFinished, isTrue);
    expect(cues.last, IntervalCue.finished);
    engine.dispose();
  });

  testWidgets('watch alerts follow the toggle, pause, resume and close',
      (tester) async {
    final scheduler = FakeScheduler();
    final store = MemoryStore();
    Widget app() => MaterialApp(
          home: IntervalWorkoutScreen(
            routine: routine,
            onCue: (_) {},
            alerts: scheduler,
            settings: store,
            hasWatch: () async => true,
          ),
        );
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.tap(find.byKey(const Key('watch-alerts-switch')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    expect(scheduler.calls, ['schedule']);
    expect(scheduler.last, hasLength(4));
    await tester.tap(find.byKey(const Key('toggle-button')));
    await tester.pump();
    expect(scheduler.calls.last, 'cancel');
    await tester.tap(find.byKey(const Key('toggle-button')));
    await tester.pump();
    expect(scheduler.calls.last, 'schedule');
    await tester.tap(find.byKey(const Key('skip-button')));
    await tester.pump();
    expect(scheduler.last, hasLength(3));
    await tester.pumpWidget(const SizedBox());
    expect(scheduler.calls.last, 'cancel');

    // The choice is remembered.
    await tester.pumpWidget(app());
    await tester.pump();
    expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('watch-alerts-switch')))
            .value,
        isTrue);
  });

  test('only wearable companion apps count as a watch', () {
    for (final package in [
      'com.samsung.android.app.watchmanager',
      'com.samsung.android.neatplugin',
      'com.garmin.android.apps.connectmobile',
    ]) {
      expect(WatchDetector.isCompanion(package), isTrue, reason: package);
    }
    for (final package in [
      'com.google.android.projection.gearhead',
      'com.sec.android.app.launcher',
    ]) {
      expect(WatchDetector.isCompanion(package), isFalse, reason: package);
    }
  });

  testWidgets('without a watch the option is hidden and nothing is scheduled',
      (tester) async {
    final scheduler = FakeScheduler();
    await tester.pumpWidget(MaterialApp(
      home: IntervalWorkoutScreen(
        routine: routine,
        onCue: (_) {},
        alerts: scheduler,
        // Left on from a day when a watch was paired.
        settings: MemoryStore()..write('interval_watch_alerts', 'true'),
        hasWatch: () async => false,
      ),
    ));
    await tester.pump();
    expect(find.byKey(const Key('watch-alerts-switch')), findsNothing);
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    expect(scheduler.calls, isNot(contains('schedule')));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with the option off nothing is scheduled', (tester) async {
    final scheduler = FakeScheduler();
    await tester.pumpWidget(MaterialApp(
      home: IntervalWorkoutScreen(
        routine: routine,
        onCue: (_) {},
        alerts: scheduler,
        settings: MemoryStore(),
      ),
    ));
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    expect(scheduler.calls, isNot(contains('schedule')));
    await tester.pumpWidget(const SizedBox());
  });
}
