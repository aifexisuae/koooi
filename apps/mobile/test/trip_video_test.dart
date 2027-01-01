import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/data/map_tiles.dart';
import 'package:koooi/data/recap_ground.dart';
import 'package:koooi/data/trip_recap.dart';
import 'package:koooi/data/video_encoder.dart';
import 'package:koooi/features/trip/recap_painter.dart';
import 'package:koooi/features/trip/recap_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi;
import 'test_app.dart';

class _FakeEncoder implements VideoEncoder {
  final calls = <String>[];
  final frames = <Uint8List>[];
  int? failAt;

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  }) async {
    calls.add('start ${width}x$height@$fps');
    File(path).writeAsStringSync('half');
  }

  @override
  Future<void> add(Uint8List rgba) async {
    if (frames.length == failAt) throw Exception('disk full');
    frames.add(rgba);
  }

  @override
  Future<void> finish() async => calls.add('finish');
  @override
  Future<void> cancel() async => calls.add('cancel');
}

class _FakeGround implements RecapGroundLoader {
  var online = true;
  double? half;

  @override
  Future<RecapGround> load(GroundFrame frame, double routeHalf) async {
    if (!online) throw Exception('offline');
    half = routeHalf;
    return const RecapGround([], '© map');
  }
}

final _start = DateTime(2026, 12, 27, 5, 10);

/// A 22 km trip out and along; the first point is an old position far away
/// from before the start, as older recordings can have.
Future<int> _seedTrip(LocalDb db, {int points = 120}) async {
  final id = await db.startTrack('Secret reef', _start);
  Future<void> add(DateTime at, double lat, double lng) => db
      .into(db.trackPoints)
      .insert(
        TrackPointsCompanion.insert(trackId: id, at: at, lat: lat, lng: lng),
      );
  await add(_start.subtract(const Duration(hours: 5)), 9.9, 76.2);
  for (var i = 0; i < points; i++) {
    await add(_start.add(Duration(minutes: i)), 25.1 + i / 600, 55.1);
  }
  await db.addTripPhoto(
    TripPhotosCompanion.insert(
      trackId: id,
      path: '/none/a.jpg',
      takenAt: _start.add(const Duration(minutes: 40)),
      lat: const Value(25.16),
      lng: const Value(55.1),
    ),
  );
  await db.finishTrack(id, _start.add(Duration(minutes: points)), 22000);
  return id;
}

List<int> _varint(int v) => [for (; v > 0x7f; v >>= 7) (v & 0x7f) | 0x80, v];
List<int> _field(int n, List<int> body) => [
  ..._varint(n << 3 | 2),
  ..._varint(body.length),
  ...body,
];

