import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/data/nav_providers.dart';
import 'package:koooi/features/map/map_sheet.dart';
import 'package:koooi/ui/scenes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conditions_test.dart' show FakeConditionsApi, FakeDeviceLocation;
import 'offshore_test.dart' show fix;
import 'test_app.dart';

/// The look picked on 31 Dec 2026: Living water and the One map sheet.
void main() {
  Future<FakeDeviceLocation> openMap(
    WidgetTester tester, {
    String locale = 'en',
  }) async {
    final gps = FakeDeviceLocation(at: (lat: 25.1, lng: 55.1));
    await pumpKoooi(
      tester,
      locale: locale,
      route: '/map',
      overrides: [
        prototypeModeProvider.overrideWithValue(false),
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'map.osm_tiles', 'conditions.open_meteo'}),
        ),
        deviceLocationProvider.overrideWithValue(gps),
      ],
    );
    return gps;
  }

  Finder key(String k) => find.byKey(Key(k));

  testWidgets('map presets set the layers and the sheet', (tester) async {
    await openMap(tester);
    final ref = ProviderScope.containerOf(
      tester.element(find.byType(MapSheet)),
    );
    expect(ref.read(mapOverlaysProvider), (depth: false, seamarks: false));

    await tester.tap(key('mapMode-boating'));
    await tester.pumpAndSettle();
    expect(ref.read(mapOverlaysProvider), (depth: true, seamarks: true));
    expect(key('navSpeed'), findsOneWidget);
    // The depth warning is on screen whenever depth is switched on for you.
    expect(find.textContaining('Not for navigation'), findsOneWidget);

    await tester.tap(key('mapMode-weather'));
    await tester.pumpAndSettle();
    expect(ref.read(mapOverlaysProvider), (depth: false, seamarks: false));
    expect(key('mapWeather'), findsOneWidget);
    expect(key('navSpeed'), findsNothing);
  });

  testWidgets('SOS stays when the sheet is down; a trip shows instruments', (
    tester,
  ) async {
    final gps = await openMap(tester);
    await tester.tap(key('mapSheetHandle'));
    await tester.pumpAndSettle();
    expect(key('mapMode-boating'), findsNothing);
    expect(key('sosButton'), findsOneWidget);
    gps.fixes.add(fix(25.0, 55.0, speed: 2));
    await tester.pumpAndSettle();
    await tester.tap(key('trackStart'));
    await tester.pumpAndSettle();
    expect(key('navSpeed'), findsOneWidget);
    expect(key('trackStop'), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('map sheet fits in $locale', (tester) async {
      await openMap(tester, locale: locale);
      for (final m in MapMode.values) {
        await tester.tap(key('mapMode-${m.name}'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('diary shows totals, and a tide picture only when logged', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      route: '/diary',
      seed: (db) => db.addDraft(
        CatchDraftsCompanion.insert(
          speciesId: const Value('pearl-spot'),
          caughtAt: DateTime(2026, 12, 7, 5),
          tideState: const Value('rising'),
          createdAt: DateTime(2026, 12, 7, 5),
        ),
      ),
    );
    expect(key('diaryTotals'), findsOneWidget);
    expect(find.byType(TideGlyph), findsOneWidget);
    expect(find.text('Rising'), findsOneWidget);
  });
}
