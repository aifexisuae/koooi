import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/catch_photos.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/map_tiles.dart';
import '../../data/nav.dart';
import '../../data/nav_providers.dart';
import '../../data/recap_ground.dart';
import '../../data/trip_recap.dart';
import '../../data/video_encoder.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import 'recap_painter.dart';
import 'trip_screens.dart';

/// Loads the land and coast for the video; null (tests, no network) shows
/// the "needs internet" message.
final recapGroundLoaderProvider = Provider<RecapGroundLoader?>((ref) => null);

/// Opens the share sheet with the finished video (overridden in tests).
final shareVideoProvider = Provider<Future<void> Function(String path)>(
  (ref) => (path) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path, mimeType: 'video/mp4')]),
    );
  },
);

/// Folder for the video while it is made and shared.
final videoFolderProvider = Provider<Future<String> Function()>(
  (ref) =>
      () async => (await getTemporaryDirectory()).path,
);

/// Create a video story from a finished trip (flag trip.video): choose the
/// length and photos, watch it, then make the file and share it. Everything
/// is drawn on the phone; only map tiles are downloaded.
class RecapScreen extends ConsumerWidget {
  const RecapScreen({super.key, required this.trackId});
  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trip = ref.watch(tripDetailsProvider(trackId));
    final drafts = ref.watch(tripDraftsProvider);
    final t = trip.value;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.videoTitle),
      ),
      body: trip.isLoading || drafts.isLoading
          ? const Center(child: CircularProgressIndicator())
          : t == null || !flagOn(ref, 'trip.video')
          ? EmptyState(title: l.tripNotFound)
          : _RecapBody(trip: t, drafts: drafts.value ?? const []),
    );
  }
}

class _RecapBody extends ConsumerStatefulWidget {
  const _RecapBody({required this.trip, required this.drafts});
  final TripDetails trip;
  final List<CatchDraft> drafts;

  @override
  ConsumerState<_RecapBody> createState() => _RecapBodyState();
}

enum _Stage { loading, noMap, ready, making }

