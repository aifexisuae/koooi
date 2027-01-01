import 'dart:math' as math;
import 'dart:async';

import 'package:koooi/data/device_location.dart';
import 'package:koooi/data/home_place.dart';
import 'package:koooi/data/place_namer.dart';
import 'package:koooi/data/nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/core/astronomy.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/features/conditions/conditions_panel.dart';
import 'package:koooi/features/conditions/sky_card.dart';
import 'package:koooi/l10n/generated/app_localizations.dart';
import 'package:koooi/features/map/tile_map_view.dart';
import 'package:koooi/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeConditionsApi implements ConditionsApi {
  FakeConditionsApi(this.flags, {this.notices = const [], this.payload});
  final Set<String> flags;

  /// The forecast to return; [sample] when null.
  final Map<String, dynamic>? payload;
  final List<Advisory> notices;
  final asked = <(double, double)>[];

  @override
  Future<Set<String>> enabledFlags() async => flags;

  @override
  Future<LiveConditions?> conditions(double lat, double lng) async {
    asked.add((lat, lng));
    return LiveConditions.fromJson(payload ?? sample);
  }

  @override
  Future<List<Advisory>> advisories(String locale, {String? regionCode}) async {
    noticesAskedFor.add(regionCode);
    return notices;
  }

  final noticesAskedFor = <String?>[];

  final located = <(double, double, String)>[];

  @override
  Future<LocatedDistrict?> locateDistrict(
    double lat,
    double lng,
    String locale,
  ) async {
    located.add((lat, lng, locale));
    return lat > 8 && lat < 13
        ? const LocatedDistrict(code: 'IN-KL-EKM', name: 'Ernakulam')
        : null;
  }

  final saved = <(String, String)>[];
  final deleted = <String>[];

  @override
  Future<void> saveSpot({
    required String clientUuid,
    required String label,
    required double lat,
    required double lng,
    required String waterType,
  }) async => saved.add((label, waterType));

  @override
  Future<void> deleteSpot(String id) async => deleted.add(id);

  @override
  Future<List<PublicPlace>> publicPlaces(String locale) async => [
    PublicPlace.fromJson({
      'id': 'p1',
      'slug': 'fort-kochi',
      'name': locale == 'ml'
          ? 'ഫോർട്ട് കൊച്ചി പുലിമുട്ട്'
          : 'Fort Kochi breakwater',
      'access_note': 'Public, busy at weekends',
      'water_type': 'sea',
      'access_status': 'open',
      'lat': 9.97,
      'lng': 76.24,
      'district_code': 'IN-KL-EKM',
      'district_name': 'Ernakulam',
    }),
    PublicPlace.fromJson({
      'id': 'p2',
      'slug': 'neyyar',
      'name': 'Neyyar reservoir',
      'water_type': 'reservoir',
      'access_status': 'permit',
      'lat': 8.53,
      'lng': 77.15,
      'district_name': 'Thiruvananthapuram',
    }),
  ];
}

class FakePlaceNamer implements PlaceNamer {
  FakePlaceNamer(this.name);
  final String? name;
  final asked = <(double, double, String)>[];

  @override
  Future<String?> nameAt(double lat, double lng, String language) async {
    asked.add((lat, lng, language));
    return name;
  }

  @override
  Future<HomePlace?> townAt(double lat, double lng, String language) async =>
      null;
}

class FakeDeviceLocation implements DeviceLocation {
  FakeDeviceLocation({this.at, this.problem});
  DevicePosition? at;
  LocationProblem? problem;
  var reads = 0;
  var settingsOpened = 0;

  @override
  Future<DevicePosition> current() async {
    reads++;
    if (at != null) return at!;
    throw LocationException(problem ?? LocationProblem.unavailable);
  }

  @override
  Future<DevicePosition?> currentIfAllowed() async => at;

  @override
  Future<void> openSettings() async => settingsOpened++;

  /// Live fixes for the map; tests add to it.
  final fixes = StreamController<NavFix>.broadcast();
  var backgroundRequested = false;