void main() {
  test('reads water out of a map tile', () {
    int z(int v) => (v << 1) ^ (v >> 63);
    // A square from (1024, 1024) to (3072, 3072) in a 4096 tile.
    final geometry = [
      1 << 3 | 1, z(1024), z(1024), //
      3 << 3 | 2, z(2048), z(0), z(0), z(2048), z(-2048), z(0), //
      1 << 3 | 7,
    ];
    List<int> layer(String name) => _field(3, [
      ..._field(1, utf8.encode(name)),
      ..._field(2, [
        ..._varint(3 << 3), ..._varint(3), //
        ..._field(4, [for (final g in geometry) ..._varint(g)]),
      ]),
      ..._varint(5 << 3),
      ..._varint(4096),
    ]);
    final shapes = readTileShapes(
      Uint8List.fromList([...layer('place'), ...layer('water')]),
    );
    expect(shapes.keys, [MapShape.water]);
    expect(
      shapes[MapShape.water]!.getBounds(),
      const Rect.fromLTRB(0.25, 0.25, 0.75, 0.75),
    );
  });

  group('satellite ground', () {
    late Directory dir;
    late Uint8List picture;
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('koooi');
      final rec = ui.PictureRecorder();
      Canvas(rec).drawColor(const Color(0xFFCCBB99), BlendMode.src);
      final image = await rec.endRecording().toImage(4, 4);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      picture = data!.buffer.asUint8List();
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<(RecapGround, int)> load({required bool online}) async {
      var asked = 0;
      final client = MockClient((r) async {
        if (r.url.host == openFreeMapHost) {
          return r.url.path == '/planet'
              ? http.Response(
                  '{"tiles":["https://$openFreeMapHost/planet/w/{z}/{x}/{y}.pbf"]}',
                  200,
                )
              : http.Response('', 204);
        }
        asked++;
        return online
            ? http.Response.bytes(picture, 200)
            : http.Response('busy', 429);
      });
      final ground = await SatelliteGroundLoader(
        OfflineTileStore(() async => dir),
        client,
        cacheFolder: () async => dir,
      ).load(GroundFrame(25, 55), 2000);
      for (final l in ground.layers) {
        l.dispose();
      }
      return (ground, asked);
    }

    test('credits the pictures and keeps them on the phone', () async {
      final (first, asked) = await load(online: true);
      expect(first.layers, hasLength(3));
      expect(first.attribution, contains('EOX IT Services GmbH'));
      expect(first.attribution, contains('OpenStreetMap'));
      expect(asked, greaterThan(0));
      expect((await load(online: true)).$2, 0);
    });

    test('uses the drawn map when the pictures are not available', () async {
      final (ground, _) = await load(online: false);
      expect(ground.layers, hasLength(3));
      expect(ground.attribution, openFreeMapAttribution);
    });
  });

  test('ground positions match their square', () {
    final f = GroundFrame(25, 55);
    final s = f.square(1000);
    final corner = f.at(s.north, s.west);
    expect(corner.dx, closeTo(-1000, 1e-3));
    expect(corner.dy, closeTo(1000, 1e-3));
    // One minute of latitude is a nautical mile.
    expect(f.at(25 + 1 / 60, 55).dy, closeTo(1852, 6));
  });

  test('the camera sees ground points where it looks', () {
    final cam = RecapCamera(
      target: const Offset(200, 300),
      distance: 2000,
      heading: 0.7,
      pitch: 0.56,
    );
    const p = Offset(420, 510);
    final back = cam.ground(cam.project(p)!.at);
    expect((back - p).distance, lessThan(1e-3));
  });

  test('every frame draws, and the boat stays in the picture', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Out and back three times, like trolling.
    final route = <RoutePoint>[
      for (var i = 0; i < 600; i++)
        (
          at: _start.add(Duration(minutes: i)),
          lat: 25.1 + ((i % 200) < 100 ? i % 100 : 100 - i % 100) / 500,
          lng: 55.1 + i / 6000,
        ),
    ];
    final scenes = planRecap(
      route: route,
      moments: [
        for (var i = 0; i < 9; i++)
          RecapMoment(
            at: _start.add(Duration(minutes: 60 * i)),
            kind: RecapMomentKind.photo,
            caption: '$i',
          ),
      ],
    );
    final story = RecapStory(
      route: route,
      scenes: scenes,
      lengthS: 30,
      duration: const Duration(hours: 10),
      distanceM: 90000,
      texts: (
        title: 'رحلة صيدي',
        date: '',
        timeLabel: 't',
        distanceLabel: 'd',
        catchesLabel: 'c',
        catches: '0',
        madeWith: 'Koooi',
        attribution: '©',
        clock: (d) => '$d',
        distance: (m) => '$m',
      ),
    );
    final painter = RecapPainter(story);
    for (var i = 0; i <= 300; i++) {
      final t = i / 10;
      final rec = ui.PictureRecorder();
      painter.paint(Canvas(rec), recapSize, t);
      rec.endRecording().dispose();
      final at = painter
          .camera(t)
          .project(story.geo.boat(painter.progress(t)))!
          .at;
      expect((Offset.zero & recapSize).contains(at), isTrue, reason: '$t: $at');
    }
  });

  group('renderVideo', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('koooi'));
    tearDown(() => dir.deleteSync(recursive: true));

    Future<bool> run(_FakeEncoder e, {bool Function()? cancelled}) =>
        renderVideo(
          encoder: e,
          path: '${dir.path}/v.mp4',
          seconds: 1,
          size: const Size(8, 16),
          fps: 10,
          paint: (c, s, t) =>
              c.drawColor(Color.fromRGBO(255, 0, 0, 1), BlendMode.src),
          onProgress: (_) {},
          cancelled: cancelled ?? () => false,
          onScreen: () async {},
        );

    test('writes every frame as RGBA', () async {
      final e = _FakeEncoder();
      expect(await run(e), isTrue);
      expect(e.calls, ['start 8x16@10', 'finish']);
      expect(e.frames, hasLength(10));
      expect(e.frames.first, hasLength(8 * 16 * 4));
      expect(e.frames.first.take(4), [255, 0, 0, 255]);
    });

    test('cancelling removes the unfinished file', () async {
      final e = _FakeEncoder();
      expect(await run(e, cancelled: () => e.frames.length == 3), isFalse);
      expect(e.calls.last, 'cancel');
      expect(dir.listSync(), isEmpty);
    });

    test('a failure is reported and leaves no file', () async {
      final e = _FakeEncoder()..failAt = 2;
      await expectLater(run(e), throwsException);
      expect(e.calls.last, 'cancel');
      expect(dir.listSync(), isEmpty);
    });
  });

  group('create video story', () {
    late int id;
    Future<void> open(
      WidgetTester tester,
      _FakeGround ground, {
      Set<String> flags = const {'trip.tracker', 'trip.video'},
      String path = '',
      int points = 120,
      String locale = 'en',
    }) async {
      await pumpKoooi(
        tester,
        locale: locale,
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(FakeConditionsApi(flags)),
          recapGroundLoaderProvider.overrideWithValue(ground),
        ],
        seed: (db) async => id = await _seedTrip(db, points: points),
        route: '/trip/1$path',
      );
      expect(id, 1);
    }

    testWidgets('is hidden while the flag is off', (tester) async {
      await open(tester, _FakeGround(), flags: {'trip.tracker'});
      expect(find.byKey(const Key('tripShare')), findsOneWidget);
      expect(find.byKey(const Key('tripCreateVideo')), findsNothing);
    });

    testWidgets('opens from the trip summary and plays a preview', (
      tester,
    ) async {
      final ground = _FakeGround();
      await open(tester, ground);
      await tester.ensureVisible(find.byKey(const Key('tripCreateVideo')));
      expect(find.text('Create video story'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tripCreateVideo')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('videoPreview')), findsOneWidget);
      // The old position from before the trip (1,700 km away) is left out.
      expect(ground.half, inInclusiveRange(9000, 12000));

      await tester.tap(find.text('60 s'));
      await tester.pumpAndSettle();
      expect(find.textContaining('room for 9'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('asks for internet when the map is missing, then retries', (
      tester,
    ) async {
      final ground = _FakeGround()..online = false;
      await open(tester, ground, path: '/video');
      expect(find.textContaining('Connect to the internet'), findsOneWidget);
      ground.online = true;
      await tester.tap(find.byKey(const Key('videoRetry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('videoMake')), findsOneWidget);
    });

    testWidgets('a trip that never left the jetty has no video', (
      tester,
    ) async {
      await open(tester, _FakeGround(), path: '/video', points: 2);
      expect(find.textContaining('too short for a video'), findsOneWidget);
    });

    testWidgets('in Arabic', (tester) async {
      await open(tester, _FakeGround(), path: '/video', locale: 'ar');
      expect(find.text('أنشئ الفيديو وشاركه'), findsOneWidget);
    });
  });
}
