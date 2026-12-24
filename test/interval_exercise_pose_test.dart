import 'package:daily_focus/modules/interval/models/exercise_library.dart';
import 'package:daily_focus/modules/interval/views/widgets/exercise_pose_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(String id, {bool animating = true}) => MaterialApp(
      home: Scaffold(
        body: ExercisePoseWidget(exerciseId: id, animating: animating),
      ),
    );

void main() {
  testWidgets('every library exercise renders the stick figure', (tester) async {
    for (final e in ExerciseLibrary.all) {
      await tester.pumpWidget(host(e.id));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('pose-painter')), findsOneWidget, reason: e.id);
      expect(tester.takeException(), isNull, reason: e.id);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('unknown id falls back to an icon without throwing',
      (tester) async {
    await tester.pumpWidget(host('does-not-exist'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('pose-fallback')), findsOneWidget);
    expect(find.byKey(const Key('pose-painter')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('animating false keeps the figure still', (tester) async {
    await tester.pumpWidget(host('squat', animating: false));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('animating true runs and toggling to false stops it',
      (tester) async {
    await tester.pumpWidget(host('squat'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(host('squat', animating: false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  test('every exercise has its own pair of distinct 11-joint poses', () {
    final seen = <String, String>{};
    for (final e in ExerciseLibrary.all) {
      final poses = exercisePosesFor(e.id);
      expect(poses, isNotNull, reason: e.id);
      expect(poses!.length, 2, reason: e.id);
      for (final pose in poses) {
        expect(pose.length, poseJointCount, reason: e.id);
        for (final j in pose) {
          expect(j.dx, inInclusiveRange(0, 1), reason: e.id);
          expect(j.dy, inInclusiveRange(0, 1), reason: e.id);
        }
      }
      expect(poses[0], isNot(equals(poses[1])), reason: '${e.id} must move');
      final signature = poses.map((p) => p.join()).join('|');
      expect(seen[signature], isNull,
          reason: '${e.id} shares its poses with ${seen[signature]}');
      seen[signature] = e.id;
    }
  });

  test('equipment exercises draw their equipment', () {
    for (final id in [
      'rope_waves',
      'step_jumps',
      'tricep_dips',
      'palof_press',
      'goblet_squat',
      'bulgarian_squat',
      'incline_pushup',
    ]) {
      expect(exercisePropFor(id), isNotNull, reason: id);
    }
    expect(exercisePropFor('squat'), isNull);
  });
}
