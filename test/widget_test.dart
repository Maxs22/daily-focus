import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:daily_focus/core/services/storage_service.dart';
import 'package:daily_focus/core/theme/theme_controller.dart';
import 'package:daily_focus/main.dart';

// This routing test does not exercise disk persistence or downloadable fonts.
// Unexpected dependency access fails instead of silently returning dummy values.
class _SmokeStorage implements StorageService {
  @override
  bool get isFirstLaunch => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SmokeThemeController extends GetxController implements ThemeController {
  final RxBool darkMode = true.obs;

  @override
  ThemeData get lightTheme => ThemeData.light();

  @override
  ThemeData get darkTheme => ThemeData.dark();

  @override
  ThemeMode get themeMode => darkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Fresh install shows Daily Focus onboarding', (tester) async {
    Get.testMode = true;
    addTearDown(Get.reset);
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put<StorageService>(_SmokeStorage());
    Get.put<ThemeController>(_SmokeThemeController());

    await tester.pumpWidget(const DailyFocusApp());
    await tester.pumpAndSettle();

    expect(find.text('¿Qué es... Time Blocking?'), findsOneWidget);
    expect(find.text('Siguiente'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