  @override
  Stream<NavFix> watch({
    bool background = false,
    String backgroundNotice = '',
  }) {
    backgroundRequested = background;
    return fixes.stream;
  }
}

const sample = {
  'source': 'open-meteo',
  'attribution': 'Weather data by Open-Meteo.com (CC BY 4.0)',
  'fetched_at': '2026-12-07T00:45:00Z',
  'current': {
    'temp_c': 29.4,
    'wind_kmh': 12.0,
    'wind_dir_deg': 250,
    'precip_mm': 0,
    'weather_code': 2,
  },
  'daily': [
    {
      'date': '2026-12-07',
      'sunrise': '2026-12-07T06:31',
      'sunset': '2026-12-07T18:02',
      'rain_chance_pct': 40,
      'temp_max_c': 31.6,
      'temp_min_c': 24.0,
      'wind_max_kmh': 14.7,
      'wind_dir_deg': 252,
      'weather_code': 2,
    },
    {
      'date': '2026-12-08',
      'sunrise': '2026-12-08T06:31',
      'sunset': '2026-12-08T18:03',
      'rain_chance_pct': 70,
      'temp_max_c': 30.2,
      'temp_min_c': 23.8,
      'wind_max_kmh': 18.0,
      'wind_dir_deg': 260,
      'weather_code': 63,
    },
  ],
  'tide_curve': [
    {'time': '2026-12-07T00:00', 'height_m': 0.1},
    {'time': '2026-12-07T03:00', 'height_m': 0.41},
    {'time': '2026-12-07T06:00', 'height_m': 0.0},
    {'time': '2026-12-07T09:00', 'height_m': -0.38},
    {'time': '2026-12-07T12:00', 'height_m': 0.0},
    {'time': '2026-12-07T15:00', 'height_m': 0.36},
  ],
  'marine': {'wave_m': 1.2, 'wave_period_s': 7.5, 'sea_temp_c': 28.1},
  'tides': [
    {'time': '2026-12-07T03:00', 'kind': 'high', 'height_m': 0.41},
    {'time': '2026-12-07T09:00', 'kind': 'low', 'height_m': -0.38},
    {'time': '2026-12-07T15:00', 'kind': 'high', 'height_m': 0.36},
  ],
};

