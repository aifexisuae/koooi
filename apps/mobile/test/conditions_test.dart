import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/features/map/tile_map_view.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeConditionsApi implements ConditionsApi {
  FakeConditionsApi(this.flags, {this.notices = const []});
  final Set<String> flags;
  final List<Advisory> notices;
  final asked = <(double, double)>[];

  @override
  Future<Set<String>> enabledFlags() async => flags;

  @override
  Future<LiveConditions?> conditions(double lat, double lng) async {
    asked.add((lat, lng));
    return LiveConditions.fromJson(sample);
  }

  @override
  Future<List<Advisory>> advisories(String locale) async => notices;

  @override
  Future<void> saveSpot({
    required String clientUuid,
    required String label,
    required double lat,
    required double lng,
  }) async {}
}

const sample = {
  'source': 'open-meteo',
  'attribution': 'Weather data by Open-Meteo.com (CC BY 4.0)',
  'current': {'temp_c': 29.4, 'wind_kmh': 12.0, 'precip_mm': 0},
  'daily': [
    {
      'date': '2026-12-07',
      'sunrise': '2026-12-07T06:31',
      'sunset': '2026-12-07T18:02',
      'rain_chance_pct': 40,
    },
  ],
  'marine': {'wave_m': 1.2, 'wave_period_s': 7.5, 'sea_temp_c': 28.1},
  'tides': [
    {'time': '2026-12-07T03:00', 'kind': 'high', 'height_m': 0.41},
    {'time': '2026-12-07T09:00', 'kind': 'low', 'height_m': -0.38},
    {'time': '2026-12-07T15:00', 'kind': 'high', 'height_m': 0.36},
  ],
};

void main() {
  test('parses the normalised forecast', () {
    final c = LiveConditions.fromJson(sample);
    expect(c.tempC, 29.4);
    expect(c.waveM, 1.2);
    expect(c.sunrise, '06:31');
    expect(c.rainChancePct, 40);
    final inland = LiveConditions.fromJson({...sample, 'marine': null});
    expect(inland.waveM, isNull);
    final next = c.nextTides(DateTime(2026, 12, 7, 6, 30));
    expect(next.high?.at, DateTime(2026, 12, 7, 15));
    expect(next.low?.heightM, -0.38);
    // Payloads cached before tides existed still parse.
    expect(
      LiveConditions.fromJson({...sample}..remove('tides')).tides,
      isEmpty,
    );
  });

  testWidgets('Today shows live conditions only when the flag is on', (
    tester,
  ) async {
    final off = FakeConditionsApi({});
    await pumpKoooi(
      tester,
      overrides: [conditionsApiProvider.overrideWithValue(off)],
    );
    expect(find.byKey(const Key('liveConditions')), findsNothing);
    expect(off.asked, isEmpty);
  });

  testWidgets('Today live card shows forecast and attribution', (tester) async {
    final on = FakeConditionsApi({'conditions.open_meteo'});
    await pumpKoooi(
      tester,
      overrides: [conditionsApiProvider.overrideWithValue(on)],
    );
    expect(find.byKey(const Key('liveConditions')), findsOneWidget);
    expect(find.text('29 °C'), findsOneWidget);
    expect(find.text('1.2 m'), findsOneWidget);
    expect(find.textContaining('Open-Meteo'), findsOneWidget);
    // Next tides after the fixed 06:30 clock.
    expect(find.text('15:00'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.textContaining('not an official tide table'), findsOneWidget);
    // Guests get the default point; never a device position.
    expect(on.asked.single, (9.93, 76.26));
  });

  testWidgets('Today shows district notices even with the forecast off', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi(
            {},
            notices: const [
              Advisory(
                id: 'a1',
                severity: 'danger',
                title: 'Rough sea',
                regionName: 'Ernakulam',
                body: 'Stay off the breakwater',
              ),
            ],
          ),
        ),
      ],
    );
    expect(find.byKey(const Key('advisory-a1')), findsOneWidget);
    expect(find.text('Notice for Ernakulam'), findsOneWidget);
    expect(find.text('Rough sea'), findsOneWidget);
    expect(find.byKey(const Key('liveConditions')), findsNothing);
  });

  testWidgets('Map uses real tiles only when the flag is on', (tester) async {
    await pumpKoooi(
      tester,
      route: '/map',
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'map.osm_tiles'}),
        ),
      ],
    );
    expect(find.byType(TileMapView), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });
}
