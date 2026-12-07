import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/local_db.dart';
import '../../prototype/sample_data.dart';

/// One diary row: a draft saved on this phone or a sample catch.
class DiaryEntry {
  const DiaryEntry({
    required this.key,
    required this.speciesId,
    required this.spotId,
    required this.caughtAt,
    this.weightKg,
    this.lengthCm,
    this.released = false,
    this.draftId,
  });
  final String key;
  final String? speciesId;
  final String spotId;
  final DateTime caughtAt;
  final double? weightKg;
  final double? lengthCm;
  final bool released;

  /// Set for drafts stored on the device.
  final int? draftId;
  bool get onPhone => draftId != null;
}

final draftsProvider = StreamProvider<List<CatchDraft>>(
  (ref) => ref.watch(localDbProvider).watchDrafts(),
);

/// Drafts first (newest first), then the sample diary.
final diaryProvider = Provider<List<DiaryEntry>>((ref) {
  final drafts = ref.watch(draftsProvider).value ?? const [];
  return [
    for (final d in drafts)
      DiaryEntry(
        key: 'd${d.id}',
        speciesId: d.speciesId,
        spotId: d.spotId,
        caughtAt: d.caughtAt,
        weightKg: d.weightKg,
        lengthCm: d.lengthCm,
        released: d.released,
        draftId: d.id,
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
      ),
  ];
});

/// Sample trips that ended with no catch (FR-05/FR-17 count these too).
const sampleZeroCatchTrips = 2;
