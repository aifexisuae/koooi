import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/catch_sync.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/device_location.dart';
import 'package:koooi/data/diary_api.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'account_test.dart' show FakeAuth;
import 'conditions_test.dart' show FakeConditionsApi;
import 'test_app.dart';

/// In-memory server: keeps rows by client uuid like `save_catch` does.
/// Ownership and validation are tested in supabase/tests.
class FakeDiaryApi implements DiaryApi {
  final catches = <String, RemoteCatch>{};
  final spots = <RemoteSpot>[];
  final species = <String, List<RemoteSpecies>>{};
  final uploads = <CatchUpload>[];
  final deleted = <String>[];
  bool offline = false;
  bool conflict = false;
  bool sharingOn = true;
  final shared = <String, String>{};
  int _n = 0;
  DateTime clock = DateTime.utc(2026, 12, 7, 1);

  void _check() {
    if (offline) throw Exception('offline');
  }

  @override
  Future<String> shareCatch(String id) async {
    _check();
    if (!sharingOn) throw const SharingOff();
    return shared.putIfAbsent(
      id,
      () => 'tok${shared.length}'.padRight(22, 'x'),
    );
  }

  final suggestions = <String>[];
  bool communityOn = true;
  final posted = <String>[];

  @override
  Future<String> publishCatch(String id, String locale) async {
    _check();
    if (!communityOn) throw const CommunityOff();
    posted.add(id);
    return 'post-$id';
  }

  @override
  Future<void> suggestSpecies(String name, String locale) async {
    _check();
    suggestions.add('$locale:$name');
  }

  @override
  Future<void> unshareCatch(String id) async {
    _check();
    shared.remove(id);
  }

  @override
  Future<List<RemoteSpecies>> listSpecies(String locale) async {
    _check();
    return species[locale] ?? const [];
  }

  @override
  Future<({String id, int version})> saveCatch(CatchUpload u) async {
    _check();
    if (conflict) throw const SyncConflict();
    uploads.add(u);
    final old = catches[u.clientUuid];
    clock = clock.add(const Duration(minutes: 1));
    final row = RemoteCatch(
      id: old?.id ?? 'srv-${++_n}',
      clientUuid: u.clientUuid,
      caughtAt: u.caughtAt,
      version: (old?.version ?? 0) + 1,
      deleted: false,
      updatedAt: clock,
      speciesSlug: u.speciesSlug,
      weightG: u.weightG,
      lengthMm: u.lengthMm,
      bait: u.bait,
      story: u.story,
      released: u.released,
      spotId: u.spotId,
      waterType: u.waterType,
      lat: u.area?.lat,
      lng: u.area?.lng,
      tripId: u.tripId,
    );
    catches[u.clientUuid] = row;
    return (id: row.id, version: row.version);
  }

  /// What `my_collection` answers, by region code ('' is everywhere).
  final collections = <String, Map<String, dynamic>>{};
  final collectionsAsked = <String?>[];

  @override
  Future<Map<String, dynamic>> myCollection(
    String locale,
    String? region,
  ) async {
    _check();
    collectionsAsked.add(region);
    return collections[region ?? ''] ?? (throw Exception('unknown region'));
  }

  /// What `my_records` answers.
  Map<String, dynamic> records = {'records': <Map<String, dynamic>>[]};

  @override
  Future<Map<String, dynamic>> myRecords(String locale) async {
    _check();
    return records;
  }

  /// Trips by client uuid, like `save_trip`.
  final trips = <String, TripUpload>{};
  final deletedTrips = <String>[];
  bool tripsFail = false;

  /// Runs while a trip is on its way to the server.
  Future<void> Function()? whileSavingTrip;

  @override
  Future<String> saveTrip(TripUpload t) async {
    _check();
    if (tripsFail) throw Exception('refused');
    trips[t.clientUuid] = t;
    await whileSavingTrip?.call();
    return 'trip-${t.clientUuid}';
  }

  @override
  Future<void> deleteTrip(String id) async {
    _check();
    deletedTrips.add(id);
  }

  @override
  Future<void> deleteCatch(String id) async {
    _check();
    deleted.add(id);
    final key = catches.entries.firstWhere((e) => e.value.id == id).key;
    final c = catches[key]!;
    clock = clock.add(const Duration(minutes: 1));
    catches[key] = RemoteCatch(
      id: c.id,
      clientUuid: c.clientUuid,
      caughtAt: c.caughtAt,
      version: c.version + 1,
      deleted: true,
      updatedAt: clock,
    );
  }

