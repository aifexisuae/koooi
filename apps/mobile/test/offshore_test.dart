import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/map_tiles.dart';
import 'package:koooi/data/nav.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, FakeDeviceLocation;
import 'test_app.dart';

NavFix fix(
  double lat,
  double lng, {
  double? speed,
  double? course,
  int s = 0,
}) => NavFix(
  lat: lat,
  lng: lng,
  at: DateTime.now().add(Duration(seconds: s)),
  accuracyM: 5,
  speedMs: speed,
  courseDeg: course,
);

void main() {
  group('nav maths', () {
    test('degrees and decimal minutes, as marine radios read them', () {
      expect(formatDm(25.0752, isLat: true), '25° 04.512′ N');
      expect(formatDm(55.13, isLat: false), '055° 07.800′ E');
      expect(formatDm(-8.5, isLat: true), '08° 30.000′ S');
      // 59.99996 minutes rounds up into the next degree.
      expect(formatDm(10.9999999, isLat: true), '11° 00.000′ N');
    });

    test('bearing, distance and compass points', () {
      // Due east along the equator: 1 degree is 60 nm.
      expect(bearingDeg(0, 0, 0, 1), closeTo(90, 0.001));
      expect(distanceM(0, 0, 0, 1) / metresPerNm, closeTo(60.0, 0.1));
      expect(bearingDeg(25, 55, 26, 55), closeTo(0, 0.001));
      expect(compassPoint(0), 'N');
      expect(compassPoint(359), 'N');
      expect(compassPoint(225), 'SW');
      expect(compassPoint(100), 'E');
    });

    test('GPX holds the track and the marks, escaped', () {
      final gpx = buildGpx(
        name: 'Trip <1> & co',
        points: [
          (at: DateTime.utc(2026, 12, 12, 2), lat: 25.1, lng: 55.2, speedMs: 3),
        ],
        waypoints: [(name: 'Reef "A"', lat: 25.2, lng: 55.3)],
      );
      expect(gpx, contains('<trkpt lat="25.1000000" lon="55.2000000">'));
      expect(gpx, contains('<time>2026-12-12T02:00:00.000Z</time>'));
      expect(gpx, contains('Trip &lt;1&gt; &amp; co'));
      expect(gpx, contains('Reef &quot;A&quot;'));
    });

    test('emergency numbers follow the phone position', () {
      expect(emergencyNumbersAt(25.2, 55.3).map((n) => n.number), [
        '999',
        '996',
      ]);
      expect(emergencyNumbersAt(9.9, 76.2).map((n) => n.number), [
        '1554',
        '112',
      ]);
      expect(emergencyNumbersAt(null, null).single.number, '112');
      expect(emergencyNumbersAt(-33.9, 151.2).single.number, '112');
    });
  });

  group('map tiles', () {
    test('labels prefer the app language, then English, then Latin', () {
      final style = {
        'layers': [
          {
            'id': 'label_city',
            'type': 'symbol',
            'layout': {
              'text-field': [
                'case',
                ['has', 'name:nonlatin'],
                [
                  'concat',
                  ['get', 'name:latin'],
                  '\n',
                  ['get', 'name:nonlatin'],
                ],
                [
                  'coalesce',
                  ['get', 'name_en'],
                  ['get', 'name'],
                ],
              ],
            },
          },
          {
            'id': 'shield',
            'type': 'symbol',
            'layout': {
              'text-field': [
                'to-string',
                ['get', 'ref'],
              ],
            },
          },
          {'id': 'water', 'type': 'fill'},
        ],
      };
      final ml = localizeMapLabels(style, 'ml');
      final layers = ml['layers'] as List;
      expect((layers[0] as Map)['layout']['text-field'], [
        'coalesce',
        ['get', 'name:ml'],
        ['get', 'name:en'],
        ['get', 'name_en'],
        ['get', 'name:latin'],
        ['get', 'name'],
      ]);
      // Road numbers and other layers are left alone.
      expect(layers[1], same((style['layers'] as List)[1]));
      expect(layers[2], same((style['layers'] as List)[2]));
      // English doesn't ask for name:en twice.
      final en = localizeMapLabels(style, 'en')['layers'] as List;
      expect(((en[0] as Map)['layout']['text-field'] as List)[1], [
        'get',
        'name:en',
      ]);
      expect(((en[0] as Map)['layout']['text-field'] as List)[2], [
        'get',
        'name_en',
      ]);
    });

    test('tile counts and the 3,000-tile download limit', () {
      // One tile at zoom 0 covers the world.
      expect(
        countTiles(
          south: -80,
          west: -179,
          north: 80,
          east: 179,
          minZoom: 0,
          maxZoom: 0,
        ),
        1,
      );
      // A 40 km fishing ground off Dubai fits to full detail.
      const area = (south: 25.0, west: 54.9, north: 25.35, east: 55.3);
      final z = bestMaxZoom(
        south: area.south,
        west: area.west,
        north: area.north,
        east: area.east,
        minZoom: 8,
      );
      expect(z, OfflineTileStore.maxZoom);
      expect(
        countTiles(
          south: area.south,
          west: area.west,
          north: area.north,
          east: area.east,
          minZoom: 8,
          maxZoom: z!,
        ),
        lessThanOrEqualTo(OfflineTileStore.maxTilesPerDownload),
      );
      // The whole Gulf doesn't fit at zoom 14 and is capped lower.
      final gulf = bestMaxZoom(
        south: 23.5,
        west: 48,
        north: 30,
        east: 57,
        minZoom: 5,
      );
      expect(gulf, isNotNull);
      expect(gulf!, lessThan(OfflineTileStore.maxZoom));
    });

    test(
      'downloads an area, then serves its tiles without the network',
      () async {
        final dir = await Directory.systemTemp.createTemp('koooi-tiles');
        addTearDown(() async {
          if (await dir.exists()) await dir.delete(recursive: true);
        });
        final store = OfflineTileStore(() async => dir);
        final requests = <String>[];
        final net = MockClient((r) async {
          requests.add(r.url.toString());
          expect(r.headers['User-Agent'], mapUserAgent);
          if (r.url.path == '/planet') {
            return http.Response(
              jsonEncode({
                'tiles': ['https://$openFreeMapHost/planet/v1/{z}/{x}/{y}.pbf'],
              }),
              200,
            );
          }
          return http.Response.bytes([1, 2, 3], 200);
        });
        final failed = await store.download(
          client: net,
          south: 25.0,
          west: 55.0,
          north: 25.05,
          east: 55.05,
          minZoom: 10,
          maxZoom: 12,
        );
        expect(failed, 0);
        expect((await store.areas()).single.maxZoom, 12);
        final tileRequests = requests.where((u) => u.endsWith('.pbf')).length;
        expect(tileRequests, greaterThan(0));

        // Offline: the map client answers saved tiles from the phone.
        final offline = MockClient(
          (_) async => throw const SocketException('x'),
        );
        final client = KoooiMapClient(store, offline);
        final t = tilesInArea(
          south: 25.0,
          west: 55.0,
          north: 25.05,
          east: 55.05,
          minZoom: 12,
          maxZoom: 12,
        ).first;
        final res = await client.get(
          Uri.parse(
            'https://$openFreeMapHost/planet/v2/${t.z}/${t.x}/${t.y}.pbf',
          ),
        );
        expect(res.statusCode, 200);
        expect(res.bodyBytes, [1, 2, 3]);
        // And remembers the tile address for when it's offline.
        expect(await store.tileTemplate(offline), contains('/planet/v1/'));

        await store.deleteAll();
        expect(await store.areas(), isEmpty);
      },
    );

    test('the style is served with labels in the asked language', () async {
      final dir = await Directory.systemTemp.createTemp('koooi-style');
      addTearDown(() => dir.delete(recursive: true));
      final net = MockClient((r) async {
        expect(r.url.query, isEmpty);
        return http.Response(
          jsonEncode({
            'layers': [
              {
                'id': 'label_town',
                'type': 'symbol',
                'layout': {
                  'text-field': ['get', 'name'],
                },
              },
            ],
          }),
          200,
        );
      });
      final client = KoooiMapClient(OfflineTileStore(() async => dir), net);
      final res = await client.get(Uri.parse('$openFreeMapStyle?lang=ar'));
      final body = jsonDecode(res.body) as Map;
      expect(jsonEncode(body), contains('name:ar'));
    });
  });

  group('offshore panel', () {
    testWidgets('shows position, speed in knots and course from GPS', (
      tester,
    ) async {
      final gps = FakeDeviceLocation(at: (lat: 25.1, lng: 55.1));
      await pumpKoooi(
        tester,
        route: '/map',
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'map.osm_tiles'}),
          ),
          deviceLocationProvider.overrideWithValue(gps),
        ],
      );
      expect(find.byKey(const Key('offshorePanel')), findsOneWidget);
      // Instruments open with Boating; the action buttons are always there.
      expect(find.byKey(const Key('sosButton')), findsOneWidget);
      expect(find.byKey(const Key('navPosition')), findsNothing);
      await tester.tap(find.byKey(const Key('mapMode-boating')));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for GPS…'), findsOneWidget);

      gps.fixes.add(fix(25.0752, 55.13, speed: 5.144, course: 225));
      await tester.pumpAndSettle();
      expect(find.textContaining('25° 04.512′ N'), findsOneWidget);
      expect(find.text('10.0 kn'), findsOneWidget);
      expect(find.text('225° SW'), findsOneWidget);

      // Tap switches to decimal degrees.
      await tester.tap(find.byKey(const Key('navPosition')));
      await tester.pump();
      expect(find.text('25.07520, 55.13000'), findsOneWidget);
    });

    testWidgets('records a track, marks a spot and lists both', (tester) async {
      final gps = FakeDeviceLocation(at: (lat: 25.1, lng: 55.1));
      final db = await pumpKoooi(
        tester,
        route: '/map',
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'map.osm_tiles'}),
          ),
          deviceLocationProvider.overrideWithValue(gps),
        ],
      );
      gps.fixes.add(fix(25.0, 55.0, speed: 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('trackStart')));
      await tester.pumpAndSettle();
      expect(gps.backgroundRequested, isTrue);
      // Two fixes 1 nm apart; one in between is too close to keep.
      gps.fixes.add(fix(25.0, 55.0, s: 1));
      await tester.pumpAndSettle();
      gps.fixes.add(fix(25.00005, 55.0, s: 2));
      await tester.pumpAndSettle();
      gps.fixes.add(fix(25.0 + 1 / 60, 55.0, s: 30));
      await tester.pumpAndSettle();
      expect(find.text('1.0 nm'), findsOneWidget);

      await tester.tap(find.byKey(const Key('markSpot')));
      await tester.pumpAndSettle();
      expect(find.text('Spot marked on this phone'), findsOneWidget);
      // Let the message clear off the buttons.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('trackStop')));
      await tester.pumpAndSettle();
      expect(gps.backgroundRequested, isFalse);

      final tracks = await db.select(db.tracks).get();
      expect(tracks.single.endedAt, isNotNull);
      expect(tracks.single.distanceM / metresPerNm, closeTo(1.0, 0.01));
      expect(await db.pointsOf(tracks.single.id), hasLength(2));
      expect((await db.select(db.waypoints).get()).single.name, 'Mark 1');

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracksButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('track-${tracks.single.id}')), findsOneWidget);
      expect(find.text('Mark 1'), findsOneWidget);
    });

    testWidgets('SOS sheet shows the position and local numbers', (
      tester,
    ) async {
      final gps = FakeDeviceLocation(at: (lat: 25.1, lng: 55.1));
      final opened = <Uri>[];
      await pumpKoooi(
        tester,
        route: '/map',
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'map.osm_tiles'}),
          ),
          deviceLocationProvider.overrideWithValue(gps),
          linkOpenerProvider.overrideWithValue((u) async => opened.add(u)),
        ],
      );
      gps.fixes.add(fix(25.2, 55.25));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sosButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sosSheet')), findsOneWidget);
      expect(find.text('25.20000, 55.25000'), findsOneWidget);
      expect(find.byKey(const Key('sosCall-999')), findsOneWidget);
      expect(find.textContaining('VHF channel 16'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sosSms')));
      await tester.pump();
      expect(opened.single.scheme, 'sms');
      expect(opened.single.queryParameters['body'], contains('25.20000'));

      await tester.ensureVisible(find.byKey(const Key('sosCall-996')));
      await tester.tap(find.byKey(const Key('sosCall-996')));
      await tester.pump();
      expect(opened.last.toString(), 'tel:996');
    });

    testWidgets('navigate to a pin shows distance and bearing', (tester) async {
      final gps = FakeDeviceLocation(at: (lat: 9.9, lng: 76.2));
      await pumpKoooi(
        tester,
        route: '/map',
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'map.osm_tiles'}),
          ),
          deviceLocationProvider.overrideWithValue(gps),
        ],
      );
      gps.fixes.add(fix(9.9, 76.2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tilePin-place-fort-kochi')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('navigate-place-fort-kochi')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('navTarget')), findsOneWidget);
      expect(find.textContaining('To '), findsOneWidget);
      await tester.tap(find.byTooltip('Stop navigating'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('navTarget')), findsNothing);
    });
  });
}
