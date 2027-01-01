import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/catch_photos.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/device_location.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/data/nav.dart';
import 'package:koooi/data/nav_providers.dart';
import 'package:koooi/features/trip/trip_screens.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, FakeDeviceLocation;
import 'live_community_test.dart' show FakeCommunityApi;
import 'test_app.dart';

NavFix _fix(double lat, double lng, int s) => NavFix(
  lat: lat,
  lng: lng,
  at: DateTime.now().add(Duration(seconds: s)),
  accuracyM: 5,
);

void main() {
  group('trip tracker', () {
    testWidgets('Today hides the trip button while the flag is off', (
      tester,
    ) async {
      await pumpKoooi(
        tester,
        overrides: [prototypeModeProvider.overrideWithValue(false)],
      );
      expect(find.byKey(const Key('tripStartEntry')), findsNothing);
    });

    testWidgets('Today shows the trip button when trip.tracker is on', (
      tester,
    ) async {
      await pumpKoooi(
        tester,
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'trip.tracker'}),
          ),
        ],
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('tripStartEntry')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Start fishing trip'), findsOneWidget);
    });

    testWidgets('records a trip offline, pins a photo and shows a summary', (
      tester,
    ) async {
      final gps = FakeDeviceLocation(at: (lat: 9.6, lng: 76.4));
      final db = await pumpKoooi(
        tester,
        route: '/trip',
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'trip.tracker'}),
          ),
          deviceLocationProvider.overrideWithValue(gps),
        ],
      );
      expect(find.textContaining('no mobile signal'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('tripName')), 'Vembanad');
      await tester.tap(find.byKey(const Key('tripStart')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tripLive')), findsOneWidget);
      expect(gps.backgroundRequested, isTrue);
      expect(find.text('Waiting for GPS…'), findsOneWidget);

      // Yesterday's position, which iOS sends first, is not part of the trip.
      gps.fixes.add(
        NavFix(
          lat: 9,
          lng: 76,
          at: DateTime.now().subtract(const Duration(hours: 5)),
          accuracyM: 5,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0.0 km'), findsOneWidget);
      expect(await db.select(db.trackPoints).get(), isEmpty);

      // About 1.85 km north (one minute of latitude).
      gps.fixes.add(_fix(9.6, 76.4, 1));
      await tester.pumpAndSettle();
      gps.fixes.add(_fix(9.6 + 1 / 60, 76.4, 40));
      await tester.pumpAndSettle();
      expect(find.text('1.9 km'), findsOneWidget);
      expect(find.textContaining('GPS ±5 m · '), findsOneWidget);

      await tester.tap(find.byKey(const Key('tripAddPhoto')));
      await tester.pumpAndSettle();
      expect(find.text('Photo added and pinned to your route'), findsOneWidget);
      final photos = await db.select(db.tripPhotos).get();
      expect(photos, hasLength(1));
      expect(photos.single.path, testPhotoPath);
      expect(photos.single.lat, closeTo(9.6 + 1 / 60, 1e-9));
      expect(
        tester.widget<Text>(find.byKey(const Key('tripPhotoCount'))).data,
        '1',
      );

      await tester.tap(find.byKey(const Key('tripEnd')));
      await tester.pumpAndSettle();
      expect(find.text('End this trip?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tripEndConfirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tripSummary')), findsOneWidget);
      expect(find.text('Vembanad'), findsOneWidget);
      expect(find.text('1.9 km'), findsOneWidget);
      expect(find.byKey(const Key('tripPhotoStrip')), findsOneWidget);
      final track = (await db.select(db.tracks).get()).single;
      expect(track.endedAt, isNotNull);
      expect(gps.backgroundRequested, isFalse);
    });

    testWidgets('summary counts catches logged during the trip', (
      tester,
    ) async {
      final start = DateTime(2026, 12, 15, 6);
      late int id;
      await pumpKoooi(
        tester,
        overrides: [prototypeModeProvider.overrideWithValue(false)],
        seed: (db) async {
          id = await db.startTrack('Kumbalam', start);
          await db.addTrackPoint(
            TrackPointsCompanion.insert(
              trackId: id,
              at: start,
              lat: 9.9,
              lng: 76.3,
            ),
          );
          await db.finishTrack(id, start.add(const Duration(hours: 3)), 5200);
          for (final at in [
            start.add(const Duration(hours: 1)), // during
            start.subtract(const Duration(hours: 1)), // before
          ]) {
            await db.addDraft(
              CatchDraftsCompanion.insert(
                caughtAt: at,
                createdAt: at,
                speciesName: const Value('Pearl spot'),
              ),
            );
          }
        },
      );
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .push('/trip/$id');
      await tester.pumpAndSettle();
      expect(find.text('3:00'), findsOneWidget);
      expect(find.text('5.2 km'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('tripCatchCount'))).data,
        '1',
      );
      expect(find.text('Pearl spot'), findsOneWidget);
    });

    // A trip records whatever screen is open: Riverpod pauses providers that
    // no visible widget watches, which used to stop it.
    for (final where in ['/log', '/community', '/shops', '/map', '/settings']) {
      testWidgets('keeps recording on $where', (tester) async {
        final gps = FakeDeviceLocation(at: (lat: 25.3, lng: 55));
        final db = await pumpKoooi(
          tester,
          route: '/trip',
          overrides: [
            prototypeModeProvider.overrideWithValue(false),
            conditionsApiProvider.overrideWithValue(
              FakeConditionsApi({'trip.tracker'}),
            ),
            deviceLocationProvider.overrideWithValue(gps),
          ],
        );
        await tester.tap(find.byKey(const Key('tripStart')));
        await tester.pumpAndSettle();
        final router = GoRouter.of(
          tester.element(find.byType(Navigator).first),
        );
        if (where == '/settings') {
          router.push(where);
        } else {
          router.go(where);
        }
        await tester.pumpAndSettle();
        for (var i = 0; i < 5; i++) {
          gps.fixes.add(_fix(25.3 + i / 60, 55, i));
          await tester.pump(const Duration(seconds: 1));
        }
        expect(await db.select(db.trackPoints).get(), hasLength(5));
        if (where != '/settings') {
          // And there is a way back to it.
          await tester.tap(find.byKey(const Key('tripStrip')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('tripLive')), findsOneWidget);
        }
      });
    }

    Future<LocalDb> cutShort(WidgetTester tester, FakeDeviceLocation gps) =>
        pumpKoooi(
          tester,
          overrides: [
            prototypeModeProvider.overrideWithValue(false),
            conditionsApiProvider.overrideWithValue(
              FakeConditionsApi({'trip.tracker'}),
            ),
            deviceLocationProvider.overrideWithValue(gps),
          ],
          seed: (db) async {
            final start = DateTime(2026, 12, 15, 6);
            final id = await db.startTrack('Offshore', start);
            for (var i = 0; i < 3; i++) {
              await db.addTrackPoint(
                TrackPointsCompanion.insert(
                  trackId: id,
                  at: start.add(Duration(minutes: 30 * i)),
                  lat: 25.3 + i / 60,
                  lng: 55,
                ),
              );
            }
          },
        );

    Future<void> openLast(WidgetTester tester) async {
      final tile = find.byKey(const Key('lastTrip'));
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }

    testWidgets('a trip cut short is offered on Plan and can be saved', (
      tester,
    ) async {
      final gps = FakeDeviceLocation(at: (lat: 25.3, lng: 55));
      final db = await cutShort(tester, gps);
      await openLast(tester);
      expect(find.byKey(const Key('tripInterrupted')), findsOneWidget);
      // Ends at the last point, not now.
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('3.7 km'), findsOneWidget);
      expect(find.byKey(const Key('tripShare')), findsNothing);

      await tester.tap(find.byKey(const Key('tripFinish')));
      await tester.pumpAndSettle();
      final t = (await db.select(db.tracks).get()).single;
      expect(t.endedAt, DateTime(2026, 12, 15, 7));
      expect(t.distanceM, closeTo(3706, 5));
      expect(find.byKey(const Key('tripInterrupted')), findsNothing);
      expect(find.byKey(const Key('tripShare')), findsOneWidget);
    });

    testWidgets('a trip cut short can be carried on', (tester) async {
      final gps = FakeDeviceLocation(at: (lat: 25.3, lng: 55));
      final db = await cutShort(tester, gps);
      await openLast(tester);
      await tester.tap(find.byKey(const Key('tripResume')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tripLive')), findsOneWidget);
      expect(gps.backgroundRequested, isTrue);
      gps.fixes.add(
        NavFix(lat: 25.3 + 3 / 60, lng: 55, at: DateTime.now(), accuracyM: 5),
      );
      await tester.pumpAndSettle();
      expect(find.text('5.6 km'), findsOneWidget);
      expect(await db.select(db.tracks).get(), hasLength(1));
      expect(await db.select(db.trackPoints).get(), hasLength(4));
    });

    testWidgets('a finished trip goes to Community or other apps', (
      tester,
    ) async {
      final community = FakeCommunityApi();
      final shared = <(String, List<String>)>[];
      late int id;
      await pumpKoooi(
        tester,
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          communityApiProvider.overrideWithValue(community),
          liveCommunityProvider.overrideWithValue(true),
          signedInUidProvider.overrideWithValue('u1'),
          shareTripProvider.overrideWithValue(
            (text, photos) async => shared.add((text, photos)),
          ),
        ],
        seed: (db) async {
          final start = DateTime(2026, 12, 15, 6);
          id = await db.startTrack('Secret reef', start);
          await db.finishTrack(id, start.add(const Duration(hours: 3)), 5200);
        },
      );
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .push('/trip/$id');
      await tester.pumpAndSettle();
      const text = 'My fishing trip: 3:00 h, 5.2 km, catches: 0.';
      await tester.tap(find.byKey(const Key('tripShareApps')));
      expect(shared.single.$1, text);

      await tester.tap(find.byKey(const Key('tripPostCommunity')));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      await tester.tap(find.byKey(const Key('storyDistrict')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ernakulam').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('storyPost')));
      await tester.pumpAndSettle();
      // The trip name may give a spot away, so it is never in the text.
      expect(community.stories, [(text, 'IN-KL-EKM')]);
      expect(find.text('Your story is posted.'), findsOneWidget);
    });

    testWidgets('says so when the forecast is for another place', (
      tester,
    ) async {
      await pumpKoooi(
        tester,
        utcOffset: const Duration(hours: 4),
        overrides: [
          prototypeModeProvider.overrideWithValue(false),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'conditions.open_meteo'}),
          ),
          deviceLocationProvider.overrideWithValue(FakeDeviceLocation()),
        ],
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('forecastElsewhere')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('readings are for Dubai'), findsOneWidget);
    });

    test('GPS keeps being retried, a refusal does not', () {
      expect(gpsRetry(100, Exception('no fix')), const Duration(seconds: 30));
      const refused = LocationException(LocationProblem.deniedForever);
      expect(gpsRetry(1, refused), isNotNull);
      expect(gpsRetry(5, refused), isNull);
    });

    test('a photo is found after iOS moves the app folder', () {
      final dir = Directory.systemTemp.createTempSync('koooi');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/a.jpg').writeAsStringSync('x');
      expect(
        photoFile('/old/container/catch_photos/a.jpg', folder: dir.path).path,
        '${dir.path}/a.jpg',
      );
      expect(photoFile('/old/b.jpg', folder: dir.path).path, '/old/b.jpg');
    });

    testWidgets('a missing trip says so', (tester) async {
      await pumpKoooi(tester, route: '/trip/999');
      expect(
        find.text('This trip is no longer on this phone.'),
        findsOneWidget,
      );
    });

    testWidgets('trip start screen in Arabic', (tester) async {
      await pumpKoooi(tester, locale: 'ar', route: '/trip');
      expect(find.text('ابدأ الرحلة'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byKey(const Key('tripStart')))),
        TextDirection.rtl,
      );
    });

    test('deleting a track removes its photo rows', () async {
      final db = LocalDb(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      final id = await db.startTrack('t', DateTime(2026));
      await db.addTripPhoto(
        TripPhotosCompanion.insert(
          trackId: id,
          path: '/x.jpg',
          takenAt: DateTime(2026),
        ),
      );
      await db.deleteTrack(id);
      expect(await db.select(db.tripPhotos).get(), isEmpty);
    });

    test('upgrading from schema 7 keeps trips and catches', () async {
      final raw = NativeDatabase.memory(
        setup: (db) {
          db
            ..execute(
              'CREATE TABLE tracks (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'name TEXT NOT NULL, started_at INTEGER NOT NULL, '
              'ended_at INTEGER, distance_m REAL NOT NULL DEFAULT 0)',
            )
            ..execute(
              'CREATE TABLE catch_drafts (id INTEGER PRIMARY KEY '
              'AUTOINCREMENT, species_id TEXT, spot_id TEXT, '
              'caught_at INTEGER NOT NULL, weight_kg REAL, length_cm REAL, '
              'bait TEXT, note TEXT, released INTEGER NOT NULL DEFAULT 0, '
              'is_private INTEGER NOT NULL DEFAULT 1, '
              'has_photo INTEGER NOT NULL DEFAULT 0, '
              'created_at INTEGER NOT NULL, client_uuid TEXT, owner_id TEXT, '
              'server_id TEXT, server_version INTEGER, '
              "sync_state TEXT NOT NULL DEFAULT 'local', "
              'pending_delete INTEGER NOT NULL DEFAULT 0, species_name TEXT, '
              'photo_path TEXT, photo_client_uuid TEXT, '
              'photo_uploaded INTEGER NOT NULL DEFAULT 0, hook_size TEXT, '
              'technique TEXT, depth_m REAL, water_temp_c REAL, '
              'tide_state TEXT, weather_code INTEGER, air_temp_c REAL, '
              'wind_kmh REAL, wind_dir_deg REAL, wave_m REAL)',
            )
            ..execute("INSERT INTO tracks (name, started_at) VALUES ('old', 1)")
            ..execute(
              'INSERT INTO catch_drafts (caught_at, created_at, weight_kg) '
              'VALUES (1, 1, 2.5)',
            )
            ..execute('PRAGMA user_version = 7');
        },
      );
      final db = LocalDb(
        DatabaseConnection(raw, closeStreamsSynchronously: true),
      );
      addTearDown(db.close);
      final old = (await db.watchTracks().first).single;
      expect(old.syncState, 'local', reason: 'old trips stay on the phone');
      final row = (await db.watchDrafts().first).single;
      expect(row.weightKg, 2.5);
      expect(row.waterType, isNull);
    });

    test('upgrading from schema 6 adds the trip photos table', () async {
      final raw = NativeDatabase.memory(
        setup: (db) {
          // A schema-6 phone: user_version 6 and no trip_photos table.
          db.execute(
            'CREATE TABLE tracks (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, started_at INTEGER NOT NULL, '
            'ended_at INTEGER, distance_m REAL NOT NULL DEFAULT 0)',
          );
          db.execute('CREATE TABLE catch_drafts (id INTEGER PRIMARY KEY)');
          db.execute('PRAGMA user_version = 6');
        },
      );
      final db = LocalDb(
        DatabaseConnection(raw, closeStreamsSynchronously: true),
      );
      addTearDown(db.close);
      final id = await db.startTrack('old', DateTime(2026));
      await db.addTripPhoto(
        TripPhotosCompanion.insert(
          trackId: id,
          path: '/y.jpg',
          takenAt: DateTime(2026),
        ),
      );
      expect(await db.tripPhotosOf(id), hasLength(1));
    });

    test('catches are pinned to the route point nearest in time', () {
      final t0 = DateTime(2026, 12, 15, 6);
      TrackPoint p(int min, double lat) => TrackPoint(
        id: min,
        trackId: 1,
        at: t0.add(Duration(minutes: min)),
        lat: lat,
        lng: 76,
      );
      final pts = [p(0, 9.0), p(30, 9.1), p(60, 9.2)];
      expect(pointAtTime(pts, t0.add(const Duration(minutes: 40)))!.lat, 9.1);
      expect(pointAtTime(const [], t0), isNull);
      expect(tripClock(const Duration(hours: 4, minutes: 7)), '4:07');
    });
  });
}
