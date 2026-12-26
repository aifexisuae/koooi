import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/palette.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/features/today/planner_state.dart';
import 'package:koooi/features/today/tide_scene.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, sample, sixteenDays;
import 'test_app.dart';

final _day = DateTime(2026, 12, 7);

/// [sixteenDays] with a different wind and wave height each hour.
Map<String, dynamic> _hourly() {
  final base = sixteenDays();
  return {
    ...base,
    'hourly': [
      for (final (i, h) in (base['hourly'] as List).indexed)
        {
          ...h as Map<String, dynamic>,
          'wind_kmh': (i % 24).toDouble(),
          'wave_height_m': i % 24 / 10,
        },
    ],
  };
}

Future<void> _pump(
  WidgetTester tester, {
  Map<String, dynamic>? payload,
  String locale = 'en',
  DateTime? now,
}) => pumpKoooi(
  tester,
  locale: locale,
  now: now,
  overrides: [
    conditionsApiProvider.overrideWithValue(
      FakeConditionsApi({'conditions.open_meteo'}, payload: payload),
    ),
  ],
);

/// Taps the picture at [hour] (from midnight today), which must be on screen.
Future<void> _tapHour(WidgetTester tester, double hour) async {
  final r = tester.getRect(find.byKey(const Key('tideScene')));
  final start = _offset(tester) / (r.width / 24);
  await tester.tapAt(Offset(r.left + r.width * (hour - start) / 24, r.top + 9));
  await tester.pumpAndSettle();
}

double _offset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('tideScene')),
        matching: find.byType(Scrollable),
      ),
    )
    .position
    .pixels;