  @override
  Future<List<RemoteCatch>> listMyCatches(
    String locale,
    DateTime? since,
  ) async {
    _check();
    return [
      for (final c in catches.values)
        if (since == null ? !c.deleted : c.updatedAt.isAfter(since)) c,
    ];
  }

  final photos = <String, ({String catchId, String checksum, String mime})>{};
  bool photosFail = false;

  @override
  Future<void> uploadCatchPhoto({
    required String catchId,
    required String clientUuid,
    required List<int> bytes,
    required String mimeType,
    required String checksum,
  }) async {
    _check();
    if (photosFail) throw const PhotoNotStored();
    photos[clientUuid] = (catchId: catchId, checksum: checksum, mime: mimeType);
  }

  /// Server flag diary.catch_details; off like on the real server.
  bool detailsOn = false;
  var detailCalls = 0;
  final details = <String, CatchDetails>{};

  @override
  Future<int> saveCatchDetails(String id, int version, CatchDetails d) async {
    _check();
    detailCalls++;
    if (!detailsOn) throw const DetailsOff();
    final key = catches.entries.firstWhere((e) => e.value.id == id).key;
    final c = catches[key]!;
    if (c.version != version) throw const SyncConflict();
    clock = clock.add(const Duration(minutes: 1));
    catches[key] = RemoteCatch(
      id: c.id,
      clientUuid: c.clientUuid,
      caughtAt: c.caughtAt,
      version: c.version + 1,
      deleted: false,
      updatedAt: clock,
      speciesSlug: c.speciesSlug,
      weightG: c.weightG,
      lengthMm: c.lengthMm,
      bait: c.bait,
      story: c.story,
      released: c.released,
      spotId: c.spotId,
      waterType: c.waterType,
      lat: c.lat,
      lng: c.lng,
      tripId: c.tripId,
    );
    details[key] = d;
    return c.version + 1;
  }

  @override
  Future<List<RemoteCatchDetails>> listMyCatchDetails(DateTime? since) async {
    _check();
    detailCalls++;
    if (!detailsOn) throw const DetailsOff();
    return [
      for (final MapEntry(:key, :value) in details.entries)
        if (since == null || catches[key]!.updatedAt.isAfter(since))
          (clientUuid: key, details: value, version: catches[key]!.version),
    ];
  }

  @override
  Future<List<RemoteSpot>> listMySpots(DateTime? since) async {
    _check();
    return [
      for (final s in spots)
        if (since == null || s.updatedAt.isAfter(since)) s,
    ];
  }
}

