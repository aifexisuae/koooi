import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/data/nav.dart';
import 'package:koooi/features/trip/trip_screens.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart' show FakeConditionsApi, FakeDeviceLocation;
import 'test_app.dart';

NavFix _fix(double lat, double lng, int s) => NavFix(
  lat: lat,
  lng: lng,
  at: DateTime(2026, 12, 15, 6, 0, s),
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

      // About 1.85 km north (one minute of latitude).
      gps.fixes.add(_fix(9.6, 76.4, 1));
      await tester.pumpAndSettle();
      gps.fixes.add(_fix(9.6 + 1 / 60, 76.4, 40));
      await tester.pumpAndSettle();
      expect(find.text('1.9 km'), findsOneWidget);
      expect(find.text('GPS ±5 m'), findsOneWidget);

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

    test('upgrading from schema 6 adds the trip photos table', () async {
      final raw = NativeDatabase.memory(
        setup: (db) {
          // A schema-6 phone: user_version 6 and no trip_photos table.
          db.execute(
            'CREATE TABLE tracks (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, started_at INTEGER NOT NULL, '
            'ended_at INTEGER, distance_m REAL NOT NULL DEFAULT 0)',
          );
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