/// [_hourly] with ten days of tides, as get-conditions sends them.
Map<String, dynamic> _tenDays() {
  String at(int h) =>
      _day.add(Duration(hours: h)).toIso8601String().substring(0, 16);
  return {
    ..._hourly(),
    'tide_curve': [
      for (var h = 0; h < 240; h++)
        {'time': at(h), 'height_m': 0.5 * math.cos(h * math.pi / 6)},
    ],
    'tides': [
      for (var h = 6; h < 240; h += 6)
        {
          'time': at(h),
          'kind': h % 12 == 0 ? 'high' : 'low',
          'height_m': h % 12 == 0 ? 0.5 : -0.5,
        },
    ],
  };
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  test('tide levels pass through the model and stop where it stops', () {
    final c = LiveConditions.fromJson(sample);
    expect(tideLevelAt(c, DateTime(2026, 12, 7, 3)), closeTo(0.41, 1e-9));
    expect(tideLevelAt(c, DateTime(2026, 12, 7, 9)), closeTo(-0.38, 1e-9));
    expect(tideLevelAt(c, DateTime(2026, 12, 7, 15, 1)), isNull);
    expect(tideThrough(c, _day).last.$1, 15);
    expect(tideThrough(c, DateTime(2026, 12, 8)), isEmpty);
    expect(tideThrough(null, _day), isEmpty);
  });

  test('white text stays readable on the sky at every hour and theme', () {
    double contrast(Color c) => 1.05 / (c.computeLuminance() + 0.05);
    for (final id in koooiThemeIds) {
      for (var m = 0; m < 24 * 60; m += 10) {
        final (top, low) = tideSky(m / 60, 6.5, 18, KoooiPalette.of(id));
        expect(contrast(top), greaterThanOrEqualTo(4.5), reason: '$id $m');
        expect(contrast(low), greaterThanOrEqualTo(4.5), reason: '$id $m');
      }
    }
  });

  test('feeding bands stay inside the day', () {
    final bands = feedingBands(
      _day,
      DateTime(2026, 12, 7, 12),
      9.93,
      76.26,
      const Duration(hours: 5, minutes: 30),
    );
    expect(bands, isNotEmpty);
    for (final b in bands) {
      expect(b.start, inInclusiveRange(0, 24));
      expect(b.end, inInclusiveRange(b.start, 24));
    }
  });

  testWidgets('sliding to an hour changes the scene and the timeline', (
    tester,
  ) async {
    await _pump(tester, payload: _hourly());
    expect(_text(tester, 'tideWhen'), startsWith('Now, 6:30'));
    // Now shows the current reading, not the hourly one.
    expect(find.text('12 km/h'), findsOneWidget);

    await _tapHour(tester, 13.5);
    expect(_text(tester, 'tideWhen'), startsWith('At 1:'));
    expect(_text(tester, 'timelineWhen'), startsWith('At 1:'));
    expect(_text(tester, 'tideHeadline'), 'Rising tide');
    expect(find.byKey(const Key('tideNoData')), findsNothing);
    final readings = find.byKey(const Key('hourReadings'));
    expect(
      find.descendant(of: readings, matching: find.text('13 km/h')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: readings, matching: find.text('1.3 m')),
      findsOneWidget,
    );

    // Past the last turn, but still on the curve: no "no data" claim.
    await _tapHour(tester, 14.5);
    expect(_text(tester, 'tideHeadline'), contains('tide'));
    expect(find.byKey(const Key('tideNoData')), findsNothing);

    // Past the tide model the headline is the weather, not a guess.
    await _tapHour(tester, 20);
    expect(_text(tester, 'tideHeadline'), 'Partly cloudy');
    expect(find.byKey(const Key('tideNext')), findsNothing);
    expect(_text(tester, 'tideNoData'), 'No tide data');
  });

  test('scroll position and hour undo each other', () {
    for (var h = 0.0; h <= plannerHours; h += 0.25) {
      expect(hourAtSceneStart(sceneStart(h)), closeTo(h, 1e-9));
      expect(h - sceneStart(h), inInclusiveRange(0, 24));
    }
    expect(sceneStart(plannerHours.toDouble()), plannerHours - 24);
  });

  testWidgets('scrolling right goes through a week of tides', (tester) async {
    await _pump(tester, payload: _tenDays());
    final scene = find.byKey(const Key('tideScene'));
    final day = tester.getSize(scene).width;
    for (var i = 1; i <= 7; i++) {
      await tester.timedDrag(
        scene,
        Offset(-day * 0.9, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tideNext')), findsOneWidget);
      expect(_text(tester, 'tideHeadline'), contains('tide'));
    }
    final when = _text(tester, 'tideWhen');
    expect(when, contains('Dec 1'));
    final container = ProviderScope.containerOf(tester.element(scene));
    expect(container.read(plannerDayOffsetProvider), greaterThanOrEqualTo(6));
    // The rest of the page looks at the same hour.
    expect(when, endsWith(_text(tester, 'timelineWhen')));

    await tester.tap(find.byKey(const Key('tideBackToNow')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'tideWhen'), startsWith('Now, 6:30'));
    expect(_offset(tester), closeTo(sceneStart(6.5) * day / 24, 1));
    expect(find.byKey(const Key('tideBackToNow')), findsNothing);
  });

  testWidgets('a tap across midnight picks the next day', (tester) async {
    await _pump(tester, payload: _tenDays());
    await _tapHour(tester, 20);
    await _tapHour(tester, 30);
    expect(_text(tester, 'tideWhen'), contains('Dec 8'));
    expect(_text(tester, 'tideWhen'), contains('At 6:0'));
  });

  testWidgets('dragging the timeline moves the same hour', (tester) async {
    await _pump(tester, payload: _hourly());
    final timeline = find.byKey(const Key('timelineFeeding'));
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();
    await tester.dragFrom(tester.getCenter(timeline), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(_text(tester, 'timelineWhen'), startsWith('At '));
    expect(_text(tester, 'tideWhen'), _text(tester, 'timelineWhen'));
  });

  testWidgets('another day starts again at noon', (tester) async {
    await _pump(tester, payload: _hourly());
    await _tapHour(tester, 20);
    await tester.tap(find.byKey(const Key('planDay-2026-12-09')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'tideWhen'), contains('Dec 9'));
    expect(_text(tester, 'tideWhen'), contains('12:00'));
    expect(_text(tester, 'timelineWhen'), startsWith('At 12:00'));
  });

  testWidgets('screen readers can step through the day', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, payload: _hourly());
    final slider = find.semantics.byLabel('Time of day').first;
    tester.semantics.increase(slider);
    await tester.pumpAndSettle();
    expect(_text(tester, 'tideWhen'), startsWith('At 7:00'));
    handle.dispose();
  });

  testWidgets('no hours from the provider: no timeline', (tester) async {
    await _pump(tester);
    expect(find.byKey(const Key('hourTimeline')), findsNothing);
    expect(find.byKey(const Key('hourReadings')), findsOneWidget);
  });

  for (final locale in ['en', 'ml', 'hi', 'ar']) {
    testWidgets('fits in $locale at large text on a 320 dp phone', (
      tester,
    ) async {
      final mine = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        final text = details.toString();
        if (text.contains('tide_scene.dart') ||
            text.contains('hour_timeline.dart') ||
            text.contains('today_screen.dart')) {
          mine.add(text);
        }
      };
      addTearDown(() => FlutterError.onError = previous);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, payload: _hourly(), locale: locale);
      tester.view.physicalSize = const Size(320 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(mine, isEmpty);
    });
  }
}
