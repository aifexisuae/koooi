import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/catch_photos.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../prototype/sample_data.dart';

enum EntrySource { sample, phone, synced, waiting }

/// One diary row: a sample catch, a guest draft saved on this phone, or a
/// signed-in angler's catch (synced, or waiting to sync).
class DiaryEntry {
  const DiaryEntry({
    required this.key,
    required this.speciesId,
    required this.caughtAt,
    required this.source,
    this.spotId,
    this.spotLabel,
    this.speciesName,
    this.weightKg,
    this.lengthCm,
    this.released = false,
    this.draftId,
    this.serverId,
    this.photoPath,
    this.bait,
    this.technique,
    this.depthM,
    this.tideState,
  });

  /// Catch details saved on the phone (schema 6).
  final String? bait;
  final String? technique;
  final double? depthM;
  final String? tideState;
  final String key;
  final String? speciesId;

  /// Sample spot id (guests) or the id of a private spot.
  final String? spotId;

  /// Name of the angler's private spot, when there is one.
  final String? spotLabel;

  /// Server name for species the phone has not cached yet.
  final String? speciesName;
  final DateTime caughtAt;
  final double? weightKg;
  final double? lengthCm;
  final bool released;
  final EntrySource source;

  /// Set for rows stored on the device.
  final int? draftId;

  /// The synced catch's id on the server.
  final String? serverId;

  /// The angler's own photo, kept on this phone.
  final String? photoPath;
  bool get onPhone => draftId != null;
}

final draftsProvider = StreamProvider<List<CatchDraft>>(
  (ref) => ref.watch(localDbProvider).watchDrafts(),
);

/// Signed in: the angler's own catches only. Guests: drafts on the phone
/// first (newest first), then the sample diary.
final diaryProvider = Provider<List<DiaryEntry>>((ref) {
  final drafts = ref.watch(draftsProvider).value ?? const [];
  if (ref.watch(realDataProvider)) {
    final uid = ref.watch(signedInUidProvider);
    final spots = {
      for (final s in ref.watch(mySpotsProvider).value ?? const <MySpot>[])
        s.id: s.label,
    };
    return [
      for (final d in drafts)
        if (d.ownerId == uid && !d.pendingDelete)
          DiaryEntry(
            key: 'd${d.id}',
            speciesId: d.speciesId,
            speciesName: d.speciesName,
            spotId: d.spotId,
            spotLabel: spots[d.spotId],
            caughtAt: d.caughtAt,
            weightKg: d.weightKg,
            lengthCm: d.lengthCm,
            released: d.released,
            draftId: d.id,
            serverId: d.serverId,
            photoPath: d.photoPath,
            bait: d.bait,
            technique: d.technique,
            depthM: d.depthM,
            tideState: d.tideState,
            source: d.syncState == 'synced'
                ? EntrySource.synced
                : EntrySource.waiting,
          ),
    ];
  }
  return [
    for (final d in drafts)
      if (d.ownerId == null)
        DiaryEntry(
          key: 'd${d.id}',
          speciesId: d.speciesId,
          spotId: d.spotId,
          caughtAt: d.caughtAt,
          weightKg: d.weightKg,
          lengthCm: d.lengthCm,
          released: d.released,
          draftId: d.id,
          photoPath: d.photoPath,
          bait: d.bait,
          technique: d.technique,
          depthM: d.depthM,
          tideState: d.tideState,
          source: EntrySource.phone,
        ),
    for (final c in SampleData.catches)
      DiaryEntry(
        key: c.id,
        speciesId: c.speciesId,
        spotId: c.spotId,
        caughtAt: c.caughtAt,
        weightKg: c.weightKg,
        lengthCm: c.lengthCm,
        released: c.released,
        source: EntrySource.sample,
      ),
  ];
});

/// Sample trips that ended with no catch (FR-05/FR-17 count these too).
const sampleZeroCatchTrips = 2;

/// Deletes a catch. Guest drafts go at once; a synced catch is queued so
/// the server deletion survives being offline.
Future<void> deleteEntry(WidgetRef ref, DiaryEntry entry) async {
  final db = ref.read(localDbProvider);
  final draft = await db.draftById(entry.draftId!);
  if (draft == null) return;
  unawaited(deleteCatchPhoto(draft.photoPath));
  // The trip may now have no catch left.
  if (draft.trackId != null) await db.queueTrack(draft.trackId!);
  if (draft.ownerId == null || draft.serverId == null) {
    await db.deleteDraft(draft.id);
    return;
  }
  await db.updateDraft(
    draft.id,
    const CatchDraftsCompanion(
      pendingDelete: Value(true),
      syncState: Value('pending'),
    ),
  );
  await ref.read(syncControllerProvider.notifier).sync();
}
