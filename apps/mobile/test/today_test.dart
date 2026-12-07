import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/app.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpAt(WidgetTester tester, String locale) async {
  final db = LocalDb(NativeDatabase.memory());
  addTearDown(db.close);
  await db.writeSetting('locale', locale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        nowProvider.overrideWithValue(DateTime(2026, 12, 7, 6, 30)),
      ],
      child: const KoooiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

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
