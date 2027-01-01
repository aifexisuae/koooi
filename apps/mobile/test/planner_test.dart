import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, sample, sixteenDays;
import 'test_app.dart';

/// S14-01 "Best days this week": still parsed (the server sends it), no
/// longer shown.
final weekPayload = {
  ...sample,
  'week': [
    {
      'date': '2026-12-07',
      'score': 91,
      'label': 'excellent',
      'reasons': [
        {'kind': 'swell', 'rating': 'excellent', 'height_m': 0.4},
        {'kind': 'wind', 'rating': 'excellent', 'kmh': 12},
        {
          'kind': 'tide',
          'rating': 'good',
          'turns': [
            {'time': '2026-12-07T06:00', 'kind': 'low', 'window': 'dawn'},
          ],
        },
        {'kind': 'moon', 'rating': 'excellent', 'phase': 'full', 'days_off': 1},
      ],
    },
    {
      'date': '2026-12-08',
      'score': 20,
      'label': 'poor',
      'reasons': [
        {'kind': 'swell', 'rating': 'poor', 'height_m': 2.1},
        {'kind': 'tide', 'rating': 'fair', 'turns': <Object>[]},
        {'kind': 'moon', 'rating': 'fair', 'phase': null, 'days_off': 4},
      ],
    },
  ],
};

