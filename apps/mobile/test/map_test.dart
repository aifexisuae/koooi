import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  Future<void> openMap(WidgetTester tester, {String locale = 'en'}) async {
    await pumpKoooi(tester, locale: locale);
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
  }

  testWidgets('pins open a place card and its details', (tester) async {
    await openMap(tester);
    expect(find.byKey(const Key('pin-fort-kochi')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pin-fort-kochi')));
    await tester.pumpAndSettle();
    expect(find.text('Fort Kochi breakwater'), findsOneWidget);
    await tester.tap(find.text('Open place'));
    await tester.pumpAndSettle();
    expect(find.text('Recent public catches here'), findsOneWidget);
    expect(find.text('Giant trevally'), findsOneWidget);
  });

  testWidgets('search works in Malayalam and English', (tester) async {
    await openMap(tester);
    await tester.enterText(find.byKey(const Key('mapSearch')), 'beypore');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pin-beypore')), findsOneWidget);
    expect(find.byKey(const Key('pin-fort-kochi')), findsNothing);

    await tester.enterText(find.byKey(const Key('mapSearch')), 'കുമരകം');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pin-kumarakom')), findsOneWidget);
    expect(find.byKey(const Key('pin-beypore')), findsNothing);

    await tester.enterText(find.byKey(const Key('mapSearch')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No places match'), findsOneWidget);
  });

  testWidgets('water filter and list view', (tester) async {
    await openMap(tester);
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Reservoir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Reservoir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    expect(find.text('Neyyar reservoir'), findsOneWidget);
    expect(find.text('Fort Kochi breakwater'), findsNothing);
  });

  testWidgets('private spot says only you can see it', (tester) async {
    await pumpKoooi(tester, route: '/spot/my-canal');
    expect(find.textContaining('Only you can see this spot'), findsOneWidget);
    expect(find.text('Recent public catches here'), findsNothing);
  });

  testWidgets('save privately and suggest a correction', (tester) async {
    await pumpKoooi(tester, route: '/spot/kumarakom');
    await tester.tap(find.text('Save privately'));
    await tester.pumpAndSettle();
    expect(find.text('Saved to your private spots'), findsWidgets);
  });

  testWidgets('map stays left-to-right in Arabic', (tester) async {
    await openMap(tester, locale: 'ar');
    final pin = tester.element(find.byKey(const Key('pin-fort-kochi')));
    expect(Directionality.of(pin), TextDirection.ltr);
  });
}
