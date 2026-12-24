import 'package:daily_focus/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) {
  return MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: Scaffold(body: Center(child: child)),
  );
}

ButtonStyle styleOf(WidgetTester tester) => tester
    .widget<ButtonStyleButton>(
      find.byWidgetPredicate((w) => w is ButtonStyleButton),
    )
    .style!;

void main() {
  testWidgets('each variant renders its Material button', (tester) async {
    final expected = {
      AppButtonVariant.primary: FilledButton,
      AppButtonVariant.secondary: FilledButton,
      AppButtonVariant.outline: OutlinedButton,
      AppButtonVariant.text: TextButton,
    };
    for (final entry in expected.entries) {
      await tester.pumpWidget(
        host(AppButton(label: 'Go', onPressed: () {}, variant: entry.key)),
      );
      expect(find.byType(entry.value), findsOneWidget, reason: '${entry.key}');
      expect(find.text('Go'), findsOneWidget);
    }
  });

  testWidgets('named constructors pick the variant', (tester) async {
    await tester.pumpWidget(
      host(
        Column(
          children: [
            AppButton.primary(label: 'a', onPressed: () {}),
            AppButton.secondary(label: 'b', onPressed: () {}),
            AppButton.outline(label: 'c', onPressed: () {}),
            AppButton.text(label: 'd', onPressed: () {}),
          ],
        ),
      ),
    );
    final variants = tester
        .widgetList<AppButton>(find.byType(AppButton))
        .map((b) => b.variant)
        .toList();
    expect(variants, AppButtonVariant.values);
  });

  testWidgets('tap calls onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(AppButton(label: 'Go', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });

  testWidgets('shows the icon next to the label', (tester) async {
    await tester.pumpWidget(
      host(AppButton(label: 'Add', icon: Icons.add, onPressed: () {})),
    );
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets('loading shows a spinner, hides the icon and blocks taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        AppButton(
          label: 'Sync',
          icon: Icons.sync,
          isLoading: true,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.sync), findsNothing);
    await tester.tap(find.text('Sync'));
    expect(taps, 0);
  });

  testWidgets('destructive primary uses the error colors', (tester) async {
    await tester.pumpWidget(
      host(AppButton(label: 'Delete', isDestructive: true, onPressed: () {})),
    );
    final scheme = Theme.of(tester.element(find.text('Delete'))).colorScheme;
    final style = styleOf(tester);
    expect(style.backgroundColor!.resolve({}), scheme.error);
    expect(style.foregroundColor!.resolve({}), scheme.onError);
  });

  testWidgets('destructive text uses the error color', (tester) async {
    await tester.pumpWidget(
      host(
        AppButton.text(
          label: 'Cancel timer',
          isDestructive: true,
          onPressed: () {},
        ),
      ),
    );
    final scheme = Theme.of(
      tester.element(find.text('Cancel timer')),
    ).colorScheme;
    expect(styleOf(tester).foregroundColor!.resolve({}), scheme.error);
  });

  testWidgets('expanded fills the available width with a 48dp min height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: AppButton(label: 'Wide', isExpanded: true, onPressed: () {}),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.width, 300);
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('null onPressed disables the button', (tester) async {
    await tester.pumpWidget(
      host(const AppButton(label: 'Off', onPressed: null)),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('padding follows Material 3 per variant and icon', (
    tester,
  ) async {
    Future<EdgeInsetsGeometry?> padding(AppButton button) async {
      await tester.pumpWidget(host(button));
      return styleOf(tester).padding!.resolve({});
    }

    expect(
      await padding(AppButton.primary(label: 'a', onPressed: () {})),
      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    );
    expect(
      await padding(
        AppButton.outline(label: 'a', icon: Icons.add, onPressed: () {}),
      ),
      const EdgeInsetsDirectional.fromSTEB(16, 12, 24, 12),
    );
    expect(
      await padding(AppButton.text(label: 'a', onPressed: () {})),
      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
    expect(
      await padding(
        AppButton.text(label: 'a', icon: Icons.add, onPressed: () {}),
      ),
      const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
    );
    expect(tester.getSize(find.byIcon(Icons.add)).width, 18);
  });
}
