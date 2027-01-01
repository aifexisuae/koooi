import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../l10n/generated/app_localizations.dart';
import 'catch_sync.dart' show newClientUuid;
import 'data_providers.dart';
import 'device_location.dart';
import 'local_db.dart';
import 'map_tiles.dart';
import 'nav.dart';

/// Loads the vector map style (overridden in main.dart). The default keeps
/// the plain tile map, so tests never touch the network.
final mapStyleLoaderProvider = Provider<MapStyleLoader>(
  (ref) => const RasterMapStyleLoader(),
);

/// Saved offline map tiles; null where there is no file system (tests).
final offlineTileStoreProvider = Provider<OfflineTileStore?>((ref) => null);

/// The vector map style with labels in [lang]; null for the plain tile map
/// (tests) or when it can't load (first launch offline).
final mapStyleProvider = FutureProvider.family<vt.Style?, String>((
  ref,
  lang,
) async {
  final style = await ref.watch(mapStyleLoaderProvider).load(lang);
  ref.onDispose(() => style?.dispose());
  return style;
});

/// Whether GPS should keep running with the screen locked (while a track
/// is recording).
final backgroundGpsProvider = NotifierProvider<_Flag, bool>(_Flag.new);

class _Flag extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

/// Keeps trying when the GPS stream fails: at sea a cold start can take
/// minutes, and giving up would end a recording silently. A refusal stops
/// after a few tries, so the permission question isn't asked forever.
Duration? gpsRetry(int count, Object error) {
  final refused =
      error is LocationException &&
      (error.problem == LocationProblem.denied ||
          error.problem == LocationProblem.deniedForever);
  if (refused && count >= 5) return null;
  return Duration(seconds: count >= 5 ? 30 : 1 << count);
}

/// Live GPS while the map is open or a track is recording.
final navFixProvider = StreamProvider.autoDispose<NavFix>(retry: gpsRetry, (
  ref,
) {
  final background = ref.watch(backgroundGpsProvider);
  final locale = ref.read(localeProvider).value ?? const Locale('ml');
  return ref
      .watch(deviceLocationProvider)
      .watch(
        background: background,
        backgroundNotice: lookupAppLocalizations(locale).trackRecordingNotice,
      );
});

/// Where the angler is navigating to (a waypoint, a spot, the trip start).
typedef NavTarget = ({String name, double lat, double lng});

final navTargetProvider = NotifierProvider<NavTargetController, NavTarget?>(
  NavTargetController.new,
);

class NavTargetController extends Notifier<NavTarget?> {
  @override
  NavTarget? build() => null;
  void set(NavTarget? t) => state = t;
}

/// Map overlays the angler switched on.
typedef MapOverlays = ({bool depth, bool seamarks});

final mapOverlaysProvider =
    NotifierProvider<MapOverlaysController, MapOverlays>(
      MapOverlaysController.new,
    );

class MapOverlaysController extends Notifier<MapOverlays> {
  @override
  MapOverlays build() => (depth: false, seamarks: false);
  void set({required bool depth, required bool seamarks}) =>
      state = (depth: depth, seamarks: seamarks);
  void toggleDepth() => state = (depth: !state.depth, seamarks: state.seamarks);
  void toggleSeamarks() =>
      state = (depth: state.depth, seamarks: !state.seamarks);
}

/// Waypoints saved on the phone.
final waypointsProvider = StreamProvider<List<Waypoint>>(
  (ref) => ref.watch(localDbProvider).watchWaypoints(),
);

/// Recorded tracks on the phone, newest first.
final tracksProvider = StreamProvider<List<Track>>(
  (ref) => ref.watch(localDbProvider).watchTracks(),
);

/// A past track shown on the map.
final shownTrackProvider =
    NotifierProvider<ShownTrackController, List<({double lat, double lng})>>(
      ShownTrackController.new,
    );

class ShownTrackController extends Notifier<List<({double lat, double lng})>> {
  @override
  List<({double lat, double lng})> build() => const [];

  Future<void> show(int trackId) async {
    final pts = await ref.read(localDbProvider).pointsOf(trackId);
    state = [for (final p in pts) (lat: p.lat, lng: p.lng)];
  }

  void clear() => state = const [];
}

/// The track being recorded.
class Recording {
  const Recording({
    required this.trackId,
    required this.startedAt,
    required this.points,
    required this.distanceM,
  });
  final int trackId;
  final DateTime startedAt;
  final List<({double lat, double lng})> points;
  final double distanceM;
}

/// When a trip that was never ended was last active: its last GPS point or
/// photo, else its start.
DateTime lastSignOfLife(
  Track track,
  List<TrackPoint> points,
  List<TripPhoto> photos,
) => [
  track.startedAt,
  if (points.isNotEmpty) points.last.at,
  if (photos.isNotEmpty) photos.last.takenAt,
].reduce((a, b) => a.isAfter(b) ? a : b);

