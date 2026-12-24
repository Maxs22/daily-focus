import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/views/interval_workout_screen.dart';
import 'package:daily_focus/modules/interval/views/widgets/phase_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

IntervalRoutine routine({bool show = true}) => IntervalRoutine(
      name: 'Demo',
      exerciseIds: const ['squat', 'plank'],
      workSeconds: 5,
      restSeconds: 3,
      rounds: 2,
      prepSeconds: 2,
      showExercises: show,
    );

Future<List<IntervalCue>> pump(WidgetTester tester, IntervalRoutine r) async {
  final cues = <IntervalCue>[];
  await tester.pumpWidget(MaterialApp(
    home: IntervalWorkoutScreen(routine: r, onCue: cues.add),
  ));
  return cues;
}

void main() {
  testWidgets('a routine finished in the background reports on return',
      (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: IntervalWorkoutScreen(
        routine: routine(),
        onCue: (_) {},
        onFinished: () async => finished++,
      ),
    ));
    await tester.tap(find.byKey(const Key('start-button')));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 30));
    expect(finished, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reports a finished routine exactly once', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: IntervalWorkoutScreen(
        routine: routine(),
        onCue: (_) {},
        onFinished: () async => finished++,
      ),
    ));
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 10));
    expect(finished, 0);
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 10));
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens idle with total time and does not start by itself',
      (tester) async {
    final cues = await pump(tester, routine());
    expect(find.byKey(const Key('start-button')), findsOneWidget);
    expect(find.text('00:15'), findsOneWidget); // 2 + 5 + 3 + 5
    await tester.pump(const Duration(seconds: 10));
    expect(cues, isEmpty);
    expect(find.byKey(const Key('remaining')), findsNothing);
  });

  testWidgets('shows current exercise and "Sigue" during work', (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    expect(find.text('PREPARATE'), findsOneWidget);
    expect(find.text('Sigue: Sentadillas'), findsOneWidget); // prep announces
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('TRABAJO'), findsOneWidget);
    expect(find.byKey(const Key('current-exercise')), findsOneWidget);
    expect(find.text('Sentadillas'), findsOneWidget);
    expect(find.text('Sigue: Plancha'), findsOneWidget);
    expect(find.byKey(const Key('pose-painter')), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // dispose engine timer
  });

  testWidgets('hidden exercises: no exercise name and no "Sigue" at all',
      (tester) async {
    await pump(tester, routine(show: false));
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('TRABAJO'), findsOneWidget);
    expect(find.byKey(const Key('current-exercise')), findsNothing);
    expect(find.byKey(const Key('next-exercise')), findsNothing);
    expect(find.textContaining('Sentadillas'), findsNothing);
    expect(find.byKey(const Key('pose-painter')), findsNothing);
    expect(find.byKey(const Key('pose-fallback')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pause stops the clock, skip advances, end shows finished',
      (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2)); // work, 5s
    await tester.tap(find.byKey(const Key('toggle-button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('00:05'), findsOneWidget);
    await tester.tap(find.byKey(const Key('skip-button'))); // -> rest
    await tester.pump();
    expect(find.text('DESCANSO'), findsOneWidget);
    await tester.tap(find.byKey(const Key('skip-button'))); // -> work 2
    await tester.pump();
    await tester.tap(find.byKey(const Key('skip-button'))); // finish
    await tester.pump();
    expect(find.byKey(const Key('finished-title')), findsOneWidget);
  });

  testWidgets('round bar has one segment per round and fills as rounds end',
      (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2)); // work round 1
    expect(find.byKey(const Key('round-current')), findsOneWidget);
    expect(find.byKey(const Key('round-todo')), findsOneWidget);
    expect(find.byKey(const Key('round-done')), findsNothing);
    await tester.tap(find.byKey(const Key('skip-button'))); // rest round 1
    await tester.pump();
    expect(find.byKey(const Key('round-done')), findsOneWidget);
    expect(find.byKey(const Key('round-todo')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ring shows the remaining fraction of the phase in a fixed color',
      (tester) async {
    final cues = <IntervalCue>[];
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.red),
      home: IntervalWorkoutScreen(routine: routine(), onCue: cues.add),
    ));
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2)); // work, 5s
    PhaseRing ring() => tester.widget<PhaseRing>(find.byKey(const Key('phase-ring')));
    expect(ring().progress, 1.0);
    expect(ring().color, IntervalPhaseColors.work);
    await tester.pump(const Duration(seconds: 1));
    expect(ring().progress, closeTo(0.8, 0.001));
    await tester.tap(find.byKey(const Key('skip-button'))); // rest
    await tester.pump();
    expect(ring().color, IntervalPhaseColors.rest);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ring arc keeps moving through every second and freezes on pause',
      (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2)); // work, 5s
    double arc() => (tester
            .widget<CustomPaint>(find.descendant(
                of: find.byKey(const Key('phase-ring')),
                matching: find.byType(CustomPaint)))
            .painter as dynamic)
        .progress as double;
    var previous = arc();
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(arc(), lessThan(previous), reason: 'stalled at ${(i + 1) * 100}ms');
      previous = arc();
    }
    expect(previous, closeTo(.82, .001));
    await tester.tap(find.byKey(const Key('toggle-button')));
    await tester.pump();
    final paused = arc();
    await tester.pump(const Duration(seconds: 2));
    expect(arc(), paused);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pause is large and skip has a 56dp touch target', (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    final pause = tester.getSize(find.byKey(const Key('toggle-button')));
    final skip = tester.getSize(find.byKey(const Key('skip-button')));
    expect(pause.width, greaterThanOrEqualTo(72));
    expect(pause.height, greaterThanOrEqualTo(72));
    expect(skip.width, greaterThanOrEqualTo(56));
    expect(skip.height, greaterThanOrEqualTo(56));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('rest previews the next exercise in a card', (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(const Key('skip-button'))); // rest
    await tester.pump();
    expect(find.byKey(const Key('next-card')), findsOneWidget);
    expect(find.text('Sigue: Plancha'), findsOneWidget);
    expect(find.text('Prepárate para el siguiente ejercicio'), findsOneWidget);
    expect(find.byKey(const Key('pose-painter')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('info button shows the exercise description on demand',
      (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('exercise-description')), findsNothing);
    await tester.tap(find.byKey(const Key('exercise-info')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('exercise-description')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('close asks before leaving a running workout', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => IntervalWorkoutScreen(routine: routine(), onCue: (_) {}),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('close-button')));
    await tester.pump();
    expect(find.text('¿Salir del entrenamiento?'), findsOneWidget);
    await tester.tap(find.text('Seguir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(IntervalWorkoutScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('close-button')));
    await tester.pump();
    await tester.tap(find.text('Salir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(IntervalWorkoutScreen), findsNothing);
  });

  testWidgets('close leaves immediately before the workout starts',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => IntervalWorkoutScreen(routine: routine(), onCue: (_) {}),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('close-button')));
    await tester.pumpAndSettle();
    expect(find.byType(IntervalWorkoutScreen), findsNothing);
  });

  testWidgets('finish shows a summary with trained time and rounds',
      (tester) async {
    await pump(tester, routine());
    await tester.tap(find.byKey(const Key('start-button')));
    await tester.pump(const Duration(seconds: 3)); // prep 2 + 1s of work
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('skip-button')));
      await tester.pump();
    }
    expect(find.text('¡Entrenamiento completo!'), findsOneWidget);
    expect(find.byKey(const Key('finished-badge')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('summary-time'))).data,
      '00:03',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('summary-rounds'))).data,
      '2 / 2',
    );
    expect(find.text('Tiempo total'), findsOneWidget);
    expect(find.text('Rondas'), findsOneWidget);
    expect(find.byKey(const Key('toggle-button')), findsNothing);
    expect(find.byKey(const Key('finish-back-button')), findsOneWidget);
  });

  testWidgets('pre-start summary is horizontally centered', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Narrow text, like on a phone, so the content does not fill the width.
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(.3)),
        child: child!,
      ),
      home: IntervalWorkoutScreen(routine: routine(), onCue: (_) {}),
    ));
    final screenCenter = tester.getSize(find.byType(Scaffold)).width / 2;
    for (final key in ['start-button', 'summary-total']) {
      expect(tester.getCenter(find.byKey(Key(key))).dx,
          closeTo(screenCenter, 0.5),
          reason: key);
    }
  });
}
