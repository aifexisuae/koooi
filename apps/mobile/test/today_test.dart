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
    // In the planner outlook, the moon card and the next-window card.
    expect(find.text('Major'), findsWidgets);
    expect(find.byKey(const Key('planWindows')), findsOneWidget);
    expect(find.byKey(const Key('nextWindow')), findsOneWidget);
    expect(find.text('Minor'), findsWidgets);
    // The tide picture scrolls too, sideways, inside the page.
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('May be out of date. Check again before you go.'),
      200,
      scrollable: page,
    );
    expect(find.text('Weather'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tides'), 200, scrollable: page);
    await tester.scrollUntilVisible(
      find.text('Your spots'),
      200,
      scrollable: page,
    );
    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('Today renders without overflow in $locale', (tester) async {
      await pumpAt(tester, locale);
      expect(tester.takeException(), isNull);
      expect(find.byType(Card), findsWidgets);
    });
  }

  testWidgets('the raised Log catch tab opens Log catch', (tester) async {
    await pumpAt(tester, 'en');
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Log catch'), findsOneWidget);
  });
}
