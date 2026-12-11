import 'package:daily_focus/core/widgets/app_button.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/services/routine_repository.dart';
import 'package:daily_focus/modules/interval/views/interval_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements RoutineStore {
  final Map<String, String> data = {};
  @override
  String? read(String key) => data[key];
  @override
  void write(String key, String value) => data[key] = value;
}

Future<RoutineRepository> openHome(WidgetTester tester) async {
  final repo = RoutineRepository(MemoryStore());
  await tester.pumpWidget(MaterialApp(home: IntervalHomeScreen(repository: repo)));
  return repo;
}

void main() {
  testWidgets('a preset opens the idle summary, not a running timer',
      (tester) async {
    await openHome(tester);
    await tester.tap(find.byKey(const Key('preset-tabata')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('start-button')), findsOneWidget);
    expect(find.byKey(const Key('remaining')), findsNothing);
  });

  testWidgets('Listo is disabled until an exercise is chosen', (tester) async {
    await openHome(tester);
    await tester.tap(find.byKey(const Key('create-routine')));
    await tester.pumpAndSettle();
    AppButton done() => tester.widget<AppButton>(find.byKey(const Key('done-button')));
    expect(done().onPressed, isNull);
    await tester.tap(find.byKey(const Key('chip-plank')));
    await tester.pump();
    expect(done().onPressed, isNotNull);
  });

  testWidgets('with exercises hidden, Listo works without a selection',
      (tester) async {
    await openHome(tester);
    await tester.tap(find.byKey(const Key('create-routine')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('show-exercises-switch')));
    await tester.pump();
    expect(find.byKey(const Key('chip-plank')), findsNothing);
    expect(
        tester.widget<AppButton>(find.byKey(const Key('done-button'))).onPressed,
        isNotNull);
  });

  testWidgets('building saves the routine and opens its summary',
      (tester) async {
    final repo = await openHome(tester);
    await tester.tap(find.byKey(const Key('create-routine')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chip-squat')));
    await tester.tap(find.byKey(const Key('rounds-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('done-button')));
    await tester.pumpAndSettle();
    final IntervalRoutine saved = repo.list().single;
    expect(saved.name, 'Mi rutina');
    expect(saved.exerciseIds, ['squat']);
    expect(saved.rounds, 9);
    expect(saved.showExercises, isTrue);
    expect(find.byKey(const Key('start-button')), findsOneWidget);
  });

  group('selection interstitial hook', () {
    Future<List<String>> openWithHook(WidgetTester tester) async {
      final events = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: IntervalHomeScreen(
          repository: RoutineRepository(MemoryStore()),
          onSelectionConfirmed: () async => events.add('ad'),
        ),
      ));
      return events;
    }

    testWidgets('runs once after Listo and before the summary opens',
        (tester) async {
      final events = await openWithHook(tester);
      await tester.tap(find.byKey(const Key('create-routine')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chip-squat')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('done-button')));
      await tester.pumpAndSettle();
      expect(events, ['ad']);
      expect(find.byKey(const Key('start-button')), findsOneWidget);
    });

    testWidgets('not on preset taps, not when backing out of the builder',
        (tester) async {
      final events = await openWithHook(tester);
      await tester.tap(find.byKey(const Key('preset-tabata')));
      await tester.pumpAndSettle();
      expect(events, isEmpty);
      await tester.tap(find.byKey(const Key('close-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create-routine')));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(events, isEmpty);
    });

    testWidgets('a failing ad hook never blocks the summary', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: IntervalHomeScreen(
          repository: RoutineRepository(MemoryStore()),
          onSelectionConfirmed: () async => throw StateError('ad failed'),
        ),
      ));
      await tester.tap(find.byKey(const Key('create-routine')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chip-squat')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('done-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('start-button')), findsOneWidget);
    });
  });

  testWidgets('saved routines can be deleted', (tester) async {
    final repo = RoutineRepository(MemoryStore())
      ..save(IntervalRoutine(
          name: 'Mia',
          exerciseIds: const ['squat'],
          workSeconds: 20,
          restSeconds: 10,
          rounds: 2));
    await tester.pumpWidget(MaterialApp(home: IntervalHomeScreen(repository: repo)));
    expect(find.byKey(const Key('saved-Mia')), findsOneWidget);
    await tester.tap(find.byKey(const Key('delete-Mia')));
    await tester.pump();
    expect(find.byKey(const Key('saved-Mia')), findsNothing);
    expect(repo.list(), isEmpty);
  });
}
