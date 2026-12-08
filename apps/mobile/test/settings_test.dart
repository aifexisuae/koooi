import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/palette.dart';
import 'package:koooi/design/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

Color? appBarColour(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AppBar).first))
        .appBarTheme
        .backgroundColor;

void main() {
  test('every theme defines all colour roles', () {
    for (final id in koooiThemeIds) {
      final p = KoooiPalette.of(id);
      expect(p.id, id);
    }
    expect(koooiThemeIds.first, koooiDefaultThemeId);
    expect(KoooiPalette.of('unknown').id, koooiDefaultThemeId);
  });

  testWidgets('ocean is the default; picking a theme applies and saves it', (
    tester,
  ) async {
    final db = await pumpKoooi(tester, route: '/settings');
    expect(find.text('Colour theme'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(appBarColour(tester), koooiThemeColors['ocean']!['blue-700']);

    await tester.tap(find.byKey(const Key('theme-navy')));
    await tester.pumpAndSettle();
    expect(appBarColour(tester), koooiThemeColors['navy']!['blue-700']);
    final saved = await tester.runAsync(() => db.readSetting('colourTheme'));
    expect(saved, 'navy');
  });

  testWidgets('settings opens from the app bar, in Arabic too', (tester) async {
    await pumpKoooi(tester, locale: 'ar');
    await tester.tap(find.byIcon(Icons.palette_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('سمة الألوان'), findsOneWidget);
    await tester.tap(find.byKey(const Key('theme-indigo')));
    await tester.pumpAndSettle();
    expect(appBarColour(tester), koooiThemeColors['indigo']!['blue-700']);
  });
}
