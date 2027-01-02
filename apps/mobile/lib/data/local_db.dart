import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_db.g.dart';

/// Device-only key/value settings (for example the chosen language).
/// Nothing here is synced to the backend.
class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Catches logged on the device (FR-05). Private by default (FR-03).
///
/// Guest rows (no [ownerId]) stay on the phone. Rows of a signed-in angler
/// are queued here first and synced with `save_catch` (offline first): the
/// server keeps the rules; the phone keeps a copy for offline use.
class CatchDrafts extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Null when the angler does not know the species.
  TextColumn get speciesId => text().nullable()();

  /// Sample spot id for guests; the server id of a private spot when signed
  /// in; null when no spot was chosen.
  TextColumn get spotId => text().nullable()();
  DateTimeColumn get caughtAt => dateTime()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get lengthCm => real().nullable()();
  TextColumn get bait => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get released => boolean().withDefault(const Constant(false))();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(true))();
  BoolColumn get hasPhoto => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  // Sync (schema 3). Idempotency key sent with every retry.
  TextColumn get clientUuid => text().nullable()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get serverId => text().nullable()();
  IntColumn get serverVersion => integer().nullable()();

  /// local (guest), pending, synced or failed.
  TextColumn get syncState => text().withDefault(const Constant('local'))();
  BoolColumn get pendingDelete =>
      boolean().withDefault(const Constant(false))();

  /// Localised name from the server, for species outside the bundled set.
  TextColumn get speciesName => text().nullable()();

  // Photo (schema 4). A private copy in the app folder; uploaded to the
  // angler's private storage folder once the catch is on the server.
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoClientUuid => text().nullable()();
  BoolColumn get photoUploaded =>
      boolean().withDefault(const Constant(false))();

  // Catch details (schema 6): tackle, method, water and the weather when
  // it was caught (filled from the live forecast; the angler can edit).
  TextColumn get hookSize => text().nullable()();

  /// trolling, jigging, bottom, popping, casting, liveBait, handline,
  /// spinning, fly, other.
  TextColumn get technique => text().nullable()();
  RealColumn get depthM => real().nullable()();
  RealColumn get waterTempC => real().nullable()();

  /// rising, falling, high or low.
  TextColumn get tideState => text().nullable()();
  IntColumn get weatherCode => integer().nullable()();
  RealColumn get airTempC => real().nullable()();
  RealColumn get windKmh => real().nullable()();
  RealColumn get windDirDeg => real().nullable()();
  RealColumn get waveM => real().nullable()();

  // Where and which trip (schema 8). The area is the phone's position
  // rounded to 0.1 degree before it is stored; see [roundedArea].
  TextColumn get waterType => text().nullable()();
  RealColumn get areaLat => real().nullable()();
  RealColumn get areaLng => real().nullable()();

  /// The recorded trip on this phone that this catch belongs to.
  IntColumn get trackId => integer().nullable()();

  /// The same trip's id on the server, once known.
  TextColumn get tripId => text().nullable()();
}

/// The signed-in angler's private spots, cached from `list_my_spots`.
class MySpots extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get label => text()();
  TextColumn get waterType => text().nullable()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Approved species from `list_species`, one row per slug and language.
@DataClassName('CatalogueEntry')
class CatalogueSpecies extends Table {
  TextColumn get slug => text()();
  TextColumn get locale => text()();
  TextColumn get commonName => text()();
  TextColumn get malayalamName => text().nullable()();
  TextColumn get scientificName => text()();
  TextColumn get habitat => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {slug, locale};
}

/// A route recorded at sea (schema 5). The route stays on the phone:
/// private GPS is never sent to the server; the angler may export it as GPX.
/// For a signed-in angler the trip's start, end and whether it had no catch
/// are synced with `save_trip` (schema 8). Trips without an [ownerId]
/// (guests, and trips recorded before schema 8) are never sent.
class Tracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  TextColumn get clientUuid => text().nullable()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get serverId => text().nullable()();

  /// local (never sent), pending, synced or failed.
  TextColumn get syncState => text().withDefault(const Constant('local'))();
  BoolColumn get pendingDelete =>
      boolean().withDefault(const Constant(false))();
}

class TrackPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId => integer().references(Tracks, #id)();
  DateTimeColumn get at => dateTime()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get speedMs => real().nullable()();
  RealColumn get courseDeg => real().nullable()();
}

/// Photos taken during a trip (schema 7), on the phone only like the
/// track itself. The position is the GPS fix when the photo was taken; null
/// before the first fix.
class TripPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId => integer().references(Tracks, #id)();
  TextColumn get path => text()();
  DateTimeColumn get takenAt => dateTime()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
}