LocalDb memoryDb() => LocalDb(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

Future<int> queue(LocalDb db, {String owner = 'u1', double? kg = 1.25}) =>
    db.addDraft(
      CatchDraftsCompanion.insert(
        speciesId: const Value('pearl-spot'),
        caughtAt: DateTime(2026, 12, 6, 6, 30),
        weightKg: Value(kg),
        lengthCm: const Value(24.5),
        createdAt: DateTime(2026, 12, 6, 6, 31),
        ownerId: Value(owner),
        clientUuid: Value(newClientUuid()),
        syncState: const Value('pending'),
      ),
    );

void main() {
  test('client uuids are version 4 and unique', () {
    final a = newClientUuid();
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(a),
      isTrue,
    );
    expect(newClientUuid(), isNot(a));
  });

  group('CatchSync', () {
    late LocalDb db;
    late FakeDiaryApi api;
    late CatchSync sync;
    setUp(() {
      db = memoryDb();
      api = FakeDiaryApi();
      sync = CatchSync(db: db, api: api, ownerId: 'u1', locale: 'en');
    });
    tearDown(() => db.close());

    test('pushes a queued catch in server units and marks it synced', () async {
      final id = await queue(db);
      expect(await sync.run(), SyncOutcome.synced);
      expect(api.uploads.single.weightG, 1250);
      expect(api.uploads.single.lengthMm, 245);
      final row = (await db.draftById(id))!;
      expect(row.syncState, 'synced');
      expect(row.serverId, 'srv-1');
      expect(row.serverVersion, 1);
      // The pull does not duplicate the row it just pushed.
      expect((await db.watchDrafts().first), hasLength(1));
    });

    test(
      'offline keeps the catch queued, and the retry reuses its key',
      () async {
        final id = await queue(db);
        api.offline = true;
        expect(await sync.run(), SyncOutcome.offline);
        expect((await db.draftById(id))!.syncState, 'failed');
        api.offline = false;
        expect(await sync.run(), SyncOutcome.synced);
        expect(await sync.run(), SyncOutcome.synced);
        expect(api.catches, hasLength(1));
        expect((await db.draftById(id))!.syncState, 'synced');
      },
    );

    test(
      'catch details stay on the phone while the server flag is off',
      () async {
        final id = await queue(db);
        await db.updateDraft(
          id,
          const CatchDraftsCompanion(technique: Value('jigging')),
        );
        expect(await sync.run(), SyncOutcome.synced);
        expect(api.details, isEmpty);
        expect(api.detailCalls, 1, reason: 'stops asking after the first no');
        final row = (await db.draftById(id))!;
        expect(row.syncState, 'synced');
        expect(row.serverVersion, 1);
        expect(row.technique, 'jigging', reason: 'kept on the phone');
      },
    );

    test('catch details sync both ways while the flag is on', () async {
      api.detailsOn = true;
      final id = await queue(db);
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          technique: Value('trolling'),
          depthM: Value(42),
          tideState: Value('rising'),
          weatherCode: Value(2),
          windDirDeg: Value(250),
        ),
      );
      expect(await sync.run(), SyncOutcome.synced);
      final sent = api.details.values.single;
      expect(sent.technique, 'trolling');
      expect(sent.depthM, 42);
      expect(sent.toParams()['p_wind_dir_deg'], 250);
      expect((await db.draftById(id))!.serverVersion, 2);

      // Editing again pushes with the version the details call returned.
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          technique: Value('jigging'),
          syncState: Value('pending'),
        ),
      );
      expect(await sync.run(), SyncOutcome.synced);
      expect(api.details.values.single.technique, 'jigging');
      expect((await db.draftById(id))!.syncState, 'synced');

      // A second phone gets the details on its first pull.
      final other = memoryDb();
      addTearDown(other.close);
      await CatchSync(db: other, api: api, ownerId: 'u1', locale: 'en').run();
      final copy = (await other.watchDrafts().first).single;
      expect(copy.technique, 'jigging');
      expect(copy.depthM, 42);
      expect(copy.tideState, 'rising');
      expect(copy.serverVersion, api.catches.values.single.version);
    });

    test('uploads the photo once the catch is on the server', () async {
      final id = await queue(db);
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          hasPhoto: Value(true),
          photoPath: Value('/photos/fish.jpg'),
          photoClientUuid: Value('p-1'),
        ),
      );
      final files = <String, List<int>>{'/photos/fish.jpg': 'abc'.codeUnits};
      sync = CatchSync(
        db: db,
        api: api,
        ownerId: 'u1',
        locale: 'en',
        readPhoto: (p) async => files[p],
      );
      api.photosFail = true;
      expect(await sync.run(), SyncOutcome.synced, reason: 'photo is retried');
      expect((await db.draftById(id))!.photoUploaded, isFalse);
      api.photosFail = false;
      await sync.run();
      expect(api.photos['p-1']!.catchId, 'srv-1');
      expect(api.photos['p-1']!.mime, 'image/jpeg');
      // sha256("abc")
      expect(
        api.photos['p-1']!.checksum,
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect((await db.draftById(id))!.photoUploaded, isTrue);
      api.photos.clear();
      await sync.run();
      expect(api.photos, isEmpty, reason: 'uploaded only once');
    });

    test('a photo removed from the phone is dropped', () async {
      final id = await queue(db);
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(photoPath: Value('/gone.jpg')),
      );
      sync = CatchSync(
        db: db,
        api: api,
        ownerId: 'u1',
        locale: 'en',
        readPhoto: (p) async => null,
      );
      await sync.run();
      expect((await db.draftById(id))!.photoPath, isNull);
      expect(api.photos, isEmpty);
    });

    test('an edit sends the last known version', () async {
      final id = await queue(db);
      await sync.run();
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          weightKg: Value(2.0),
          syncState: Value('pending'),
        ),
      );
      await sync.run();
      expect(api.uploads.last.baseVersion, 1);
      expect(api.uploads.last.weightG, 2000);
      expect((await db.draftById(id))!.serverVersion, 2);
    });

    test('pulls catches from other devices and removes deleted ones', () async {
      api.catches['c-1'] = RemoteCatch(
        id: 'srv-9',
        clientUuid: 'c-1',
        caughtAt: DateTime.utc(2026, 12, 1),
        version: 1,
        deleted: false,
        updatedAt: DateTime.utc(2026, 12, 1),
        speciesSlug: 'milkfish',
        speciesName: 'Milkfish',
        weightG: 800,
      );
      api.spots.add(
        RemoteSpot(
          id: 'spot-1',
          label: 'Canal',
          lat: 9.5,
          lng: 76.5,
          deleted: false,
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
      await sync.run();
      final rows = await db.watchDrafts().first;
      expect(rows.single.weightKg, 0.8);
      expect(rows.single.ownerId, 'u1');
      expect((await db.watchSpots('u1').first).single.label, 'Canal');

      await api.deleteCatch('srv-9');
      await sync.run();
      expect(await db.watchDrafts().first, isEmpty);
    });

    test('a queued deletion reaches the server', () async {
      final id = await queue(db);
      await sync.run();
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          pendingDelete: Value(true),
          syncState: Value('pending'),
        ),
      );
      await sync.run();
      expect(api.deleted, ['srv-1']);
      expect(await db.watchDrafts().first, isEmpty);
    });

    test('on a version conflict the server copy wins', () async {
      final id = await queue(db);
      await sync.run();
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          weightKg: Value(9.0),
          syncState: Value('pending'),
        ),
      );
      api.conflict = true;
      expect(await sync.run(), SyncOutcome.synced);
      final row = (await db.draftById(id))!;
      expect(row.weightKg, 1.25);
      expect(row.syncState, 'synced');
    });

    test('water type and the rough area travel with the catch', () async {
      final id = await queue(db);
      await db.updateDraft(
        id,
        const CatchDraftsCompanion(
          waterType: Value('sea'),
          // Even if an exact position got this far, it is rounded.
          areaLat: Value(25.2048),
          areaLng: Value(55.2708),
        ),
      );
      await sync.run();
      expect(api.uploads.single.waterType, 'sea');
      expect(api.uploads.single.area, (lat: 25.2, lng: 55.3));

      // An edit on a second phone sends them again, so nothing is lost.
      final other = memoryDb();
      addTearDown(other.close);
      final second = CatchSync(
        db: other,
        api: api,
        ownerId: 'u1',
        locale: 'en',
      );
      await second.run();
      final copy = (await other.watchDrafts().first).single;
      await other.updateDraft(
        copy.id,
        const CatchDraftsCompanion(
          weightKg: Value(3),
          syncState: Value('pending'),
        ),
      );
      await second.run();
      expect(api.uploads.last.waterType, 'sea');
      expect(api.uploads.last.area, (lat: 25.2, lng: 55.3));
    });

    group('trips', () {
      final start = DateTime(2026, 12, 6, 5);
      final end = DateTime(2026, 12, 6, 9);

      test('a retry does not create a second trip', () async {
        final id = await db.startTrack(
          'Secret reef',
          start,
          ownerId: 'u1',
          clientUuid: 't1',
        );
        api.offline = true;
        expect(await sync.run(), SyncOutcome.offline);
        api.offline = false;
        await sync.run();
        expect(api.trips.values.single.endedAt, isNull);
        expect(
          api.trips.values.single.zeroCatch,
          isFalse,
          reason: 'the trip is still going',
        );
        await db.finishTrack(id, end, 5200);
        await sync.run();
        await sync.run();
        expect(api.trips.keys, ['t1']);
        expect(api.trips['t1']!.startedAt, start);
        expect(api.trips['t1']!.endedAt, end);
        expect(api.trips['t1']!.zeroCatch, isTrue);
        expect((await db.trackById(id))!.syncState, 'synced');
      });

      test('a catch names its trip, which then has a catch', () async {
        final id = await db.startTrack(
          't',
          start,
          ownerId: 'u1',
          clientUuid: 't1',
        );
        await db.finishTrack(id, end, 0);
        final c = await queue(db);
        await db.updateDraft(c, CatchDraftsCompanion(trackId: Value(id)));
        await sync.run();
        expect(api.trips['t1']!.zeroCatch, isFalse);
        expect(api.uploads.single.tripId, 'trip-t1');
      });

      test('a refused trip never holds up the catch', () async {
        final id = await db.startTrack(
          't',
          start,
          ownerId: 'u1',
          clientUuid: 't1',
        );
        final c = await queue(db);
        await db.updateDraft(c, CatchDraftsCompanion(trackId: Value(id)));
        api.tripsFail = true;
        expect(await sync.run(), SyncOutcome.synced);
        expect(api.uploads.single.tripId, isNull);
        api.tripsFail = false;
        await sync.run();
        expect(api.uploads.last.tripId, 'trip-t1');
        expect(api.catches, hasLength(1));
      });

      test('a trip that ends while it is being sent is sent again', () async {
        final id = await db.startTrack(
          't',
          start,
          ownerId: 'u1',
          clientUuid: 't1',
        );
        api.whileSavingTrip = () => db.finishTrack(id, end, 0);
        await sync.run();
        api.whileSavingTrip = null;
        expect((await db.trackById(id))!.syncState, 'pending');
        await sync.run();
        expect(api.trips['t1']!.endedAt, end);
      });

      test('deleting a trip deletes it on the server too', () async {
        final id = await db.startTrack(
          't',
          start,
          ownerId: 'u1',
          clientUuid: 't1',
        );
        await db.finishTrack(id, end, 0);
        await sync.run();
        await db.deleteTrack(id);
        expect(await db.watchTracks().first, isEmpty);
        await sync.run();
        expect(api.deletedTrips, ['trip-t1']);
        expect(await db.trackById(id), isNull);
      });

      test('guest and other accounts\' trips stay on the phone', () async {
        final guest = await db.startTrack('old', start);
        await db.finishTrack(guest, end, 10);
        await db.startTrack('b', start, ownerId: 'u2', clientUuid: 't2');
        await sync.run();
        expect(api.trips, isEmpty);
        await db.deleteTrack(guest);
        expect(await db.trackById(guest), isNull);
      });
    });

    test('guests and other accounts are never pushed', () async {
      await db.addDraft(
        CatchDraftsCompanion.insert(
          spotId: const Value('kumarakom'),
          caughtAt: DateTime(2026, 12, 6),
          createdAt: DateTime(2026, 12, 6),
        ),
      );
      await queue(db, owner: 'someone-else');
      await sync.run();
      expect(api.uploads, isEmpty);
    });
  });

  group('signed-in diary', () {
    final api = FakeDiaryApi()
      ..species['en'] = const [
        RemoteSpecies(
          slug: 'giant-mudskipper',
          commonName: 'Giant mudskipper',
          scientificName: 'Periophthalmodon schlosseri',
          habitat: 'brackish',
          malayalamName: 'Neerali',
        ),
      ];

    testWidgets('shows only the angler\'s catches and syncs them', (
      tester,
    ) async {
      final db = await pumpKoooi(
        tester,
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(
              user: const AuthUser(id: 'u1', email: 'a@example.test'),
            ),
          ),
          diaryApiProvider.overrideWithValue(api),
        ],
        seed: (db) async => queue(db),
      );
      await tester.pump(const Duration(seconds: 1));
      GoRouter.of(tester.element(find.byType(Navigator).first)).push('/diary');
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      // No samples once signed in, and the queued catch was pushed.
      expect(find.text('Sample data'), findsNothing);
      expect(find.text('Synced'), findsOneWidget);
      expect(api.catches, hasLength(1));
      expect(find.byKey(const Key('syncNow')), findsOneWidget);
      // The server catalogue is cached for pickers in every language.
      final cached = await tester.runAsync(
        () => db.select(db.catalogueSpecies).get(),
      );
      expect(cached!.map((r) => r.slug), contains('giant-mudskipper'));
    });

    for (final useArea in [true, false]) {
      testWidgets(
        'a catch without a saved spot sends the rough area: $useArea',
        (tester) async {
          final api = FakeDiaryApi();
          final caught = DateTime(2026, 12, 7, 6, 30);
          late int trip;
          final db = await pumpKoooi(
            tester,
            now: caught,
            overrides: [
              authRepositoryProvider.overrideWithValue(
                FakeAuth(
                  user: const AuthUser(id: 'u1', email: 'a@example.test'),
                ),
              ),
              diaryApiProvider.overrideWithValue(api),
              devicePositionProvider.overrideWith(
                (ref) => const DeviceFix.at((lat: 24.4539, lng: 54.3773)),
              ),
            ],
            seed: (db) async {
              trip = await db.startTrack(
                'morning',
                caught.subtract(const Duration(hours: 1)),
                ownerId: 'u1',
                clientUuid: 't1',
              );
              await db.finishTrack(
                trip,
                caught.add(const Duration(hours: 1)),
                0,
              );
            },
          );
          await tester.pump(const Duration(seconds: 1));
          await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(find.text('Log without a photo'));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(find.byType(ListTile).first);
          await tester.pump(const Duration(milliseconds: 500));
          if (!useArea) {
            await tester.ensureVisible(find.byKey(const Key('useArea')));
            await tester.tap(find.byKey(const Key('useArea')));
          }
          await tester.ensureVisible(find.byKey(const Key('water-sea')));
          await tester.tap(find.byKey(const Key('water-sea')));
          await tester.pump();
          await tester.ensureVisible(find.byKey(const Key('saveCatch')));
          await tester.tap(find.byKey(const Key('saveCatch')));
          for (var i = 0; i < 5; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            await tester.pump(const Duration(milliseconds: 300));
          }
          final sent = api.uploads.last;
          expect(sent.waterType, 'sea');
          expect(sent.area, useArea ? (lat: 24.5, lng: 54.4) : null);
          expect(sent.tripId, 'trip-t1');
          expect(api.trips['t1']!.zeroCatch, isFalse);
          // The exact position is not even kept with the catch.
          final row = (await tester.runAsync(
            () => db.select(db.catchDrafts).get(),
          ))!.single;
          expect(row.areaLat, useArea ? 24.5 : null);
        },
      );
    }

    testWidgets('a synced catch gets a share link that can be stopped', (
      tester,
    ) async {
      final shareApi = FakeDiaryApi();
      await pumpKoooi(
        tester,
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(
              user: const AuthUser(id: 'u1', email: 'a@example.test'),
            ),
          ),
          diaryApiProvider.overrideWithValue(shareApi),
          webUrlProvider.overrideWithValue('https://koooi.test'),
        ],
        seed: (db) async => queue(db),
      );
      await tester.pump(const Duration(seconds: 1));
      GoRouter.of(tester.element(find.byType(Navigator).first)).push('/diary');
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.tap(find.text('Share'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('District only, worked out by Koooi'), findsOneWidget);

      shareApi.sharingOn = false;
      await tester.tap(find.byKey(const Key('createLink')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text("Sharing isn't switched on yet."), findsOneWidget);

      shareApi.sharingOn = true;
      await tester.ensureVisible(find.byKey(const Key('createLink')));
      await tester.tap(find.byKey(const Key('createLink')));
      // Drift reads and the clipboard finish outside the fake clock.
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.textContaining('https://koooi.test/en/c/'), findsOneWidget);
      expect(shareApi.shared, hasLength(1));

      await tester.tap(find.byKey(const Key('stopLink')));
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(shareApi.shared, isEmpty);
      expect(find.byKey(const Key('shareLink')), findsNothing);
    });

    testWidgets('a synced catch can be posted to the community', (
      tester,
    ) async {
      final api = FakeDiaryApi()..communityOn = false;
      await pumpKoooi(
        tester,
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(
              user: const AuthUser(id: 'u1', email: 'a@example.test'),
            ),
          ),
          diaryApiProvider.overrideWithValue(api),
          webUrlProvider.overrideWithValue('https://koooi.test'),
          conditionsApiProvider.overrideWithValue(
            FakeConditionsApi({'community.posts'}),
          ),
        ],
        seed: (db) async => queue(db),
      );
      await tester.pump(const Duration(seconds: 1));
      GoRouter.of(tester.element(find.byType(Navigator).first)).push('/diary');
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.tap(find.text('Share'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      await tester.ensureVisible(find.byKey(const Key('postCommunity')));
      await tester.tap(find.byKey(const Key('postCommunity')));
      await settle();
      expect(find.text('Community posts are not open yet.'), findsOneWidget);
      expect(api.posted, isEmpty);

      api.communityOn = true;
      await tester.tap(find.byKey(const Key('postCommunity')));
      await settle();
      expect(api.posted, hasLength(1));
      expect(find.text('Posted to the community feed.'), findsWidgets);
    });

    testWidgets('signed-in anglers can suggest a missing fish', (tester) async {
      final suggestApi = FakeDiaryApi();
      await pumpKoooi(
        tester,
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(
              user: const AuthUser(id: 'u1', email: 'a@example.test'),
            ),
          ),
          diaryApiProvider.overrideWithValue(suggestApi),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Log without a photo'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(
        find.byKey(const Key('suggestSpecies')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const Key('suggestSpecies')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.enterText(find.byKey(const Key('suggestName')), 'Kallada');
      await tester.tap(find.byKey(const Key('suggestSend')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(suggestApi.suggestions, ['en:Kallada']);
      expect(find.text('Thanks. A curator will review it.'), findsOneWidget);
    });
  });
}
