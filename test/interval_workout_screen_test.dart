import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/views/interval_workout_screen.dart';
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
    expect(find.text('Preparate'), findsOneWidget);
    expect(find.text('Sigue: Sentadillas'), findsOneWidget); // prep announces
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Trabajo'), findsOneWidget);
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
    expect(find.text('Trabajo'), findsOneWidget);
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
    expect(find.text('Descanso'), findsOneWidget);
    await tester.tap(find.byKey(const Key('skip-button'))); // -> work 2
    await tester.pump();
    await tester.tap(find.byKey(const Key('skip-button'))); // finish
    await tester.pump();
    expect(find.byKey(const Key('finished-title')), findsOneWidget);
  });
}