void main() {
  test('week scores parse and old payloads have none', () {
    final c = LiveConditions.fromJson(weekPayload);
    expect(c.week, hasLength(2));
    expect(c.week.first.label, 'excellent');
    expect(c.week.first.reasons.first.value, 0.4);
    expect(c.week.first.reasons[2].turns.single.window, 'dawn');
    expect(c.week.first.reasons[3].daysOff, 1);
    expect(LiveConditions.fromJson(sample).week, isEmpty);
    // Kept when the app stamps the fetch time.
    expect(c.stamped(DateTime(2026)).week, hasLength(2));
  });

  Future<FakeConditionsApi> pumpPlanner(
    WidgetTester tester, {
    Map<String, dynamic>? payload,
    List<Advisory> notices = const [],
    String locale = 'en',
  }) async {
    final api = FakeConditionsApi(
      {'conditions.open_meteo'},
      payload: payload ?? sixteenDays(),
      notices: notices,
    );
    await pumpKoooi(
      tester,
      locale: locale,
      overrides: [conditionsApiProvider.overrideWithValue(api)],
    );
    return api;
  }

  testWidgets('seven days with today marked, no day rating', (tester) async {
    await pumpPlanner(tester);
    expect(find.byKey(const Key('planStrip')), findsOneWidget);
    for (var d = 7; d <= 13; d++) {
      expect(
        find.byKey(Key('planDay-2026-12-${d.toString().padLeft(2, '0')}')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const Key('planDay-2026-12-14')), findsNothing);
    // The server's score is no longer shown (owner decision 16 Dec 2026).
    expect(find.text('Excellent'), findsNothing);
    expect(find.text('Best days this week'), findsNothing);
    expect(find.byKey(const Key('planBadgeLive')), findsOneWidget);
    expect(find.byKey(const Key('planTides')), findsOneWidget);
  });

  testWidgets('day bars show waves in feet, or wind inland', (tester) async {
    await pumpPlanner(tester);
    expect(find.text('Highest waves each day, in feet'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    // The plain sample has wind for two days and no daily waves.
    await pumpPlanner(tester, payload: sample);
    expect(find.text('Strongest wind each day, in km/h'), findsOneWidget);
  });

  testWidgets('picking a later day changes every section', (tester) async {
    await pumpPlanner(tester, payload: weekPayload);
    await tester.tap(find.byKey(const Key('planDay-2026-12-08')));
    await tester.pumpAndSettle();
    final outlook = find.byKey(const Key('planOutlook'));
    expect(
      find.descendant(of: outlook, matching: find.text('Tue, Dec 8, 2026')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('planBadgeForecast')), findsOneWidget);
    expect(
      find.descendant(of: outlook, matching: find.text('70%')),
      findsOneWidget,
    );
    // The tide model only covers the first days: a gap, not a guess.
    expect(find.byKey(const Key('planTideMissing')), findsOneWidget);
    // The live "now" block is for today only.
    expect(find.byKey(const Key('liveConditions')), findsNothing);
    expect(find.byKey(const Key('nextWindow')), findsOneWidget);
    expect(find.text('Checklist for this day'), findsOneWidget);
  });

  testWidgets('days past the forecast say so', (tester) async {
    await pumpPlanner(tester, payload: weekPayload);
    await tester.tap(find.byKey(const Key('planDay-2026-12-10')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planUnavailable')), findsOneWidget);
  });

  testWidgets('later days page and the edges stop', (tester) async {
    await pumpPlanner(tester);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('planPrev'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('planNext')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planDay-2026-12-14')), findsOneWidget);
    await tester.tap(find.byKey(const Key('planNext')));
    await tester.pumpAndSettle();
    // Day 16 onwards is past the provider's horizon.
    expect(find.byKey(const Key('planDay-2026-12-23')), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('planNext'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('planDay-2026-12-23')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planUnavailable')), findsOneWidget);
  });

  testWidgets('the picked day survives switching tabs', (tester) async {
    await pumpPlanner(tester);
    await tester.tap(find.byKey(const Key('planDay-2026-12-09')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planBadgeForecast')), findsOneWidget);
    expect(find.text('Wed, Dec 9, 2026'), findsWidgets);
  });

  testWidgets('changing place fetches that place and labels it', (
    tester,
  ) async {
    final api = await pumpPlanner(tester);
    await tester.tap(find.byKey(const Key('planChangePlace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planPublic-fort-kochi')));
    await tester.pumpAndSettle();
    expect(api.asked.last, (9.97, 76.24));
    expect(find.byKey(const Key('planPlacePill')), findsOneWidget);
    expect(find.text('Fort Kochi breakwater'), findsWidgets);
    // Back to the phone's position.
    await tester.tap(find.byKey(const Key('planChangePlace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planPlaceHere')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planPlacePill')), findsNothing);
  });

  testWidgets('a danger notice outranks the outlook', (tester) async {
    await pumpPlanner(
      tester,
      notices: const [
        Advisory(
          id: 'a1',
          severity: 'danger',
          title: 'High waves',
          regionName: 'Kerala coast',
        ),
      ],
    );
    expect(find.byKey(const Key('planWarning')), findsOneWidget);
    final day = find.byKey(const Key('planDay-2026-12-11'));
    await tester.ensureVisible(day);
    await tester.pumpAndSettle();
    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planWarning')), findsOneWidget);
  });

  testWidgets('compare days picks a day', (tester) async {
    await pumpPlanner(tester);
    await tester.ensureVisible(find.byKey(const Key('planCompare')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planCompare')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planCompareSheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('compare-2026-12-10')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planCompareSheet')), findsNothing);
    expect(find.text('Thu, Dec 10, 2026'), findsWidgets);
  });

  testWidgets('day details show the hours and the source', (tester) async {
    await pumpPlanner(tester);
    await tester.tap(find.byKey(const Key('planDay-2026-12-09')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('planDetails')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planDetails')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planDayScreen')), findsOneWidget);
    expect(find.text('Hour by hour'), findsOneWidget);
    expect(find.textContaining('Open-Meteo'), findsWidgets);
    expect(find.byKey(const Key('planTideChart')), findsNothing);
  });

  testWidgets('offline: moon windows still show, no invented forecast', (
    tester,
  ) async {
    await pumpKoooi(tester);
    expect(find.byKey(const Key('planOffline')), findsOneWidget);
    expect(find.byKey(const Key('planWindows')), findsOneWidget);
    expect(find.byKey(const Key('planBadgeLive')), findsNothing);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('planner fits in $locale at large text on a 320 dp phone', (
      tester,
    ) async {
      // Overflow reports that come from the planner itself. Older live
      // widgets lower on the screen are checked in their own tests.
      final planner = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        final text = details.toString();
        if (text.contains('planner_widgets.dart') ||
            text.contains('today_screen.dart')) {
          planner.add(text);
        }
      };
      addTearDown(() => FlutterError.onError = previous);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPlanner(tester, locale: locale);
      tester.view.physicalSize = const Size(320 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpAndSettle();
      final day = find.byKey(const Key('planDay-2026-12-08'));
      await tester.ensureVisible(day);
      await tester.pumpAndSettle();
      await tester.tap(day);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('planDetails')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('planDetails')));
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(planner, isEmpty);
    });
  }
}