/// Marks dropped at sea (fish spots, a reef, the marina), on the phone
/// only; they work without a connection (schema 5).
class Waypoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: [
    LocalSettings,
    CatchDrafts,
    MySpots,
    CatalogueSpecies,
    Tracks,
    TrackPoints,
    Waypoints,
    TripPhotos,
  ],
)
class LocalDb extends _$LocalDb {
  LocalDb([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'koooi_local'));

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(catchDrafts);
      } else if (from < 3) {
        await m.alterTable(
          TableMigration(
            catchDrafts,
            newColumns: [
              catchDrafts.clientUuid,
              catchDrafts.ownerId,
              catchDrafts.serverId,
              catchDrafts.serverVersion,
              catchDrafts.syncState,
              catchDrafts.pendingDelete,
              catchDrafts.speciesName,
            ],
          ),
        );
      }
      if (from < 3) {
        await m.createTable(mySpots);
        await m.createTable(catalogueSpecies);
      }
      // Schema 2 is rebuilt above with every current column.
      if (from == 3) {
        await m.addColumn(catchDrafts, catchDrafts.photoPath);
        await m.addColumn(catchDrafts, catchDrafts.photoClientUuid);
        await m.addColumn(catchDrafts, catchDrafts.photoUploaded);
      }
      if (from >= 3 && from < 6) {
        for (final c in [
          catchDrafts.hookSize,
          catchDrafts.technique,
          catchDrafts.depthM,
          catchDrafts.waterTempC,
          catchDrafts.tideState,
          catchDrafts.weatherCode,
          catchDrafts.airTempC,
          catchDrafts.windKmh,
          catchDrafts.windDirDeg,
          catchDrafts.waveM,
        ]) {
          await m.addColumn(catchDrafts, c);
        }
      }
      if (from < 5) {
        await m.createTable(tracks);
        await m.createTable(trackPoints);
        await m.createTable(waypoints);
      }
      if (from < 7) await m.createTable(tripPhotos);
      // Older schemas got every current column above.
      if (from >= 3 && from < 8) {
        for (final c in [
          catchDrafts.waterType,
          catchDrafts.areaLat,
          catchDrafts.areaLng,
          catchDrafts.trackId,
          catchDrafts.tripId,
        ]) {
          await m.addColumn(catchDrafts, c);
        }
      }
      if (from >= 5 && from < 8) {
        for (final c in [
          tracks.clientUuid,
          tracks.ownerId,
          tracks.serverId,
          tracks.syncState,
          tracks.pendingDelete,
        ]) {
          await m.addColumn(tracks, c);
        }
      }
    },
  );

  Stream<List<CatchDraft>> watchDrafts() => (select(
    catchDrafts,
  )..orderBy([(t) => OrderingTerm.desc(t.caughtAt)])).watch();

  Future<int> addDraft(CatchDraftsCompanion draft) =>
      into(catchDrafts).insert(draft);

  Future<void> deleteDraft(int id) =>
      (delete(catchDrafts)..where((t) => t.id.equals(id))).go();

  Future<CatchDraft?> draftById(int id) =>
      (select(catchDrafts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> updateDraft(int id, CatchDraftsCompanion changes) =>
      (update(catchDrafts)..where((t) => t.id.equals(id))).write(changes);

  /// Synced rows of [ownerId] whose photo is not uploaded yet.
  Future<List<CatchDraft>> photosToUpload(String ownerId) =>
      (select(catchDrafts)..where(
            (t) =>
                t.ownerId.equals(ownerId) &
                t.serverId.isNotNull() &
                t.photoPath.isNotNull() &
                t.photoUploaded.equals(false),
          ))
          .get();

  /// Rows of [ownerId] that still need to reach the server.
  Future<List<CatchDraft>> unsyncedFor(String ownerId) =>
      (select(catchDrafts)..where(
            (t) =>
                t.ownerId.equals(ownerId) &
                t.syncState.isIn(const ['pending', 'failed']),
          ))
          .get();

  Future<CatchDraft?> draftByClientUuid(String ownerId, String clientUuid) =>
      (select(catchDrafts)..where(
            (t) => t.ownerId.equals(ownerId) & t.clientUuid.equals(clientUuid),
          ))
          .getSingleOrNull();

  Stream<List<MySpot>> watchSpots(String ownerId) =>
      (select(mySpots)
            ..where((t) => t.ownerId.equals(ownerId))
            ..orderBy([(t) => OrderingTerm.asc(t.label)]))
          .watch();

  Future<void> upsertSpot(MySpotsCompanion spot) =>
      into(mySpots).insertOnConflictUpdate(spot);

  Future<void> deleteSpot(String id) =>
      (delete(mySpots)..where((t) => t.id.equals(id))).go();

  Stream<List<CatalogueEntry>> watchCatalogue() => (select(
    catalogueSpecies,
  )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();

  Future<void> replaceCatalogue(
    String locale,
    List<CatalogueSpeciesCompanion> rows,
  ) => transaction(() async {
    await (delete(
      catalogueSpecies,
    )..where((t) => t.locale.equals(locale))).go();
    await batch((b) => b.insertAll(catalogueSpecies, rows));
  });

  // Tracks and waypoints (on the phone only).

  /// With an [ownerId] the trip's times are queued for the server.
  Future<int> startTrack(
    String name,
    DateTime at, {
    String? ownerId,
    String? clientUuid,
  }) => into(tracks).insert(
    TracksCompanion.insert(
      name: name,
      startedAt: at,
      ownerId: Value(ownerId),
      clientUuid: Value(ownerId == null ? null : clientUuid),
      syncState: Value(ownerId == null ? 'local' : 'pending'),
    ),
  );

  Future<void> addTrackPoint(TrackPointsCompanion p) =>
      into(trackPoints).insert(p);

  Future<void> finishTrack(int id, DateTime at, double distanceM) async {
    await (update(tracks)..where((t) => t.id.equals(id))).write(
      TracksCompanion(endedAt: Value(at), distanceM: Value(distanceM)),
    );
    await queueTrack(id);
  }

  /// Queues a trip for the server again after it changed. Does nothing for
  /// trips that stay on the phone.
  Future<void> queueTrack(int id) =>
      (update(tracks)..where((t) => t.id.equals(id) & t.ownerId.isNotNull()))
          .write(const TracksCompanion(syncState: Value('pending')));

  Future<void> updateTrack(int id, TracksCompanion changes) =>
      (update(tracks)..where((t) => t.id.equals(id))).write(changes);

  /// Trips of [ownerId] that still need to reach the server, oldest first.
  Future<List<Track>> tracksToSync(String ownerId) =>
      (select(tracks)
            ..where(
              (t) =>
                  t.ownerId.equals(ownerId) &
                  t.syncState.isIn(const ['pending', 'failed']),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
          .get();

  /// The finished trip of [ownerId] that was under way at [at].
  Future<Track?> trackAt(String ownerId, DateTime at) =>
      (select(tracks)
            ..where(
              (t) =>
                  t.ownerId.equals(ownerId) &
                  t.pendingDelete.equals(false) &
                  t.startedAt.isSmallerOrEqualValue(at) &
                  t.endedAt.isBiggerOrEqualValue(at),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<CatchDraft>> catchesOfTrack(int trackId) =>
      (select(catchDrafts)..where(
            (t) => t.trackId.equals(trackId) & t.pendingDelete.equals(false),
          ))
          .get();

  /// Marks a track as still being recorded.
  Future<void> reopenTrack(int id) =>
      (update(tracks)..where((t) => t.id.equals(id))).write(
        const TracksCompanion(endedAt: Value(null)),
      );

  Stream<List<Track>> watchTracks() =>
      (select(tracks)
            ..where((t) => t.pendingDelete.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .watch();

  Future<List<TrackPoint>> pointsOf(int trackId) =>
      (select(trackPoints)
            ..where((t) => t.trackId.equals(trackId))
            ..orderBy([(t) => OrderingTerm.asc(t.at)]))
          .get();

  Future<Track?> trackById(int id) =>
      (select(tracks)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> addTripPhoto(TripPhotosCompanion p) => into(tripPhotos).insert(p);

  Stream<List<TripPhoto>> watchTripPhotos(int trackId) =>
      (select(tripPhotos)
            ..where((t) => t.trackId.equals(trackId))
            ..orderBy([(t) => OrderingTerm.asc(t.takenAt)]))
          .watch();

  Future<List<TripPhoto>> tripPhotosOf(int trackId) =>
      (select(tripPhotos)
            ..where((t) => t.trackId.equals(trackId))
            ..orderBy([(t) => OrderingTerm.asc(t.takenAt)]))
          .get();

  /// Deletes the track, its points and its photo rows (the caller removes
  /// the photo files). A trip the server knows leaves an empty row behind
  /// until the server has deleted it too.
  Future<void> deleteTrack(int id) => transaction(() async {
    await (delete(tripPhotos)..where((t) => t.trackId.equals(id))).go();
    await (delete(trackPoints)..where((t) => t.trackId.equals(id))).go();
    final onServer = (await trackById(id))?.serverId != null;
    if (onServer) {
      await updateTrack(
        id,
        const TracksCompanion(
          name: Value(''),
          distanceM: Value(0),
          pendingDelete: Value(true),
          syncState: Value('pending'),
        ),
      );
    } else {
      await dropTrack(id);
    }
  });

  Future<void> dropTrack(int id) =>
      (delete(tracks)..where((t) => t.id.equals(id))).go();

  Stream<List<Waypoint>> watchWaypoints() => (select(
    waypoints,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<int> addWaypoint(WaypointsCompanion w) => into(waypoints).insert(w);

  Future<void> deleteWaypoint(int id) =>
      (delete(waypoints)..where((t) => t.id.equals(id))).go();

  Future<String?> readSetting(String key) async {
    final row = await (select(
      localSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String value) => into(localSettings)
      .insertOnConflictUpdate(
        LocalSettingsCompanion.insert(key: key, value: value),
      );

  /// Forgets every setting whose key starts with [prefix].
  Future<void> deleteSettings(String prefix) => (delete(
    localSettings,
  )..where((t) => t.key.substr(1, prefix.length).equals(prefix))).go();
}
