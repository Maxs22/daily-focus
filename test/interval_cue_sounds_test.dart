import 'dart:io';

import 'package:daily_focus/modules/interval/models/interval_cue_sounds.dart';
import 'package:daily_focus/modules/interval/models/interval_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every interval cue has its own bundled sound file', () {
    final assets = IntervalCue.values.map(intervalCueSound).toList();

    expect(assets.toSet(), hasLength(IntervalCue.values.length));
    for (final asset in assets) {
      expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
    }
  });
}
