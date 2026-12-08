import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

Future<void> pumpAt(WidgetTester tester, String locale) =>
    pumpKoooi(tester, locale: locale);

void main() {
  testWidgets('Today shows advisory, moon, weather, tides and spots', (
    tester,
  ) async {
    await pumpAt(tester, 'en');
    expect(find.text('Advisory'), findsOneWidget);
    expect(find.text('Moon and feeding windows'), findsOneWidget);
    expect(find.text('Major'), findsNWidgets(2));
    expect(find.text('Minor'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('May be out of date. Check again before you go.'),
      200,
    );
    expect(find.text('Weather'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tides'), 200);
    await tester.scrollUntilVisible(find.text('Your spots'), 200);
    expect(find.text('Log a catch'), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('Today renders without overflow in $locale', (tester) async {
      await pumpAt(tester, locale);
      expect(tester.takeException(), isNull);
      expect(find.byType(Card), findsWidgets);
    });
  }

  testWidgets('quick log opens the Log catch tab', (tester) async {
    await pumpAt(tester, 'en');
    await tester.tap(find.text('Log a catch'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Log catch'), findsOneWidget);
  });
}
