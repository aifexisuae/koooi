import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/catch_photos.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/nav.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../community/live_community.dart';

/// Trip tracker (flag trip.tracker): record a fishing trip offline with the
/// phone's GPS, add photos pinned to the route, and see a summary at the
/// end. Built on the offshore track recorder: the route, its points and the
/// photos stay on the phone (private GPS is never sent to the server).

const _ltr = TextDirection.ltr;

/// Language-neutral default trip name: the start date and time.
String defaultTripName(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-'
    '${t.day.toString().padLeft(2, '0')} '
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// Hours and minutes, the same in every language (1:42).
String tripClock(Duration d) =>
    '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';

String _km(Fmt fmt, double m) => '${fmt.number(m / 1000)} km';

/// The trip entry on Today: start a trip, or go back to the one recording.
class TripTodayButton extends ConsumerWidget {
  const TripTodayButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!flagOn(ref, 'trip.tracker')) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final rec = ref.watch(trackRecorderProvider);
    final button = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      child: rec == null
          ? FilledButton.icon(
              key: const Key('tripStartEntry'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: KoooiTokens.colorSun400,
                foregroundColor: KoooiTokens.colorNeutral900,
              ),
              icon: const Icon(Icons.route_rounded),
              label: Text(l.tripStartEntry),
              onPressed: () => context.push('/trip'),
            )
          : FilledButton.icon(
              key: const Key('tripInProgress'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: KoooiTokens.danger,
              ),
              icon: const Icon(Icons.fiber_manual_record),
              label: Text(l.tripInProgress),
              onPressed: () => context.push('/trip/live'),
            ),
    );
    // Without these the summary could only be found from the map.
    final last = rec == null
        ? ref.watch(tracksProvider).value?.firstOrNull
        : null;
    if (last == null) return button;
    final cutShort = last.endedAt == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        button,
        GroupedList(
          children: [
            GroupedTile(
              key: const Key('lastTrip'),
              icon: cutShort ? Icons.warning_amber_rounded : Icons.route,
              tone: cutShort ? TileTone.sun : TileTone.blue,
              title: cutShort ? l.tripInterrupted : l.tripLast,
              subtitle: last.name,
              onTap: () => context.push('/trip/${last.id}'),
            ),
            GroupedTile(
              key: const Key('allTrips'),
              icon: Icons.history_rounded,
              tone: TileTone.slate,
              title: l.tripAll,
              onTap: () => context.push('/tracks'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Name the trip and start recording. Opens the live trip when one is
/// already recording.
class TripStartScreen extends ConsumerStatefulWidget {
  const TripStartScreen({super.key});

  @override
  ConsumerState<TripStartScreen> createState() => _TripStartScreenState();
}

class _TripStartScreenState extends ConsumerState<TripStartScreen> {
  late final TextEditingController _name;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: defaultTripName(DateTime.now()));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    final name = _name.text.trim().isEmpty
        ? defaultTripName(DateTime.now())
        : _name.text.trim();
    await ref.read(trackRecorderProvider.notifier).start(name);
    if (mounted) context.pushReplacement('/trip/live');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final recording = ref.watch(trackRecorderProvider) != null;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tripTitle),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('tripName'),
                    controller: _name,
                    decoration: InputDecoration(labelText: l.tripName),
                  ),
                  const SizedBox(height: KoooiTokens.space4),
                  Container(
                    padding: const EdgeInsetsDirectional.all(
                      KoooiTokens.space3,
                    ),
                    decoration: BoxDecoration(
                      color: KoooiTokens.colorLeaf100,
                      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.satellite_alt_outlined,
                          color: KoooiTokens.colorSuccess700,
                        ),
                        const SizedBox(width: KoooiTokens.space3),
                        Expanded(
                          child: Text(
                            l.tripOfflineNote,
                            style: theme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KoooiTokens.space4),
          FilledButton.icon(
            key: const Key('tripStart'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: KoooiTokens.colorSun400,
              foregroundColor: KoooiTokens.colorNeutral900,
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(recording ? l.tripInProgress : l.tripStartButton),
            onPressed: _busy
                ? null
                : recording
                ? () => context.pushReplacement('/trip/live')
                : _start,
          ),
          const SizedBox(height: KoooiTokens.space3),
          Text(l.tripPrivateNote, style: theme.bodySmall),
          if (ref.watch(realDataProvider)) ...[
            const SizedBox(height: KoooiTokens.space2),
            Text(l.tripTimesNote, style: theme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Catches logged on the phone between [from] and [to].
List<CatchDraft> catchesBetween(
  List<CatchDraft> all,
  DateTime from,
  DateTime to,
) => [
  for (final c in all)
    if (!c.pendingDelete &&
        !c.caughtAt.isBefore(from) &&
        !c.caughtAt.isAfter(to))
      c,
];

/// The trip being recorded: route, time, distance and the photo, catch
/// and end buttons. Works with no signal.
class TripLiveScreen extends ConsumerStatefulWidget {
  const TripLiveScreen({super.key});

  @override
  ConsumerState<TripLiveScreen> createState() => _TripLiveScreenState();
}

class _TripLiveScreenState extends ConsumerState<TripLiveScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _addPhoto(Recording rec) async {
    final l = AppLocalizations.of(context);
    final path = await ref.read(catchPhotoPickerProvider)(PhotoSource.camera);
    if (path == null) return;
    final fix = ref.read(navFixProvider).value;
    await ref
        .read(localDbProvider)
        .addTripPhoto(
          TripPhotosCompanion.insert(
            trackId: rec.trackId,
            path: path,
            takenAt: DateTime.now(),
            lat: Value(fix?.lat),
            lng: Value(fix?.lng),
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.tripPhotoAdded)));
    }
  }

  Future<void> _end(Recording rec) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.tripEndConfirm),
        content: Text(l.tripEndConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.tripKeepGoing),
          ),
          FilledButton(
            key: const Key('tripEndConfirm'),
            style: FilledButton.styleFrom(backgroundColor: KoooiTokens.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.tripEnd),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(trackRecorderProvider.notifier).stop();
    if (mounted) context.pushReplacement('/trip/${rec.trackId}');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final rec = ref.watch(trackRecorderProvider);
    final fix = ref.watch(navFixProvider).value;
    if (rec == null) {
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          title: Text(l.tripTitle),
        ),
        body: EmptyState(
          title: l.tripNotRecording,
          action: FilledButton(
            onPressed: () => context.pushReplacement('/trip'),
            child: Text(l.tripStartEntry),
          ),
        ),
      );
    }
    final photos =
        ref.watch(_tripPhotosProvider(rec.trackId)).value ??
        const <TripPhoto>[];
    final catches = catchesBetween(
      ref.watch(tripDraftsProvider).value ?? const [],
      rec.startedAt,
      DateTime.now(),
    );
    final elapsed = DateTime.now().difference(rec.startedAt);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tripTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: KoooiTokens.space3),
            child: Row(
              children: [
                const Icon(
                  Icons.fiber_manual_record,
                  color: KoooiTokens.colorCoral500,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(l.tripRecording),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        key: const Key('tripLive'),
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          TripRouteView(
            points: rec.points,
            photos: [
              for (final p in photos)
                if (p.lat != null && p.lng != null) (lat: p.lat!, lng: p.lng!),
            ],
            current: fix == null ? null : (lat: fix.lat, lng: fix.lng),
            emptyText: l.tripNoRoute,
          ),
          const SizedBox(height: KoooiTokens.space2),
          Text(
            fix?.accuracyM == null
                ? l.tripWaitingGps
                : [
                    '${l.tripGpsOk} ±${fix!.accuracyM!.round()} m',
                    // The time shows at once when the signal has been lost.
                    fmt.time(fix.at.toLocal()),
                    if (fix.accuracyM! > worstTrackAccuracyM) l.tripGpsWeak,
                  ].join(' · '),
            key: const Key('tripGps'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: KoooiTokens.space3),
          _StatRow(
            stats: [
              (l.tripTime, tripClock(elapsed), const Key('tripElapsed')),
              (l.tripDistance, _km(fmt, rec.distanceM), const Key('tripKm')),
              (l.tripPhotos, '${photos.length}', const Key('tripPhotoCount')),
              (l.tripCatches, '${catches.length}', const Key('tripCatchCount')),
            ],
          ),
          const SizedBox(height: KoooiTokens.space4),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('tripAddPhoto'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l.tripAddPhoto),
                  onPressed: () => _addPhoto(rec),
                ),
              ),
              const SizedBox(width: KoooiTokens.space2),
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const Key('tripLogCatch'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  icon: const Icon(Icons.phishing_outlined),
                  label: Text(l.tripLogCatch),
                  onPressed: () => context.go('/log'),
                ),
              ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          OutlinedButton(
            key: const Key('tripEnd'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: KoooiTokens.danger,
              side: const BorderSide(color: KoooiTokens.danger, width: 2),
            ),
            onPressed: () => _end(rec),
            child: Text(l.tripEnd),
          ),
          const SizedBox(height: KoooiTokens.space3),
          Text(l.tripPrivateNote, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

final tripDraftsProvider = StreamProvider<List<CatchDraft>>(
  (ref) => ref.watch(localDbProvider).watchDrafts(),
);

final _tripPhotosProvider = StreamProvider.family<List<TripPhoto>, int>(
  (ref, id) => ref.watch(localDbProvider).watchTripPhotos(id),
);

/// Everything the summary shows for one saved trip.
typedef TripDetails = ({
  Track track,
  List<TrackPoint> points,
  List<TripPhoto> photos,
});

final tripDetailsProvider = FutureProvider.autoDispose
    .family<TripDetails?, int>((ref, id) async {
      final db = ref.watch(localDbProvider);
      final track = await db.trackById(id);
      if (track == null) return null;
      return (
        track: track,
        points: await db.pointsOf(id),
        photos: await db.tripPhotosOf(id),
      );
    });

/// The point of [points] closest in time to [at] (to pin a catch, which
/// has no position of its own, onto the route).
({double lat, double lng})? pointAtTime(List<TrackPoint> points, DateTime at) {
  if (points.isEmpty) return null;
  var best = points.first;
  for (final p in points) {
    if (p.at.difference(at).abs() < best.at.difference(at).abs()) best = p;
  }
  return (lat: best.lat, lng: best.lng);
}

/// The end-of-trip summary: route with photo and catch pins, the numbers,
/// and the photos.
class TripSummaryScreen extends ConsumerWidget {
  const TripSummaryScreen({super.key, required this.trackId});
  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final trip = ref.watch(tripDetailsProvider(trackId));
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tripSummaryTitle),
      ),
      body: trip.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(title: l.tripNotFound),
        data: (t) {
          if (t == null) {
            return EmptyState(title: l.tripNotFound);
          }
          final recording =
              ref.watch(trackRecorderProvider)?.trackId == trackId;
          final cutShort = t.track.endedAt == null && !recording;
          final end =
              t.track.endedAt ??
              (recording
                  ? DateTime.now()
                  : lastSignOfLife(t.track, t.points, t.photos));
          final catches = catchesBetween(
            ref.watch(tripDraftsProvider).value ?? const [],
            t.track.startedAt,
            end,
          );
          final route = [for (final p in t.points) (lat: p.lat, lng: p.lng)];
          // The total is only saved when a trip ends.
          final metres = t.track.endedAt == null
              ? pathLengthM(route)
              : t.track.distanceM;
          return ListView(
            key: const Key('tripSummary'),
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            children: [
              Text(
                t.track.name,
                style: theme.headlineSmall,
                textDirection: _ltr,
              ),
              Text(fmt.dateTime(t.track.startedAt), style: theme.bodySmall),
              const SizedBox(height: KoooiTokens.space3),
              if (cutShort) ...[
                _InterruptedCard(track: t.track),
                const SizedBox(height: KoooiTokens.space3),
              ],
              TripRouteView(
                points: route,
                photos: [
                  for (final p in t.photos)
                    if (p.lat != null && p.lng != null)
                      (lat: p.lat!, lng: p.lng!),
                ],
                catches: [
                  for (final c in catches) ?pointAtTime(t.points, c.caughtAt),
                ],
                emptyText: l.tripNoRoute,
              ),
              const SizedBox(height: KoooiTokens.space3),
              _StatRow(
                stats: [
                  (
                    l.tripDuration,
                    tripClock(end.difference(t.track.startedAt)),
                    const Key('tripDuration'),
                  ),
                  (l.tripDistance, _km(fmt, metres), const Key('tripKm')),
                  (
                    l.tripPhotos,
                    '${t.photos.length}',
                    const Key('tripPhotoCount'),
                  ),
                  (
                    l.tripCatches,
                    '${catches.length}',
                    const Key('tripCatchCount'),
                  ),
                ],
              ),
              if (!recording && !cutShort) ...[
                const SizedBox(height: KoooiTokens.space3),
                _ShareTrip(
                  trackId: trackId,
                  photos: t.photos,
                  text: l.tripShareText(
                    tripClock(end.difference(t.track.startedAt)),
                    _km(fmt, metres),
                    '${catches.length}',
                  ),
                ),
              ],
              if (t.photos.isNotEmpty) ...[
                const SizedBox(height: KoooiTokens.space3),
                GroupLabel(l.tripPhotos),
                const SizedBox(height: KoooiTokens.space2),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    key: const Key('tripPhotoStrip'),
                    scrollDirection: Axis.horizontal,
                    itemCount: t.photos.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: KoooiTokens.space2),
                    itemBuilder: (context, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
                      child: Image.file(
                        photoFile(t.photos[i].path),
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 120,
                          height: 120,
                          color: KoooiTokens.colorNeutral100,
                          child: const Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (catches.isNotEmpty) ...[
                const SizedBox(height: KoooiTokens.space3),
                GroupLabel(l.tripCatches),
                GroupedList(
                  children: [
                    for (final c in catches)
                      ListTile(
                        leading: const Icon(Icons.phishing_outlined),
                        title: Text(
                          (c.speciesId == null
                                  ? null
                                  : ref
                                        .watch(
                                          speciesCatalogueProvider,
                                        )[c.speciesId!]
                                        ?.common
                                        .of(Localizations.localeOf(context))) ??
                              c.speciesName ??
                              l.unknownSpecies,
                        ),
                        subtitle: Text(fmt.time(c.caughtAt)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: KoooiTokens.space3),
              Text(l.tripPrivateNote, style: theme.bodySmall),
            ],
          );
        },
      ),
    );
  }
}

/// A trip the phone cut short: carry on, or save what there is.
class _InterruptedCard extends ConsumerWidget {
  const _InterruptedCard({required this.track});
  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(trackRecorderProvider) != null;
    return Card(
      key: const Key('tripInterrupted'),
      color: KoooiTokens.colorSun100,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KoooiTokens.space2,
          children: [
            Text(
              l.tripInterrupted,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l.tripInterruptedBody),
            FilledButton(
              key: const Key('tripFinish'),
              onPressed: () async {
                await ref
                    .read(trackRecorderProvider.notifier)
                    .finishInterrupted(track);
                ref.invalidate(tripDetailsProvider(track.id));
              },
              child: Text(l.tripFinish),
            ),
            // One recording at a time.
            if (!busy)
              OutlinedButton(
                key: const Key('tripResume'),
                onPressed: () async {
                  await ref.read(trackRecorderProvider.notifier).resume(track);
                  if (context.mounted) context.pushReplacement('/trip/live');
                },
                child: Text(l.tripResume),
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens the phone's share sheet (overridden in tests).
final shareTripProvider =
    Provider<Future<void> Function(String text, List<String> photos)>(
      (ref) => (text, photos) async {
        await SharePlus.instance.share(
          ShareParams(
            text: text,
            files: photos.isEmpty ? null : [for (final p in photos) XFile(p)],
          ),
        );
      },
    );

/// What to do with a finished trip: a Community post (the text, never the
/// route) or the phone's share sheet with the photos.
class _ShareTrip extends ConsumerWidget {
  const _ShareTrip({
    required this.trackId,
    required this.text,
    required this.photos,
  });
  final int trackId;
  final String text;
  final List<TripPhoto> photos;

  Future<void> _post(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (ref.read(signedInUidProvider) == null) {
      await context.push('/account');
      return;
    }
    if (!ref.read(liveCommunityProvider)) {
      messenger.showSnackBar(SnackBar(content: Text(l.communityOff)));
      return;
    }
    final posted = await composeStory(
      context,
      ref,
      text: text,
      note: l.tripShareNote,
    );
    if (posted) {
      messenger.showSnackBar(SnackBar(content: Text(l.communityStoryPosted)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Watched, so they are ready when the button is tapped.
    ref.watch(liveCommunityProvider);
    ref.watch(locatedDistrictProvider);
    return Card(
      key: const Key('tripShare'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KoooiTokens.space2,
          children: [
            Text(
              l.tripShareTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (flagOn(ref, 'trip.video'))
              FilledButton.icon(
                key: const Key('tripCreateVideo'),
                style: FilledButton.styleFrom(
                  backgroundColor: KoooiTokens.colorSun400,
                  foregroundColor: KoooiTokens.colorNeutral900,
                ),
                icon: const Icon(Icons.movie_creation_outlined),
                label: Text(l.videoCreate),
                onPressed: () => context.push('/trip/$trackId/video'),
              ),
            FilledButton.icon(
              key: const Key('tripPostCommunity'),
              icon: const Icon(Icons.forum_outlined),
              label: Text(l.tripShareCommunity),
              onPressed: () => _post(context, ref),
            ),
            OutlinedButton.icon(
              key: const Key('tripShareApps'),
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(l.tripShareApps),
              onPressed: () => ref.read(shareTripProvider)(text, [
                for (final p in photos)
                  if (photoFile(p.path) case final f when f.existsSync())
                    f.path,
              ]),
            ),
            Text(
              l.tripShareIntro,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stats});
  final List<(String, String, Key)> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: KoooiTokens.space2),
          Expanded(
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats[i].$1,
                      style: theme.labelSmall?.copyWith(
                        color: KoooiTokens.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        stats[i].$2,
                        key: stats[i].$3,
                        textDirection: _ltr,
                        style: theme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

typedef LatLng = ({double lat, double lng});

/// The route drawn on a plain water background, scaled to fit, with photo
/// pins (squares) and catch pins (circles). Needs no map tiles, so it works
/// offline and never reveals more than the shape of the trip.
class TripRouteView extends StatelessWidget {
  const TripRouteView({
    super.key,
    required this.points,
    this.photos = const [],
    this.catches = const [],
    this.current,
    required this.emptyText,
  });
  final List<LatLng> points;
  final List<LatLng> photos;
  final List<LatLng> catches;
  final LatLng? current;
  final String emptyText;

  @override
  Widget build(BuildContext context) => ClipRRect(
    key: const Key('tripRoute'),
    borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
    child: Container(
      height: 260,
      color: KoooiTokens.colorBlue100,
      child: points.isEmpty && current == null
          ? Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                child: Text(emptyText, textAlign: TextAlign.center),
              ),
            )
          : CustomPaint(
              size: Size.infinite,
              painter: TripRoutePainter(
                points: points,
                photos: photos,
                catches: catches,
                current: current,
                line: context.palette.primary,
              ),
            ),
    ),
  );
}

class TripRoutePainter extends CustomPainter {
  TripRoutePainter({
    required this.points,
    required this.photos,
    required this.catches,
    required this.current,
    required this.line,
  });
  final List<LatLng> points;
  final List<LatLng> photos;
  final List<LatLng> catches;
  final LatLng? current;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...points, ...photos, ...catches, ?current];
    if (all.isEmpty) return;
    var minLat = all.first.lat, maxLat = all.first.lat;
    var minLng = all.first.lng, maxLng = all.first.lng;
    for (final p in all) {
      minLat = math.min(minLat, p.lat);
      maxLat = math.max(maxLat, p.lat);
      minLng = math.min(minLng, p.lng);
      maxLng = math.max(maxLng, p.lng);
    }
    // Equirectangular: shrink longitude by cos(latitude) so shapes keep
    // their proportions; a small trip is shown at least 200 m across.
    final k = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    const minSpanDeg = 200 / 111320;
    final spanX = math.max((maxLng - minLng) * k, minSpanDeg);
    final spanY = math.max(maxLat - minLat, minSpanDeg);
    const pad = 24.0;
    final scale = math.min(
      (size.width - 2 * pad) / spanX,
      (size.height - 2 * pad) / spanY,
    );
    final cx = (minLng + maxLng) / 2, cy = (minLat + maxLat) / 2;
    Offset at(LatLng p) => Offset(
      size.width / 2 + (p.lng - cx) * k * scale,
      size.height / 2 - (p.lat - cy) * scale,
    );

    if (points.length > 1) {
      final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
      for (final p in points.skip(1)) {
        final o = at(p);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final white = Paint()..color = KoooiTokens.colorWhite;
    if (points.isNotEmpty) {
      final s = at(points.first);
      canvas.drawCircle(s, 8, white);
      canvas.drawCircle(s, 5.5, Paint()..color = KoooiTokens.colorLeaf500);
    }
    for (final c in catches) {
      final o = at(c);
      canvas.drawCircle(o, 10, white);
      canvas.drawCircle(o, 7, Paint()..color = KoooiTokens.colorCoral500);
    }
    for (final p in photos) {
      final r = Rect.fromCenter(center: at(p), width: 16, height: 14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.inflate(2.5), const Radius.circular(4)),
        Paint()..color = KoooiTokens.colorNeutral900,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(3)),
        white,
      );
    }
    if (current != null) {
      final o = at(current!);
      canvas.drawCircle(o, 16, Paint()..color = line.withValues(alpha: 0.25));
      canvas.drawCircle(o, 8, white);
      canvas.drawCircle(o, 5.5, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(TripRoutePainter old) =>
      old.points != points ||
      old.photos != photos ||
      old.catches != catches ||
      old.current != current;
}

/// Removes a trip's photo files from the phone (after the trip is deleted).
Future<void> deleteTripPhotoFiles(List<TripPhoto> photos) async {
  for (final p in photos) {
    await deleteCatchPhoto(p.path);
  }
}
