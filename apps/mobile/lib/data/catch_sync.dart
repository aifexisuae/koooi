import 'dart:math';

import 'package:drift/drift.dart' show Value;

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

/// Offline-first sync of one angler's diary.
///
/// 1. Push rows queued on the phone (`save_catch` with the row's client
///    uuid and last known version; `delete_catch` for deletions).
/// 2. Pull changes since the last pull (`list_my_catches`, `list_my_spots`).
///
/// The server decides; on a version conflict the server copy wins and is
/// pulled back.
class CatchSync {
  CatchSync({
    required this.db,
    required this.api,
    required this.ownerId,
    required this.locale,
  });

  final LocalDb db;
  final DiaryApi api;
  final String ownerId;
  final String locale;

  String get _catchesKey => 'sync.catches.$ownerId';
  String get _spotsKey => 'sync.spots.$ownerId';

  Future<SyncOutcome> run() async {
    var fullPull = false;
    try {
      for (final row in await db.unsyncedFor(ownerId)) {
        fullPull = await _push(row) || fullPull;
      }
      await _pullCatches(full: fullPull);
      await _pullSpots();
      return SyncOutcome.synced;
    } on Exception {
      return SyncOutcome.offline;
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
          baseVersion: row.serverVersion,
        ),
      );
      await db.updateDraft(
        row.id,
        CatchDraftsCompanion(
          serverId: Value(saved.id),
          serverVersion: Value(saved.version),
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

  Future<DateTime?> _since(String key) async {
    final v = await db.readSetting(key);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<void> _pullCatches({required bool full}) async {
    final since = full ? null : await _since(_catchesKey);
    final rows = await api.listMyCatches(locale, since);
    DateTime? latest = since;
    for (final r in rows) {
      if (latest == null || r.updatedAt.isAfter(latest)) latest = r.updatedAt;
      final local = await db.draftByClientUuid(ownerId, r.clientUuid);
      if (r.deleted) {
        if (local != null) await db.deleteDraft(local.id);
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
