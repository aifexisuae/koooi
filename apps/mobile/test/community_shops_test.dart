import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  Future<void> openTab(
    WidgetTester tester,
    IconData icon, {
    String locale = 'en',
  }) async {
    await pumpKoooi(tester, locale: locale);
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
  }

  testWidgets('feed filters, like, block with undo', (tester) async {
    await openTab(tester, Icons.forum_outlined);
    expect(find.byKey(const Key('post-p1')), findsOneWidget);

    await tester.tap(find.text('Questions'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('post-p1')), findsNothing);
    expect(find.byKey(const Key('post-p3')), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('42'));
    await tester.pumpAndSettle();
    expect(find.text('43'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block Anu K.'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('post-p1')), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('post-p1')), findsOneWidget);
  });

  testWidgets('report asks for a reason', (tester) async {
    await openTab(tester, Icons.forum_outlined);
    await tester.tap(find.byKey(const Key('menu-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam or selling'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Moderators review reports'), findsOneWidget);
  });

  testWidgets('clubs and events open with rules', (tester) async {
    await openTab(tester, Icons.forum_outlined);
    await tester.tap(find.text('Clubs and events'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pearl spot catch and release day'));
    await tester.pumpAndSettle();
    expect(find.text('Rules'), findsOneWidget);
    await tester.tap(find.text('Enter this event'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('entries open with club accounts'),
      findsOneWidget,
    );
  });

  testWidgets('claim an offer shows a sample code', (tester) async {
    await openTab(tester, Icons.storefront_outlined);
    await tester.tap(find.text('10% off braided line'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim offer'));
    await tester.pumpAndSettle();
    expect(find.text('KOI-7Q4M'), findsOneWidget);
    expect(
      find.text('Sample code. It will not work in shops.'),
      findsOneWidget,
    );
  });

  testWidgets('expired offers cannot be claimed', (tester) async {
    await pumpKoooi(tester, route: '/offers/o3');
    expect(find.text('Expired'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Claim offer'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shops list shows verification', (tester) async {
    await openTab(tester, Icons.storefront_outlined);
    await tester.tap(find.widgetWithText(Tab, 'Shops'));
    await tester.pumpAndSettle();
    expect(find.text('Cochin Tackle House'), findsWidgets);
    expect(find.byIcon(Icons.verified), findsWidgets);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('community and shops render in $locale', (tester) async {
      await openTab(tester, Icons.forum_outlined, locale: locale);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.storefront_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await pumpKoooi(tester, locale: locale, route: '/offers/o1');
      expect(tester.takeException(), isNull);
      await pumpKoooi(tester, locale: locale, route: '/events/e1');
      expect(tester.takeException(), isNull);
    });
  }
}
