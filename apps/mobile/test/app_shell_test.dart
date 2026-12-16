import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/features/shell/home_shell.dart';
import 'package:koooi/app/app.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:material_ui/material_ui.dart';

Future<LocalDb> _pumpApp(WidgetTester tester, {LocalDb? db}) async {
  final database = db ?? LocalDb(NativeDatabase.memory());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localDbProvider.overrideWithValue(database)],
      child: const KoooiApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}

void main() {
  testWidgets('first launch is Malayalam with five tabs', (tester) async {
    final db = await _pumpApp(tester);
    addTearDown(db.close);

    for (final label in [
      'ഇന്ന്',
      'മാപ്പ്',
      'മീൻ ചേർക്കുക',
      'കൂട്ടായ്മ',
      'കടകൾ',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.byType(KoooiNavItem), findsNWidgets(5));
  });

  testWidgets('tabs navigate', (tester) async {
    final db = await _pumpApp(tester);
    addTearDown(db.close);

    await tester.tap(find.byIcon(Icons.storefront_outlined));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'കടകൾ'), findsWidgets);
  });

  testWidgets('switching to English persists on device', (tester) async {
    final db = await _pumpApp(tester);
    addTearDown(db.close);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('todayHero')),
        matching: find.text('Fishing Planner'),
      ),
      findsOneWidget,
    );
    expect(await db.readSetting('locale'), 'en');
  });

  testWidgets('saved English choice is used on next launch', (tester) async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    await db.writeSetting('locale', 'en');

    await _pumpApp(tester, db: db);
    expect(find.text('Shops'), findsOneWidget);
  });

  testWidgets('Arabic lays out right-to-left', (tester) async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    await db.writeSetting('locale', 'ar');

    await _pumpApp(tester, db: db);
    expect(
      find.descendant(
        of: find.byKey(const Key('todayHero')),
        matching: find.text('مخطط الصيد'),
      ),
      findsOneWidget,
    );
    final context = tester.element(find.byType(KoooiNavBar));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('Hindi is available', (tester) async {
    final db = LocalDb(NativeDatabase.memory());
    addTearDown(db.close);
    await db.writeSetting('locale', 'hi');

    await _pumpApp(tester, db: db);
    expect(
      find.descendant(
        of: find.byKey(const Key('todayHero')),
        matching: find.text('फ़िशिंग प्लानर'),
      ),
      findsOneWidget,
    );
    final context = tester.element(find.byType(KoooiNavBar));
    expect(Directionality.of(context), TextDirection.ltr);
  });
}