final trackRecorderProvider = NotifierProvider<TrackRecorder, Recording?>(
  TrackRecorder.new,
);

/// Fixes less accurate than this are not recorded.
const worstTrackAccuracyM = 50.0;

/// Records the route at sea: a point when the boat has moved 15 m or a
/// minute has passed, ignoring fixes worse than 50 m. Points are written
/// as they come, so a crash loses nothing already recorded.
class TrackRecorder extends Notifier<Recording?> {
  ProviderSubscription<AsyncValue<NavFix>>? _sub;
  NavFix? _last;
  DateTime? _listeningSince;

  static const _minMoveM = 15.0;
  static const _oldestFirstFix = Duration(seconds: 30);
  static const _maxGap = Duration(minutes: 1);
  static const _worstAccuracyM = worstTrackAccuracyM;

  @override
  Recording? build() {
    ref.onDispose(() => _sub?.close());
    return null;
  }

  Future<void> start(String name) async {
    if (state != null) return;
    final now = DateTime.now();
    // Signed in: the trip's times (never the route) go to the diary.
    final uid = ref.read(realDataProvider)
        ? ref.read(signedInUidProvider)
        : null;
    final id = await ref
        .read(localDbProvider)
        .startTrack(name, now, ownerId: uid, clientUuid: newClientUuid());
    _last = null;
    state = Recording(
      trackId: id,
      startedAt: now,
      points: const [],
      distanceM: 0,
    );
    _listen();
    _sync();
  }

  /// Sends the trip's times in the background; without a signal they wait
  /// on the phone for the next sync.
  void _sync() => unawaited(ref.read(syncControllerProvider.notifier).sync());

  /// Carries on with a trip that was cut short because the phone closed the
  /// app.
  Future<void> resume(Track track) async {
    if (state != null) return;
    final db = ref.read(localDbProvider);
    final pts = await db.pointsOf(track.id);
    if (state != null) return;
    await db.reopenTrack(track.id);
    final path = [for (final p in pts) (lat: p.lat, lng: p.lng)];
    _last = pts.isEmpty
        ? null
        : NavFix(lat: pts.last.lat, lng: pts.last.lng, at: pts.last.at);
    state = Recording(
      trackId: track.id,
      startedAt: track.startedAt,
      points: path,
      distanceM: pathLengthM(path),
    );
    _listen();
  }

  /// Saves a trip that was cut short, ending it at its last sign of life.
  Future<void> finishInterrupted(Track track) async {
    if (state?.trackId == track.id) return;
    final db = ref.read(localDbProvider);
    final pts = await db.pointsOf(track.id);
    final photos = await db.tripPhotosOf(track.id);
    await db.finishTrack(
      track.id,
      lastSignOfLife(track, pts, photos),
      pathLengthM([for (final p in pts) (lat: p.lat, lng: p.lng)]),
    );
    _sync();
  }

  void _listen() {
    _listeningSince = DateTime.now();
    ref.read(backgroundGpsProvider.notifier).set(true);
    // On the container, not `ref.listen`: Riverpod pauses a provider's own
    // subscriptions while no visible widget watches it, which stopped the
    // recording on every screen that doesn't show the trip.
    _sub = ref.container.listen(navFixProvider, (_, next) {
      final fix = next.value;
      if (fix != null) _add(fix);
    }, fireImmediately: true);
  }

  void _add(NavFix fix) {
    final rec = state;
    if (rec == null) return;
    if ((fix.accuracyM ?? 0) > _worstAccuracyM) return;
    // The phone hands over its last known position first, which can be hours
    // old: it is not part of this trip.
    final since = _listeningSince;
    if (since != null && fix.at.isBefore(since.subtract(_oldestFirstFix))) {
      return;
    }
    final last = _last;
    var step = 0.0;
    if (last != null) {
      step = distanceM(last.lat, last.lng, fix.lat, fix.lng);
      if (step < _minMoveM && fix.at.difference(last.at) < _maxGap) return;
    }
    _last = fix;
    unawaited(
      ref
          .read(localDbProvider)
          .addTrackPoint(
            TrackPointsCompanion.insert(
              trackId: rec.trackId,
              at: fix.at,
              lat: fix.lat,
              lng: fix.lng,
              speedMs: Value(fix.speedMs),
              courseDeg: Value(fix.courseDeg),
            ),
          ),
    );
    state = Recording(
      trackId: rec.trackId,
      startedAt: rec.startedAt,
      points: [...rec.points, (lat: fix.lat, lng: fix.lng)],
      distanceM: rec.distanceM + step,
    );
  }

  Future<void> stop() async {
    final rec = state;
    if (rec == null) return;
    _sub?.close();
    _sub = null;
    state = null;
    ref.read(backgroundGpsProvider.notifier).set(false);
    await ref
        .read(localDbProvider)
        .finishTrack(rec.trackId, DateTime.now(), rec.distanceM);
    _sync();
  }
}