/// [sample] stretched to 16 days with hourly readings and swell, the way
/// get-conditions returns it now. The wave model ends after 9 days.
Map<String, dynamic> sixteenDays() {
  final start = DateTime(2026, 12, 7);
  String d(DateTime t) => t.toIso8601String().substring(0, 10);
  String h(DateTime t) => t.toIso8601String().substring(0, 16);
  return {
    ...sample,
    'marine': {
      ...sample['marine']! as Map,
      'wave_direction_deg': 300,
      'swell_wave_height_m': 0.8,
      'swell_wave_period_s': 9.2,
      'swell_wave_direction_deg': 315,
    },
    'daily': [
      for (var i = 0; i < 16; i++)
        {
          'date': d(start.add(Duration(days: i))),
          'sunrise': '${d(start.add(Duration(days: i)))}T06:31',
          'sunset': '${d(start.add(Duration(days: i)))}T18:02',
          'rain_chance_pct': 10,
          'temp_max_c': 31.0,
          'temp_min_c': 24.0,
          'wind_max_kmh': 15.0,
          'wind_dir_deg': 250,
          'weather_code': 1,
          'wave_height_max_m': i < 9 ? 1.4 : null,
          'swell_wave_height_max_m': i < 9 ? 0.9 + i / 10 : null,
          'swell_wave_period_max_s': i < 9 ? 10.0 : null,
          'swell_wave_direction_deg': i < 9 ? 315 : null,
        },
    ],
    'hourly': [
      for (var i = 0; i < 16 * 24; i++)
        {
          'time': h(start.add(Duration(hours: i))),
          'temp_c': 27.0,
          'wind_kmh': 12.0,
          'wind_dir_deg': 250,
          'rain_chance_pct': 30,
          'weather_code': 2,
          'wave_height_m': i < 9 * 24 ? 1.2 : null,
          'swell_wave_height_m': i < 9 * 24 ? 0.8 : null,
          'swell_wave_period_s': i < 9 * 24 ? 9.0 : null,
          'swell_wave_direction_deg': i < 9 * 24 ? 315 : null,
        },
    ],
  };
}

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
    final readings = find.byKey(const Key('hourReadings'));
    for (final v in ['29 °C', '3.9 ft', '1.2 m', '12 km/h']) {
      expect(
        find.descendant(of: readings, matching: find.text(v)),
        findsOneWidget,
      );
    }
    // In the planner outlook and the live block.
    expect(find.textContaining('Open-Meteo'), findsNWidgets(2));
    // Falling at the fixed 06:30 clock, towards the 9:00 low.
    expect(find.text('Falling tide'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('tideNext'))).data,
      allOf(contains('Low tide'), contains('9:00'), contains('-0.38')),
    );
    expect(find.textContaining('not an official tide table'), findsNWidgets(2));
    // Guests get the default point; never a device position.
    expect(on.asked.single, (9.93, 76.26));
  });

  testWidgets('Today uses the phone position for district and forecast', (
    tester,
  ) async {
    final api = FakeConditionsApi({'conditions.open_meteo'});
    final gps = FakeDeviceLocation(at: (lat: 10.0, lng: 76.3));
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(api),
        deviceLocationProvider.overrideWithValue(gps),
      ],
    );
    expect(find.text('Near Ernakulam'), findsNWidgets(2));
    expect(api.asked.last, (10.0, 76.3));
    expect(api.located.single.$3, 'en');
    expect(find.byKey(const Key('liveUpdated')), findsOneWidget);
    // Live data replaces the sample weather and tide cards.
    expect(find.text('Weather'), findsNothing);
    expect(find.text('Tides'), findsNothing);

    // Pull to refresh reads the position and forecast again.
    final before = api.asked.length;
    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(gps.reads, greaterThan(1));
    expect(api.asked.length, greaterThan(before));
  });

  testWidgets('Today names the place the forecast is for', (tester) async {
    final namer = FakePlaceNamer('Al Bateen, Abu Dhabi');
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}),
        ),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(at: (lat: 24.45678, lng: 54.34567)),
        ),
        placeNamerProvider.overrideWithValue(namer),
      ],
    );
    expect(find.text('Al Bateen, Abu Dhabi'), findsNWidgets(2));
    expect(find.text('Forecast for Al Bateen, Abu Dhabi'), findsOneWidget);
    // Only the rough position is looked up.
    expect(namer.asked.toSet(), {(24.46, 54.35, 'en')});
  });

  testWidgets('A place without a name shows its rough position', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}),
        ),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(at: (lat: 51.52, lng: -0.12)),
        ),
      ],
    );
    // The pill at the top and the day card.
    expect(find.text('Near \u206651.5°, -0.1°\u2069'), findsNWidgets(2));
    expect(find.text('Forecast near \u206651.5°, -0.1°\u2069'), findsOneWidget);
  });

  test('Place names skip blanks and repeats', () {
    expect(placeNameFrom(['', 'Abu Dhabi', 'Abu Dhabi']), 'Abu Dhabi');
    expect(
      placeNameFrom(['Al Bateen', 'Abu Dhabi', 'Abu Dhabi Emirate']),
      'Al Bateen, Abu Dhabi',
    );
    expect(placeNameFrom(['', null, ' ']), isNull);
    expect(placeNameFrom(['Sector', 'Dubai', 'Dubai']), 'Dubai');
    expect(placeNameFrom(['9 القطاع', 'دبي']), 'دبي');
    expect(placeNameFrom(['Sector 21', 'Noida']), 'Sector 21, Noida');
  });

  testWidgets('Coming back to the app notices a new place straight away', (
    tester,
  ) async {
    final api = FakeConditionsApi({'conditions.open_meteo'});
    // Location off at first.
    final gps = FakeDeviceLocation(problem: LocationProblem.deniedForever);
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(api),
        deviceLocationProvider.overrideWithValue(gps),
      ],
    );
    Future<void> reopen() async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
    }

    // Still off: nothing is asked again, so no permission dialog loop.
    final reads = gps.reads;
    await reopen();
    expect(gps.reads, reads);

    // Allowed in Settings.
    gps
      ..problem = null
      ..at = (lat: 9.97, lng: 76.24);
    await reopen();
    expect(find.byKey(const Key('locationOff')), findsNothing);
    expect(api.asked.last, (9.97, 76.24));

    // A few steps away: no new forecast.
    final asked = api.asked.length;
    gps.at = (lat: 9.971, lng: 76.24);
    await reopen();
    expect(api.asked, hasLength(asked));

    // Another city.
    gps.at = (lat: 25.08, lng: 55.135);
    await reopen();
    expect(api.asked.last, (25.08, 55.135));
  });

  test('a phone time is read on the place clock', () {
    const uae = Duration(hours: 4);
    const india = Duration(hours: 5, minutes: 30);
    expect(
      wallClockAt(DateTime(2026, 12, 31, 23), uae, india),
      DateTime(2027, 1, 1, 0, 30),
    );
    expect(
      wallClockAt(DateTime(2027, 1, 1, 1), india, uae),
      DateTime(2026, 12, 31, 23, 30),
    );
    expect(
      LiveConditions.fromJson({...sample, 'utc_offset_seconds': 14400})
          .stamped(DateTime(2026))
          .sourceTime,
      DateTime(2026, 12, 7, 4, 45),
    );
  });

  testWidgets('a phone on UAE time shows Kochi on Kochi time throughout', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      utcOffset: const Duration(hours: 4),
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi(
            {'conditions.open_meteo'},
            payload: {...sample, 'utc_offset_seconds': 19800},
          ),
        ),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(at: (lat: 9.97, lng: 76.24)),
        ),
      ],
    );
    // 6:30 in the UAE is 8:00 in Kochi.
    expect(
      tester.widget<Text>(find.byKey(const Key('tideWhen'))).data,
      contains('8:00'),
    );
    final card = tester.widget<SkyCard>(find.byType(SkyCard));
    expect(card.utcOffset, const Duration(hours: 5, minutes: 30));
    expect(card.now, DateTime(2026, 12, 7, 8));
    // The worked-out sunrise agrees with the provider's 06:31.
    final rise = skyDay(
      card.now,
      card.lat,
      card.lng,
      utcOffset: card.utcOffset,
    ).sunrise!;
    expect(
      rise.difference(DateTime(2026, 12, 7, 6, 31)).inMinutes.abs(),
      lessThan(8),
    );
  });

  test('the moon of a day is the same whatever zone the phone is in', () {
    // 9 PM on 1 January in New York.
    expect(
      moonMomentOf(DateTime(2027), const Duration(hours: -5)),
      DateTime.utc(2027, 1, 2, 2),
    );
  });

  testWidgets('a little under zero is not written as -0', (tester) async {
    late Fmt fmt;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            fmt = Fmt(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(fmt.number(-0.4, decimals: 0), '0');
    expect(fmt.number(-0.04), '0.0');
    expect(fmt.number(-0.6, decimals: 0), '-1');
    expect(fmt.number(-1.12, decimals: 2), '-1.12');
  });

  testWidgets('the moon card names the phase the day list gives', (
    tester,
  ) async {
    const india = Duration(hours: 5, minutes: 30);
    // The first day on which the phase name changes before 9 PM.
    final start = Iterable<DateTime>.generate(
      30,
      (i) => DateTime(2027, 1, 1 + i, 0, 30),
    ).firstWhere((d) => moonPhaseAt(d) != moonPhaseAt(moonMomentOf(d, india)));
    await pumpKoooi(tester, now: start);
    final l = AppLocalizations.of(tester.element(find.byType(SkyCard)));
    expect(
      find.descendant(
        of: find.byType(SkyCard),
        matching: find.textContaining(
          l.moon(moonPhaseAt(moonMomentOf(start, india))),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('The time on Today moves on', (tester) async {
    var clock = DateTime(2026, 12, 7, 6, 30);
    await pumpKoooi(tester, clock: () => clock);
    String when() =>
        tester.widget<Text>(find.byKey(const Key('tideWhen'))).data!;
    expect(when(), contains('6:30'));
    clock = DateTime(2026, 12, 7, 8, 15);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(when(), contains('8:15'));
  });

  testWidgets('Today offers settings when location is blocked', (tester) async {
    final gps = FakeDeviceLocation(problem: LocationProblem.deniedForever);
    final api = FakeConditionsApi({'conditions.open_meteo'});
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(api),
        deviceLocationProvider.overrideWithValue(gps),
      ],
    );
    await tester.tap(find.byKey(const Key('locationOff')));
    await tester.pumpAndSettle();
    expect(gps.settingsOpened, 1);
    // The forecast falls back to the default point.
    expect(api.asked.last, (9.93, 76.26));
  });

  test('the fallback place follows the phone time zone', () {
    expect(fallbackPointFor(const Duration(hours: 4)), dubaiPoint);
    expect(fallbackPointFor(const Duration(hours: 5, minutes: 30)), kochiPoint);
    expect(fallbackPointFor(Duration.zero), kochiPoint);
  });

  testWidgets('a phone in the UAE without location gets a Dubai forecast', (
    tester,
  ) async {
    final api = FakeConditionsApi({'conditions.open_meteo'});
    await pumpKoooi(
      tester,
      utcOffset: const Duration(hours: 4),
      overrides: [
        conditionsApiProvider.overrideWithValue(api),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(problem: LocationProblem.deniedForever),
        ),
      ],
    );
    expect(api.asked.last, (25.20, 55.27));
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

  testWidgets('notices and official warnings follow the phone', (tester) async {
    Future<FakeConditionsApi> at(DevicePosition? here) async {
      final api = FakeConditionsApi(
        {'conditions.open_meteo'},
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
      await tester.pumpWidget(const SizedBox());
      await pumpKoooi(
        tester,
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(api),
          deviceLocationProvider.overrideWithValue(
            here == null
                ? const NoDeviceLocation()
                : FakeDeviceLocation(at: here),
          ),
        ],
      );
      return api;
    }

    final notice = find.byKey(const Key('advisory-a1'));
    final warning = find.byKey(const Key('planWarning'));

    // Ernakulam: the server picks the notices for the district.
    var api = await at((lat: 9.95, lng: 76.27));
    expect(api.noticesAskedFor.last, 'IN-KL-EKM');
    expect(notice, findsOneWidget);
    expect(find.textContaining('(INCOIS)'), findsOneWidget);

    // Dubai: no Kerala notice, and the UAE's own warnings.
    await at((lat: 25.2, lng: 55.27));
    expect(notice, findsNothing);
    expect(warning, findsNothing);
    expect(find.textContaining('(NCM)'), findsOneWidget);

    // Off India outside any district: still shown.
    await at((lat: 14, lng: 72));
    expect(notice, findsOneWidget);

    // Unknown position: every notice shows, and no district is claimed.
    api = await at(null);
    expect(api.noticesAskedFor.last, isNull);
    expect(notice, findsOneWidget);
    expect(find.byKey(const Key('locationNotFound')), findsOneWidget);
    expect(find.textContaining('Kottayam'), findsNothing);
  });

  test('official warnings elsewhere come from the WMO', () {
    expect(officialWarningsAt(51.5, 0).name, 'WMO');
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

  testWidgets('Map shows the phone position with a locate button', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      route: '/map',
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'map.osm_tiles'}),
        ),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(at: (lat: 9.95, lng: 76.27)),
        ),
      ],
    );
    expect(find.byKey(const Key('myPosition')), findsOneWidget);
    await tester.tap(find.byKey(const Key('locateMe')));
    await tester.pump();
  });

  testWidgets('real builds show only live data on Today and the map', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [
        prototypeModeProvider.overrideWithValue(false),
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'map.osm_tiles'}),
        ),
      ],
    );
    // No sample advisory, weather, tides or sample spots.
    expect(find.text('Weather'), findsNothing);
    expect(find.text('Tides'), findsNothing);
    expect(find.text('Your spots'), findsNothing);
    await tester.tap(find.byIcon(Icons.map_outlined).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('realMap')), findsOneWidget);
    expect(find.byKey(const Key('mapSearch')), findsNothing);
  });

  test('parses the forecast days, tide curve and data time', () {
    final c = LiveConditions.fromJson(sample);
    expect(c.days, hasLength(2));
    expect(c.days[1].weatherCode, 63);
    expect(c.days.first.tempMaxC, 31.6);
    expect(c.windDirDeg, 250);
    expect(c.wavePeriodS, 7.5);
    expect(c.tideCurve, hasLength(6));
    expect(c.sourceTime, isNotNull);
    // An older cached payload without the new fields still reads.
    final old = LiveConditions.fromJson(
      {...sample}
        ..removeWhere((k, _) => k == 'tide_curve' || k == 'fetched_at'),
    );
    expect(old.tideCurve, isEmpty);
    expect(old.sourceTime, isNull);
  });

  testWidgets('Today shows the forecast, tide scene and official link', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}),
        ),
      ],
    );
    expect(find.byKey(const Key('forecastStrip')), findsOneWidget);
    expect(find.text('32°'), findsWidgets);
    expect(find.text('24°'), findsWidgets);
    expect(find.byKey(const Key('tideScene')), findsOneWidget);
    // The planner outlook's wind and the live wind tile.
    expect(find.byKey(const Key('windArrow')), findsWidgets);
    expect(find.byKey(const Key('dataTime')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('officialAdvisories')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('INCOIS'), findsOneWidget);
  });

  testWidgets('Today moon card gives rise and set times for the place', (
    tester,
  ) async {
    await pumpKoooi(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('skyCard')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Moonrise'), findsWidgets);
    expect(find.textContaining('Moon overhead'), findsWidgets);
  });

  testWidgets('real map shows public places and opens their page', (
    tester,
  ) async {
    final api = FakeConditionsApi({'map.osm_tiles', 'conditions.open_meteo'});
    await pumpKoooi(
      tester,
      route: '/map',
      overrides: [
        prototypeModeProvider.overrideWithValue(false),
        conditionsApiProvider.overrideWithValue(api),
      ],
    );
    expect(find.byKey(const Key('tilePin-place-fort-kochi')), findsOneWidget);
    expect(find.byKey(const Key('tilePin-place-neyyar')), findsOneWidget);

    // Water filter.
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Sea'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Sea'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tilePin-place-neyyar')), findsNothing);
    expect(find.byKey(const Key('tilePin-place-fort-kochi')), findsOneWidget);
    // Tapping the chip again clears the filter.
    await tester.tap(find.widgetWithText(FilterChip, 'Sea'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tilePin-place-neyyar')), findsOneWidget);

    // Search.
    await tester.enterText(find.byKey(const Key('liveMapSearch')), 'ernak');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tilePin-place-neyyar')), findsNothing);

    await tester.tap(find.byKey(const Key('tilePin-place-fort-kochi')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pinCard-place-fort-kochi')), findsOneWidget);
    await tester.tap(find.text('Open place'));
    await tester.pumpAndSettle();
    expect(find.text('Public, busy at weekends'), findsOneWidget);
    expect(find.byKey(const Key('conditionsHere')), findsOneWidget);
    expect(find.byKey(const Key('placeDirections')), findsOneWidget);
    // The forecast is asked for the place, not the phone.
    expect(api.asked.last, (9.97, 76.24));
  });

  testWidgets('saving a public place needs sign-in', (tester) async {
    final api = FakeConditionsApi({'map.osm_tiles'});
    await pumpKoooi(
      tester,
      route: '/place/fort-kochi',
      overrides: [conditionsApiProvider.overrideWithValue(api)],
    );
    await tester.tap(find.byKey(const Key('placeSave')));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to save your own spots.'), findsOneWidget);
    expect(api.saved, isEmpty);
    // Without the forecast flag the page says so instead of guessing.
    expect(
      find.text('Live conditions are not available right now.'),
      findsOneWidget,
    );
  });

  testWidgets('place page stays readable in Malayalam and Arabic', (
    tester,
  ) async {
    for (final locale in ['ml', 'ar', 'hi']) {
      await pumpKoooi(
        tester,
        locale: locale,
        route: '/place/fort-kochi',
        overrides: [
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'conditions.open_meteo'}),
          ),
        ],
      );
      expect(find.byKey(const Key('tideChart')), findsOneWidget);
      final chart = tester.element(find.byKey(const Key('tideChart')));
      expect(Directionality.of(chart), TextDirection.ltr);
      expect(tester.takeException(), isNull);
    }
  });

  test('parses 16 days, hourly readings and swell', () {
    final c = LiveConditions.fromJson(sixteenDays());
    expect(c.days, hasLength(16));
    expect(c.hours, hasLength(384));
    expect(c.swellM, 0.8);
    expect(c.swellPeriodS, 9.2);
    expect(c.swellDirDeg, 315);
    expect(c.waveDirDeg, 300);
    expect(c.days[2].swellMaxM, closeTo(1.1, 0.001));
    expect(c.days[12].swellMaxM, isNull);
    expect(c.hours.first.swellDirDeg, 315);
    // From the hour that holds now, to the end of the window.
    final from = c.hoursFrom(DateTime(2026, 12, 7, 6, 30));
    expect(from.first.at, DateTime(2026, 12, 7, 6));
    expect(from, hasLength(384 - 6));
    // Payloads cached before swell and hours still read.
    final old = LiveConditions.fromJson(sample);
    expect(old.hours, isEmpty);
    expect(old.swellM, isNull);
    expect(old.days.first.swellMaxM, isNull);
  });

  testWidgets('Today scrolls 16 days, every hour and the swell', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}, payload: sixteenDays()),
        ),
      ],
    );
    final scroll = find.byType(Scrollable).first;

    // The hours of the day on one clock.
    await tester.scrollUntilVisible(
      find.byKey(const Key('hourTimeline')),
      200,
      scrollable: scroll,
    );

    // Swell below the timeline.
    await tester.scrollUntilVisible(
      find.byKey(const Key('swellPanel')),
      200,
      scrollable: scroll,
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('swellHeight'))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('hourTimeline'))).dy),
    );
    // The full wave height leads (what a boat feels); swell is its part.
    expect(find.textContaining('1.2 m · 3.9\u00a0ft'), findsOneWidget);
    expect(find.textContaining('Swell height'), findsOneWidget);
    expect(find.text('9 s'), findsOneWidget);
    expect(find.byKey(const Key('swellArrow')), findsOneWidget);
    expect(find.text('NW'), findsWidgets);

    // All 16 days, each with its highest waves.
    await tester.scrollUntilVisible(
      find.byKey(const Key('forecastDay-0')),
      200,
      scrollable: scroll,
    );
    // Three days show at a time; the rest scroll inside the list.
    final list = find.byKey(const Key('forecastList'));
    await tester.ensureVisible(list);
    await tester.pumpAndSettle();
    expect(tester.getSize(list).height, 3 * 76.0);
    final days = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position;
    Future<void> showDay(int i) async {
      days.jumpTo(math.min(i * 76.0, days.maxScrollExtent));
      await tester.pumpAndSettle();
      final top = tester.getTopLeft(list).dy;
      final dayTop = tester.getTopLeft(find.byKey(Key('forecastDay-$i'))).dy;
      expect(dayTop, inInclusiveRange(top, top + 2 * 76.0));
    }

    // Day 9 is the last the wave model reaches; day 13 has none.
    await showDay(8);
    expect(
      find.descendant(
        of: find.byKey(const Key('forecastDay-8')),
        matching: find.text('1.4 m'),
      ),
      findsOneWidget,
    );
    await showDay(12);
    expect(
      find.descendant(
        of: find.byKey(const Key('forecastDay-12')),
        matching: find.text('–'),
      ),
      findsOneWidget,
    );
    await showDay(15);
    await tester.scrollUntilVisible(
      find.byKey(const Key('swellNoData')),
      200,
      scrollable: scroll,
    );
    // Past the wave model the day says so instead of guessing.
    expect(find.byKey(const Key('swellNoData')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swell panel stays readable in Malayalam and Arabic', (
    tester,
  ) async {
    for (final locale in ['ml', 'ar', 'hi']) {
      await pumpKoooi(
        tester,
        locale: locale,
        overrides: [
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({
              'conditions.open_meteo',
            }, payload: sixteenDays()),
          ),
        ],
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('swellPanel')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('hourTimeline')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  test('ranges read the lowest and highest, and old payloads have none', () {
    final c = LiveConditions.fromJson(withRanges());
    expect(c.windSpread, (low: 10.0, high: 21.0));
    expect(c.waveHighM, 2.6);
    expect(c.days.first.waveHighM, 2.8);
    expect(c.hours.first.windHighKmh, 20);
    final old = LiveConditions.fromJson(sixteenDays());
    expect(old.hasSpread, isFalse);
    expect(old.waveHighM, 1.2);
    expect(old.days.first.windHighKmh, 15);
  });

  testWidgets('wind and waves show a range and the sea goes by the highest', (
    tester,
  ) async {
    for (final locale in ['en', 'ml', 'hi', 'ar']) {
      // A small phone, where a range has the least room.
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpKoooi(
        tester,
        locale: locale,
        overrides: [
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'conditions.open_meteo'}, payload: withRanges()),
          ),
        ],
      );
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('swellPanel')),
        200,
        scrollable: scroll,
      );
      expect(
        find.textContaining('1.2–2.6 m · 3.9–8.5\u00a0ft'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('forecastDay-0')),
        200,
        scrollable: scroll,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('forecastDay-0')),
          matching: find.text('1.4–2.8 m'),
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('rangeNote')),
        200,
        scrollable: scroll,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the sea state is the one of the highest forecast', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConditionsPanel(
              c: LiveConditions.fromJson(withRanges()),
              now: DateTime(2026, 12, 7, 6, 30),
            ),
          ),
        ),
      ),
    );
    final l = lookupAppLocalizations(const Locale('en'));
    expect(seaStateKey(1.2), isNot(seaStateKey(2.6)));
    expect(find.textContaining(l.seaState(seaStateKey(2.6))), findsWidgets);
    expect(find.text('10–21 km/h'), findsOneWidget);
  });
}

/// [sixteenDays] with the lowest and highest of several forecasts.
Map<String, dynamic> withRanges() {
  final p = sixteenDays();
  return {
    ...p,
    'current': {
      ...p['current'] as Map,
      'wind_low_kmh': 10.0,
      'wind_high_kmh': 21.0,
    },
    'marine': {...p['marine'] as Map, 'wave_low_m': 1.2, 'wave_high_m': 2.6},
    'daily': [
      for (final d in p['daily'] as List)
        {
          ...d as Map<String, dynamic>,
          'wind_max_low_kmh': 15.0,
          'wind_max_high_kmh': 24.0,
          if (d['wave_height_max_m'] != null) ...{
            'wave_height_max_low_m': 1.4,
            'wave_height_max_high_m': 2.8,
          },
        },
    ],
    'hourly': [
      for (final h in p['hourly'] as List)
        {
          ...h as Map<String, dynamic>,
          'wind_low_kmh': 9.0,
          'wind_high_kmh': 20.0,
          if (h['wave_height_m'] != null) ...{
            'wave_low_m': 1.1,
            'wave_high_m': 2.4,
          },
        },
    ],
  };
}
