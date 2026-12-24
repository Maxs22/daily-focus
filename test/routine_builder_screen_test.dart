import 'package:daily_focus/modules/interval/models/exercise_library.dart';
import 'package:daily_focus/modules/interval/models/interval_routine.dart';
import 'package:daily_focus/modules/interval/views/routine_builder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: RoutineBuilderScreen()));
}

Future<void> tapTile(WidgetTester tester, String key) async {
  final tile = find.byKey(Key(key));
  if (tile.evaluate().isEmpty) {
    final section = ExerciseLibrary.byId(key.substring(5))!.section;
    final header = find.byKey(Key('section-${section.name}'));
    await tester.scrollUntilVisible(
      header,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    if (tile.evaluate().isEmpty) {
      await tester.tap(header);
      await tester.pump();
    }
  }
  await tester.scrollUntilVisible(
    tile,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(tile);
}

void main() {
  testWidgets('exercise tiles are large and keep their size when selected', (
    tester,
  ) async {
    await open(tester);
    final tile = find.byKey(const Key('chip-squat'));
    final before = tester.getSize(tile);
    expect(before.height, greaterThanOrEqualTo(56));
    final neighbor = tester.getTopLeft(
      find.byKey(const Key('chip-jump_squat')),
    );
    await tester.tap(tile);
    await tester.pump();
    expect(tester.getSize(tile), before);
    expect(
      tester.getTopLeft(find.byKey(const Key('chip-jump_squat'))),
      neighbor,
    );
  });

  testWidgets('sections start collapsed except squats and open on tap', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('chip-squat')), findsOneWidget);
    expect(find.byKey(const Key('chip-palof_press')), findsNothing);
    await tapTile(tester, 'chip-palof_press');
    await tester.pump();
    expect(find.byKey(const Key('order-palof_press')), findsOneWidget);
    expect(find.text('1 elegido'), findsOneWidget);
  });

  testWidgets('selected tiles show their order in the routine', (tester) async {
    await open(tester);
    await tapTile(tester, 'chip-plank');
    await tapTile(tester, 'chip-squat');
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('order-plank'))).data, '1');
    expect(tester.widget<Text>(find.byKey(const Key('order-squat'))).data, '2');
    await tapTile(tester, 'chip-plank');
    await tester.pump();
    expect(find.byKey(const Key('order-plank')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('order-squat'))).data, '1');
  });

  testWidgets('shows the total duration and updates it with the timings', (
    tester,
  ) async {
    await open(tester);
    String total() =>
        tester.widget<Text>(find.byKey(const Key('builder-total'))).data!;
    // Defaults: prep 5 + 8 x 30 work + 7 x 15 rest = 350 s.
    final defaults = IntervalRoutine(
      name: 'x',
      exerciseIds: const [],
      workSeconds: 30,
      restSeconds: 15,
      rounds: 8,
      prepSeconds: 5,
    );
    final m = defaults.totalSeconds ~/ 60;
    final s = (defaults.totalSeconds % 60).toString().padLeft(2, '0');
    expect(total(), 'Total $m:$s min');
    await tester.tap(find.byKey(const Key('rounds-minus')));
    await tester.pump();
    expect(total(), isNot('Total $m:$s min'));
  });

  testWidgets('steppers use 48dp round buttons', (tester) async {
    await open(tester);
    final size = tester.getSize(find.byKey(const Key('work-plus')));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });
}