class _RecapBodyState extends ConsumerState<_RecapBody>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(seconds: defaultRecapLength),
  );
  late final DateTime _end;
  late final List<RoutePoint> _route;
  late final List<CatchDraft> _catches;
  late final List<String> _photoPaths;
  final _left = <String>{};
  final _images = <String, ui.Image>{};
  var _ground = const <GroundLayer>[];
  var _length = defaultRecapLength;
  var _stage = _Stage.loading;
  var _started = false;
  var _build = 0;
  RecapPainter? _painter;

  final _progress = ValueNotifier<double>(0);
  var _cancel = false;
  Completer<void>? _away;
  String? _file;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final t = widget.trip;
    _end = t.track.endedAt ?? lastSignOfLife(t.track, t.points, t.photos);
    _route = trimRouteEnds([
      for (final p in t.points)
        // Older recordings can begin with a position from before the trip.
        if (!p.at.isBefore(t.track.startedAt))
          (at: p.at, lat: p.lat, lng: p.lng),
    ]);
    _catches = catchesBetween(widget.drafts, t.track.startedAt, _end);
    _photoPaths = [
      for (final p in t.photos) p.path,
      for (final c in _catches) ?c.photoPath,
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || _route.length < 2) return;
    _started = true;
    unawaited(_loadMap());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancel = true;
    _away?.complete();
    _play.dispose();
    _progress.dispose();
    // While a video is being made, its last frame may still use these.
    if (_stage != _Stage.making) _freeImages();
    super.dispose();
  }

  void _freeImages() {
    for (final g in _ground) {
      g.dispose();
    }
    for (final i in _images.values) {
      i.dispose();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _away?.complete();
      _away = null;
    } else if (state != AppLifecycleState.inactive) {
      _away ??= Completer<void>();
    }
  }

  Future<void> _loadMap() async {
    setState(() => _stage = _Stage.loading);
    try {
      final loader = ref.read(recapGroundLoaderProvider);
      if (loader == null) throw Exception('no map');
      final geo = RecapGeometry(_route, const []);
      final ground = await loader.load(geo.frame, geo.half);
      if (!mounted) {
        for (final g in ground) {
          g.dispose();
        }
        return;
      }
      _ground = ground;
      await _rebuild();
    } on Object {
      if (mounted) setState(() => _stage = _Stage.noMap);
    }
  }

  /// Makes the story again after a change of length or photos.
  Future<void> _rebuild() async {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final locale = Localizations.localeOf(context);
    final species = ref.read(speciesCatalogueProvider);
    final track = widget.trip.track;
    final length = _length;
    final build = ++_build;
    final scenes = planRecap(
      route: _route,
      lengthS: length,
      moments: [
        for (final p in widget.trip.photos)
          if (!_left.contains(p.path))
            RecapMoment(
              at: p.takenAt,
              kind: RecapMomentKind.photo,
              photoPath: p.path,
              caption: fmt.time(p.takenAt),
            ),
        for (final c in _catches)
          RecapMoment(
            at: c.caughtAt,
            kind: RecapMomentKind.catchLogged,
            photoPath: _left.contains(c.photoPath) ? null : c.photoPath,
            caption:
                species[c.speciesId]?.common.of(locale) ??
                c.speciesName ??
                l.unknownSpecies,
          ),
      ],
    );
    for (final s in scenes) {
      final path = s.moment?.photoPath;
      if (path == null || _images.containsKey(path)) continue;
      final image = await _decode(path);
      if (!mounted || _images.containsKey(path)) {
        image?.dispose();
        if (!mounted) return;
        continue;
      }
      if (image != null) _images[path] = image;
    }
    // A newer choice is already being built.
    if (build != _build) return;
    final metres = track.endedAt == null
        ? pathLengthM([
            for (final p in widget.trip.points) (lat: p.lat, lng: p.lng),
          ])
        : track.distanceM;
    final story = RecapStory(
      route: _route,
      scenes: scenes,
      lengthS: length,
      duration: _end.difference(track.startedAt),
      distanceM: metres,
      ground: _ground,
      photos: _images,
      texts: (
        title: l.videoTripTitle,
        date: fmt.dateLong(track.startedAt),
        timeLabel: l.tripDuration,
        distanceLabel: l.tripDistance,
        catchesLabel: l.tripCatches,
        catches: '${_catches.length}',
        madeWith: l.videoMadeWith,
        attribution: openFreeMapAttribution,
        clock: tripClock,
        distance: (m) => '${fmt.number(m / 1000)} km',
      ),
    );
    setState(() {
      _painter = RecapPainter(story);
      _stage = _Stage.ready;
      _file = null;
      _play.duration = Duration(seconds: length);
    });
    unawaited(_play.forward(from: 0));
  }

  Future<ui.Image?> _decode(String path) async {
    final file = photoFile(path);
    // The file is gone; its moment shows only the caption.
    if (!file.existsSync()) return null;
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 900);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    } on Exception {
      return null; // Not a picture the phone can read.
    }
  }

  Future<void> _make() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final painter = _painter!;
    final share = ref.read(shareVideoProvider);
    if (_file case final path?) {
      await share(path);
      return;
    }
    _play.stop();
    _cancel = false;
    _progress.value = 0;
    setState(() => _stage = _Stage.making);
    var made = false;
    var failed = false;
    String? path;
    try {
      final folder = await ref.read(videoFolderProvider)();
      path = '$folder/koooi-trip-${widget.trip.track.id}.mp4';
      made = await renderVideo(
        encoder: ref.read(videoEncoderProvider),
        path: path,
        seconds: _length,
        size: recapSize,
        paint: painter.paint,
        onProgress: (p) {
          if (mounted) _progress.value = p;
        },
        cancelled: () => _cancel,
        onScreen: () async => _away?.future,
      );
    } on Object {
      failed = true;
    }
    if (!mounted) {
      _freeImages();
      return;
    }
    setState(() {
      _stage = _Stage.ready;
      if (made) _file = path;
    });
    if (failed) {
      messenger.showSnackBar(SnackBar(content: Text(l.videoFailed)));
    } else if (made) {
      await share(path!);
    }
  }

  void _change(VoidCallback f) {
    setState(f);
    unawaited(_rebuild());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    if (_route.length < 2) return EmptyState(title: l.videoTooShort);
    if (_stage == _Stage.noMap) {
      return EmptyState(
        title: l.videoNoMap,
        action: FilledButton(
          key: const Key('videoRetry'),
          onPressed: _loadMap,
          child: Text(l.videoRetry),
        ),
      );
    }
    final painter = _painter;
    if (painter == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: KoooiTokens.space3,
          children: [
            const CircularProgressIndicator(),
            Text(l.videoLoadingMap),
          ],
        ),
      );
    }
    final making = _stage == _Stage.making;
    return ListView(
      key: const Key('videoScreen'),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      children: [
        Center(child: _preview(painter, l, making)),
        const SizedBox(height: KoooiTokens.space4),
        if (making) ...[
          ValueListenableBuilder(
            valueListenable: _progress,
            builder: (context, p, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KoooiTokens.space2,
              children: [
                LinearProgressIndicator(value: p, minHeight: 8),
                Text(
                  l.videoMaking(Fmt(context).percent(p)),
                  key: const Key('videoProgress'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: KoooiTokens.space2),
          OutlinedButton(
            key: const Key('videoCancel'),
            onPressed: () => _cancel = true,
            child: Text(l.cancel),
          ),
        ] else ...[
          FilledButton.icon(
            key: const Key('videoMake'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(_file == null ? l.videoMake : l.videoShareAgain),
            onPressed: _make,
          ),
          const SizedBox(height: KoooiTokens.space4),
          GroupLabel(l.videoLength),
          const SizedBox(height: KoooiTokens.space2),
          SegmentedButton<int>(
            key: const Key('videoLength'),
            segments: [
              for (final s in recapLengths)
                ButtonSegment(value: s, label: Text(l.videoSeconds('$s'))),
            ],
            selected: {_length},
            onSelectionChanged: (s) => _change(() => _length = s.first),
          ),
          if (_photoPaths.isNotEmpty) ...[
            const SizedBox(height: KoooiTokens.space4),
            GroupLabel(l.videoPhotos),
            const SizedBox(height: KoooiTokens.space2),
            _photoStrip(l),
            const SizedBox(height: KoooiTokens.space2),
            Text(l.videoPhotosFit('${maxMomentsFor(_length)}'), style: small),
          ],
        ],
        const SizedBox(height: KoooiTokens.space4),
        Text(l.videoPrivacy, style: small),
      ],
    );
  }

  Widget _preview(RecapPainter painter, AppLocalizations l, bool making) =>
      Semantics(
        button: true,
        label: l.videoPreview,
        child: GestureDetector(
          key: const Key('videoPreview'),
          onTap: making
              ? null
              : () => setState(() {
                  if (_play.isAnimating) {
                    _play.stop();
                  } else {
                    _play.forward(from: _play.isCompleted ? 0 : null);
                  }
                }),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
            child: SizedBox(
              width: 270,
              height: 480,
              child: AnimatedBuilder(
                animation: _play,
                builder: (context, _) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _FramePainter(painter, _play)),
                    if (!_play.isAnimating && !making)
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          size: 72,
                          color: KoooiTokens.colorWhite,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _photoStrip(AppLocalizations l) => SizedBox(
    height: 96,
    child: ListView.separated(
      key: const Key('videoPhotos'),
      scrollDirection: Axis.horizontal,
      itemCount: _photoPaths.length,
      separatorBuilder: (_, _) => const SizedBox(width: KoooiTokens.space2),
      itemBuilder: (context, i) {
        final path = _photoPaths[i];
        final on = !_left.contains(path);
        return Semantics(
          button: true,
          selected: on,
          label: '${l.videoPhotos} ${i + 1}',
          child: GestureDetector(
            key: Key('videoPhoto$i'),
            onTap: () =>
                _change(() => on ? _left.add(path) : _left.remove(path)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
              child: Stack(
                children: [
                  Opacity(
                    opacity: on ? 1 : 0.4,
                    child: Image.file(
                      photoFile(path),
                      width: 96,
                      height: 96,
                      cacheWidth: 300,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 96,
                        height: 96,
                        color: KoooiTokens.colorNeutral100,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: Icon(
                      on ? Icons.check_circle : Icons.circle_outlined,
                      color: on
                          ? KoooiTokens.colorLeaf500
                          : KoooiTokens.colorNeutral900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.painter, this.play) : super(repaint: play);
  final RecapPainter painter;
  final AnimationController play;

  @override
  void paint(Canvas canvas, Size size) =>
      painter.paint(canvas, size, play.value * painter.story.lengthS);

  @override
  bool shouldRepaint(_FramePainter old) => old.painter != painter;
}
