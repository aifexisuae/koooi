import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/features/today/today_cards.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, sixteenDays;
import 'test_app.dart';

void main() {
  test('a saved layout survives new, unknown and repeated cards', () {
    expect(TodayLayout.parse(null).order, TodayCard.values);
    expect(TodayLayout.parse(null).isDefault, isTrue);

    final l = TodayLayout.parse('moon,-days,gone,moon');
    expect(l.order.toSet(), TodayCard.values.toSet());
    expect(l.order, hasLength(TodayCard.values.length));
    expect(l.hidden, {TodayCard.days});
    expect(
      l.order.indexOf(TodayCard.moon),
      lessThan(l.order.indexOf(TodayCard.days)),
    );
    expect(l.isDefault, isFalse);
    final again = TodayLayout.parse(l.encode());
    expect(again.order, l.order);
    expect(again.hidden, l.hidden);
  });

  FakeConditionsApi api() => FakeConditionsApi(
    {'conditions.open_meteo'},
    payload: sixteenDays(),
    notices: const [
      Advisory(
        id: 'a1',
        severity: 'danger',
        title: 'Rough sea',
        regionName: 'Kerala',
        regionCode: 'IN-KL',
      ),
    ],
  );

  testWidgets('hiding a card takes it off the page and is saved', (
    tester,
  ) async {
    final db = await pumpKoooi(
      tester,
      overrides: [conditionsApiProvider.overrideWithValue(api())],
    );
    expect(find.byKey(const Key('skyCard')), findsOneWidget);
    final open = find.byKey(const Key('customiseToday'));
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('todayCard-moon')));
    await tester.pumpAndSettle();
    expect(await db.readSetting('today_cards'), contains('-moon'));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skyCard')), findsNothing);
    expect(find.byKey(const Key('planStrip')), findsOneWidget);
  });

  testWidgets('dragging changes the order, and reset undoes it', (
    tester,
  ) async {
    final db = await pumpKoooi(tester, route: '/today/cards');
    await tester.timedDrag(
      find.byIcon(Icons.drag_handle_rounded).at(1),
      const Offset(0, -90),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect(await db.readSetting('today_cards'), startsWith('days,window,'));

    final reset = find.byKey(const Key('resetTodayCards'));
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(
      TodayLayout.parse(await db.readSetting('today_cards')).isDefault,
      isTrue,
    );
  });

  testWidgets('safety and the source show with every card hidden', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      seed: (db) => db.writeSetting(
        'today_cards',
        [for (final c in TodayCard.values) '-${c.name}'].join(','),
      ),
      overrides: [
        prototypeModeProvider.overrideWithValue(false),
        conditionsApiProvider.overrideWithValue(api()),
      ],
    );
    expect(find.byKey(const Key('tideScene')), findsOneWidget);
    // The readings move to the picture when their card is hidden.
    expect(find.byKey(const Key('hourReadings')), findsOneWidget);
    expect(find.byKey(const Key('planWarning')), findsOneWidget);
    expect(find.byKey(const Key('advisory-a1')), findsOneWidget);
    expect(find.byKey(const Key('officialAdvisories')), findsOneWidget);
    expect(find.byKey(const Key('todaySource')), findsOneWidget);
    expect(find.byKey(const Key('customiseToday')), findsOneWidget);
    expect(find.byKey(const Key('planStrip')), findsNothing);
    expect(find.byKey(const Key('planOutlook')), findsNothing);
    expect(find.byKey(const Key('nextWindow')), findsNothing);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('the screen fits in $locale at large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpKoooi(tester, locale: locale, route: '/today/cards');
      expect(tester.takeException(), isNull);
    });
  }
}
