import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, sample;
import 'test_app.dart';

/// S14-01 "Best days this week".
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

  testWidgets('Today shows the week and explains a day on tap', (tester) async {
    final api = FakeConditionsApi({
      'conditions.open_meteo',
    }, payload: weekPayload);
    await pumpKoooi(
      tester,
      overrides: [conditionsApiProvider.overrideWithValue(api)],
    );
    expect(find.byKey(const Key('weekForecast')), findsOneWidget);
    expect(find.text('Best days this week'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    expect(find.text('Poor'), findsOneWidget);
    expect(find.byKey(const Key('weekReasons')), findsNothing);

    await tester.tap(find.byKey(const Key('weekDay-2026-12-07')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weekReasons')), findsOneWidget);
    expect(find.text('• Calm swell 0.4 m'), findsOneWidget);
    expect(find.text('• Light wind 12 km/h'), findsOneWidget);
    expect(find.textContaining('Dawn tide turn'), findsOneWidget);
    expect(find.text('• Full moon, 1 day away'), findsOneWidget);

    await tester.tap(find.byKey(const Key('weekDay-2026-12-08')));
    await tester.pumpAndSettle();
    expect(find.text('• Rough swell 2.1 m'), findsOneWidget);
    expect(find.text('• No tide turn at dawn or dusk'), findsOneWidget);
    expect(find.text('• Between moon phases'), findsOneWidget);
  });

  testWidgets('no week row while the forecast is off', (tester) async {
    final api = FakeConditionsApi({}, payload: weekPayload);
    await pumpKoooi(
      tester,
      overrides: [conditionsApiProvider.overrideWithValue(api)],
    );
    expect(find.byKey(const Key('weekForecast')), findsNothing);
  });
}
