import 'dart:math';

import 'package:crypto/crypto.dart';

import 'package:drift/drift.dart' show Value;

import 'catch_photos.dart' show deleteCatchPhoto, photoFile;
import 'device_location.dart' show roundedArea;
import 'diary_api.dart';
import 'local_db.dart';

/// Random version 4 UUID, used as the idempotency key of a catch so a retry
/// after a dropped connection never creates a second row.
String newClientUuid([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

int? gramsFromKg(double? kg) => kg == null ? null : (kg * 1000).round();
int? mmFromCm(double? cm) => cm == null ? null : (cm * 10).round();

enum SyncOutcome { synced, offline }

CatchDetails detailsOf(CatchDraft row) => CatchDetails(
  hookSize: row.hookSize,
  technique: row.technique,
  depthM: row.depthM,
  waterTempC: row.waterTempC,
  tideState: row.tideState,
  weatherCode: row.weatherCode,
  airTempC: row.airTempC,
  windKmh: row.windKmh,
  windDirDeg: row.windDirDeg,
  waveM: row.waveM,
);

/// Reads a photo kept on the phone; null when it was removed.
typedef PhotoReader = Future<List<int>?> Function(String path);

Future<List<int>?> readPhotoFile(String path) async {
  final f = photoFile(path);
  return await f.exists() ? f.readAsBytes() : null;
}

String photoMimeType(String path) {
  final p = path.toLowerCase();
  if (p.endsWith('.png')) return 'image/png';
  if (p.endsWith('.webp')) return 'image/webp';
  if (p.endsWith('.heic')) return 'image/heic';
  return 'image/jpeg';
}

/// Offline-first sync of one angler's diary.
///
/// 1. Push trips (`save_trip`: times only, never the route), then catches
///    queued on the phone (`save_catch` with the row's client uuid and last
///    known version; `delete_catch` for deletions).
/// 2. Pull changes since the last pull (`list_my_catches`, `list_my_spots`).
///
/// The server decides; on a version conflict the server copy wins and is
/// pulled back. Catch details (tackle, water, weather) ride along while the
/// server's diary.catch_details flag is on; otherwise they stay on the phone.
class CatchSync {
  CatchSync({
    required this.db,
    required this.api,
    required this.ownerId,
    required this.locale,
    this.readPhoto = readPhotoFile,
  });

  final LocalDb db;
  final PhotoReader readPhoto;
  final DiaryApi api;
  final String ownerId;
  final String locale;

  String get _catchesKey => 'sync.catches.$ownerId';
  String get _spotsKey => 'sync.spots.$ownerId';

  /// Set once the server says details sync is off, for the rest of the run.
  bool _detailsOff = false;

  Future<SyncOutcome> run() async {
    var fullPull = false;
    try {
      await _pushTrips();
      for (final row in await db.unsyncedFor(ownerId)) {
        fullPull = await _push(row) || fullPull;
      }
      await _pushPhotos();
      final since = fullPull ? null : await _since(_catchesKey);
      await _pullCatches(since);
      await _pullDetails(since);
      await _pullSpots();
      return SyncOutcome.synced;
    } on Exception {
      return SyncOutcome.offline;
    }
  }

  /// Trips go first, so that their catches can name them. A trip the server
  /// refuses never holds up the catches; it is tried again next time.
  Future<void> _pushTrips() async {
    for (final t in await db.tracksToSync(ownerId)) {
      try {
        if (t.pendingDelete) {
          await api.deleteTrip(t.serverId!);
          await db.dropTrack(t.id);
          continue;
        }
        final catches = await db.catchesOfTrack(t.id);
        final id = await api.saveTrip(
          TripUpload(
            clientUuid: t.clientUuid!,
            startedAt: t.startedAt,
            endedAt: t.endedAt,
            zeroCatch: t.endedAt != null && catches.isEmpty,
          ),
        );
        // The trip may have ended, or been deleted, while this was sent.
        final now = await db.trackById(t.id);
        await db.updateTrack(
          t.id,
          TracksCompanion(
            serverId: Value(id),
            syncState: Value(
              now?.endedAt == t.endedAt && now?.pendingDelete == false
                  ? 'synced'
                  : 'pending',
            ),
          ),
        );
        // Catches that reached the server before their trip did.
        for (final c in catches) {
          if (c.tripId == id) continue;
          await db.updateDraft(
            c.id,
            CatchDraftsCompanion(
              tripId: Value(id),
              syncState: const Value('pending'),
            ),
          );
        }
      } on Exception {
        await db.updateTrack(
          t.id,
          const TracksCompanion(syncState: Value('failed')),
        );
      }
    }
  }

  /// Returns true when a conflict means the full diary must be pulled again.
  Future<bool> _push(CatchDraft row) async {
    if (row.pendingDelete) {
      if (row.serverId != null) await api.deleteCatch(row.serverId!);
      await db.deleteDraft(row.id);
      return false;
    }
    try {
      final saved = await api.saveCatch(
        CatchUpload(
          clientUuid: row.clientUuid!,
          caughtAt: row.caughtAt,
          speciesSlug: row.speciesId,
          weightG: gramsFromKg(row.weightKg),
          lengthMm: mmFromCm(row.lengthCm),
          bait: row.bait,
          story: row.note,
          released: row.released,
          spotId: row.spotId,
          waterType: row.waterType,
          area: row.areaLat == null || row.areaLng == null
              ? null
              : roundedArea((lat: row.areaLat!, lng: row.areaLng!)),
          tripId: row.tripId,
          baseVersion: row.serverVersion,
        ),
      );
      final version = await _pushDetails(row, saved.id, saved.version);
      await db.updateDraft(
        row.id,
        CatchDraftsCompanion(
          serverId: Value(saved.id),
          serverVersion: Value(version),
          syncState: const Value('synced'),
        ),
      );
      return false;
    } on SyncConflict {
      await db.updateDraft(
        row.id,
        const CatchDraftsCompanion(syncState: Value('synced')),
      );
      return true;
    } on Exception {
      await db.updateDraft(
        row.id,
        const CatchDraftsCompanion(syncState: Value('failed')),
      );
      rethrow;
    }
  }

  /// Sends the catch's details; returns the version the server now has.
  Future<int> _pushDetails(CatchDraft row, String id, int version) async {
    if (_detailsOff) return version;
    try {
      return await api.saveCatchDetails(id, version, detailsOf(row));
    } on DetailsOff {
      _detailsOff = true;
      return version;
    }
  }

  Future<void> _pullDetails(DateTime? since) async {
    if (_detailsOff) return;
    final List<RemoteCatchDetails> rows;
    try {
      rows = await api.listMyCatchDetails(since);
    } on DetailsOff {
      _detailsOff = true;
      return;
    }
    for (final r in rows) {
      final local = await db.draftByClientUuid(ownerId, r.clientUuid);
      if (local == null || local.syncState != 'synced') continue;
      final d = r.details;
      await db.updateDraft(
        local.id,
        CatchDraftsCompanion(
          hookSize: Value(d.hookSize),
          technique: Value(d.technique),
          depthM: Value(d.depthM),
          waterTempC: Value(d.waterTempC),
          tideState: Value(d.tideState),
          weatherCode: Value(d.weatherCode),
          airTempC: Value(d.airTempC),
          windKmh: Value(d.windKmh),
          windDirDeg: Value(d.windDirDeg),
          waveM: Value(d.waveM),
          serverVersion: Value(r.version),
        ),
      );
    }
  }

  /// Uploads photos of catches already on the server. One photo failing
  /// (file gone, upload refused) never blocks the rest of the sync; it is
  /// tried again next time.
  Future<void> _pushPhotos() async {
    for (final row in await db.photosToUpload(ownerId)) {
      try {
        final bytes = await readPhoto(row.photoPath!);
        if (bytes == null) {
          await db.updateDraft(
            row.id,
            const CatchDraftsCompanion(photoPath: Value(null)),
          );
          continue;
        }
        await api.uploadCatchPhoto(
          catchId: row.serverId!,
          clientUuid: row.photoClientUuid ?? row.clientUuid!,
          bytes: bytes,
          mimeType: photoMimeType(row.photoPath!),
          checksum: sha256.convert(bytes).toString(),
        );
        await db.updateDraft(
          row.id,
          const CatchDraftsCompanion(photoUploaded: Value(true)),
        );
      } on Exception {
        // Retried on the next sync.
      }
    }
  }

  Future<DateTime?> _since(String key) async {
    final v = await db.readSetting(key);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<void> _pullCatches(DateTime? since) async {
    final rows = await api.listMyCatches(locale, since);
    DateTime? latest = since;
    for (final r in rows) {
      if (latest == null || r.updatedAt.isAfter(latest)) latest = r.updatedAt;
      final local = await db.draftByClientUuid(ownerId, r.clientUuid);
      if (r.deleted) {
        if (local != null) {
          await db.deleteDraft(local.id);
          await deleteCatchPhoto(local.photoPath);
        }
        continue;
      }
      // A newer edit is still queued on the phone; it is pushed next time.
      if (local != null && local.syncState != 'synced') continue;
      final data = CatchDraftsCompanion(
        speciesId: Value(r.speciesSlug),
        speciesName: Value(r.speciesName),
        spotId: Value(r.spotId),
        caughtAt: Value(r.caughtAt.toLocal()),
        weightKg: Value(r.weightG == null ? null : r.weightG! / 1000),
        lengthCm: Value(r.lengthMm == null ? null : r.lengthMm! / 10),
        bait: Value(r.bait),
        note: Value(r.story),
        released: Value(r.released),
        waterType: Value(r.waterType),
        areaLat: Value(r.lat),
        areaLng: Value(r.lng),
        tripId: Value(r.tripId),
        clientUuid: Value(r.clientUuid),
        ownerId: Value(ownerId),
        serverId: Value(r.id),
        serverVersion: Value(r.version),
        syncState: const Value('synced'),
      );
      if (local == null) {
        await db.addDraft(data.copyWith(createdAt: Value(r.updatedAt)));
      } else {
        await db.updateDraft(local.id, data);
      }
    }
    if (latest != null) {
      await db.writeSetting(_catchesKey, latest.toUtc().toIso8601String());
    }
  }

  Future<void> _pullSpots() async {
    final since = await _since(_spotsKey);
    final rows = await api.listMySpots(since);
    DateTime? latest = since;
    for (final s in rows) {
      if (latest == null || s.updatedAt.isAfter(latest)) latest = s.updatedAt;
      if (s.deleted) {
        await db.deleteSpot(s.id);
      } else {
        await db.upsertSpot(
          MySpotsCompanion.insert(
            id: s.id,
            ownerId: ownerId,
            label: s.label,
            waterType: Value(s.waterType),
            lat: s.lat,
            lng: s.lng,
          ),
        );
      }
    }
    if (latest != null) {
      await db.writeSetting(_spotsKey, latest.toUtc().toIso8601String());
    }
  }

  /// Refreshes the species catalogue in every app language.
  Future<void> refreshCatalogue(List<String> locales) async {
    for (final l in locales) {
      final rows = await api.listSpecies(l);
      await db.replaceCatalogue(l, [
        for (final (i, s) in rows.indexed)
          CatalogueSpeciesCompanion.insert(
            slug: s.slug,
            locale: l,
            commonName: s.commonName,
            malayalamName: Value(s.malayalamName),
            scientificName: s.scientificName,
            habitat: s.habitat,
            sortOrder: i,
          ),
      ]);
    }
  }
}
