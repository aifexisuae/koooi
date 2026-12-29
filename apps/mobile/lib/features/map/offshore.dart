import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/map_tiles.dart';
import '../../data/nav.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Where the angler is now: live GPS, else the last one-off position.
({double lat, double lng})? currentPosition(WidgetRef ref) {
  final fix = ref.watch(navFixProvider).value;
  if (fix != null) return (lat: fix.lat, lng: fix.lng);
  return ref.watch(devicePositionProvider).value?.position;
}

/// Numbers in instruments stay left to right in every language.
const _ltr = TextDirection.ltr;

/// The live offshore readout at the bottom of the map: position, speed,
/// course, distance and bearing to the target, and the record, mark and
/// SOS buttons. Large type for reading on a moving boat in sun.
class OffshorePanel extends ConsumerStatefulWidget {
  const OffshorePanel({super.key});

  @override
  ConsumerState<OffshorePanel> createState() => _OffshorePanelState();
}

class _OffshorePanelState extends ConsumerState<OffshorePanel> {
  var _decimal = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final fix = ref.watch(navFixProvider).value;
    final rec = ref.watch(trackRecorderProvider);
    final target = ref.watch(navTargetProvider);
    final theme = Theme.of(context).textTheme;
    final big = theme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final small = theme.labelSmall?.copyWith(
      color: KoooiTokens.textMuted,
      letterSpacing: 0.4,
    );

    Widget stat(String label, String value, {Key? key}) => Expanded(
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: small, maxLines: 1),
          Text(value, style: big, textDirection: _ltr, maxLines: 1),
        ],
      ),
    );

    final position = fix == null
        ? l.navNoFix
        : _decimal
        ? formatDecimal(fix.lat, fix.lng)
        : '${formatDm(fix.lat, isLat: true)}\n${formatDm(fix.lng, isLat: false)}';

    final speed = fix?.speedKnots;
    final course = fix?.courseDeg;
    return Material(
      key: const Key('offshorePanel'),
      elevation: 6,
      color: KoooiTokens.colorWhite,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          KoooiTokens.space3,
          KoooiTokens.space4,
          KoooiTokens.space3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: const Key('navPosition'),
              borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
              onTap: () => setState(() => _decimal = !_decimal),
              onLongPress: fix == null
                  ? null
                  : () {
                      Clipboard.setData(
                        ClipboardData(text: formatDecimal(fix.lat, fix.lng)),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.copiedToClipboard)),
                      );
                    },
              child: Row(
                children: [
                  Icon(Icons.gps_fixed, color: p.primary, size: 20),
                  const SizedBox(width: KoooiTokens.space2),
                  Expanded(
                    child: Text(
                      position,
                      textDirection: _ltr,
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (fix?.accuracyM != null)
                    Text(
                      '±${fix!.accuracyM!.round()} m',
                      textDirection: _ltr,
                      style: small,
                    ),
                ],
              ),
            ),
            const Divider(height: KoooiTokens.space4),
            Row(
              children: [
                stat(
                  l.navSpeed,
                  speed == null ? '– kn' : '${speed.toStringAsFixed(1)} kn',
                  key: const Key('navSpeed'),
                ),
                stat(
                  l.navCourse,
                  course == null
                      ? '–'
                      : '${course.round().toString().padLeft(3, '0')}° ${compassPoint(course)}',
                  key: const Key('navCourse'),
                ),
                if (rec != null)
                  stat(
                    l.trackDistance,
                    '${(rec.distanceM / metresPerNm).toStringAsFixed(1)} nm',
                    key: const Key('trackDistance'),
                  ),
              ],
            ),
            if (target != null && fix != null) ...[
              const SizedBox(height: KoooiTokens.space2),
              _TargetRow(target: target, fix: fix),
            ],
            const SizedBox(height: KoooiTokens.space3),
            Row(
              children: [
                Expanded(
                  child: rec == null
                      ? FilledButton.tonalIcon(
                          key: const Key('trackStart'),
                          onPressed: () => ref
                              .read(trackRecorderProvider.notifier)
                              .start(_trackName(DateTime.now())),
                          icon: const Icon(Icons.fiber_manual_record),
                          label: Text(l.trackStart, maxLines: 1),
                        )
                      : FilledButton.icon(
                          key: const Key('trackStop'),
                          style: FilledButton.styleFrom(
                            backgroundColor: KoooiTokens.danger,
                          ),
                          onPressed: () async {
                            final id = rec.trackId;
                            final router = GoRouter.of(context);
                            await ref
                                .read(trackRecorderProvider.notifier)
                                .stop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l.trackSaved),
                                  action: SnackBarAction(
                                    label: l.tripSummaryTitle,
                                    onPressed: () => router.push('/trip/$id'),
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.stop),
                          label: Text(l.trackStop, maxLines: 1),
                        ),
                ),
                const SizedBox(width: KoooiTokens.space2),
                IconButton.filledTonal(
                  key: const Key('markSpot'),
                  tooltip: l.waypointMark,
                  onPressed: fix == null ? null : () => _mark(fix),
                  icon: const Icon(Icons.add_location_alt_outlined),
                ),
                const SizedBox(width: KoooiTokens.space2),
                FilledButton(
                  key: const Key('sosButton'),
                  style: FilledButton.styleFrom(
                    backgroundColor: KoooiTokens.danger,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onPressed: () => showSosSheet(context),
                  child: Text(
                    l.sosButton,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Language-neutral track name: the start date and time.
  String _trackName(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  Future<void> _mark(NavFix fix) async {
    final l = AppLocalizations.of(context);
    final db = ref.read(localDbProvider);
    final count = (ref.read(waypointsProvider).value ?? const []).length;
    await db.addWaypoint(
      WaypointsCompanion.insert(
        name: l.waypointDefaultName('${count + 1}'),
        lat: fix.lat,
        lng: fix.lng,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.waypointMarked)));
  }
}

/// Distance and bearing to the target, with an arrow turned to it
/// relative to the boat's course (or north when stopped).
class _TargetRow extends ConsumerWidget {
  const _TargetRow({required this.target, required this.fix});
  final NavTarget target;
  final NavFix fix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final metres = distanceM(fix.lat, fix.lng, target.lat, target.lng);
    final bearing = bearingDeg(fix.lat, fix.lng, target.lat, target.lng);
    final distance = metres < 1000
        ? '${metres.round()} m'
        : '${(metres / metresPerNm).toStringAsFixed(metres < 18520 ? 2 : 1)} nm';
    final relative = bearing - (fix.courseDeg ?? 0);
    return Container(
      key: const Key('navTarget'),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space2),
      decoration: BoxDecoration(
        color: p.blue50,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
      ),
      child: Row(
        children: [
          Transform.rotate(
            angle: relative * math.pi / 180,
            child: Icon(Icons.navigation, color: p.primary, size: 28),
          ),
          const SizedBox(width: KoooiTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.navTo(target.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$distance · ${bearing.round().toString().padLeft(3, '0')}° ${compassPoint(bearing)}',
                  textDirection: _ltr,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.navStop,
            icon: const Icon(Icons.close),
            onPressed: () => ref.read(navTargetProvider.notifier).set(null),
          ),
        ],
      ),
    );
  }
}

/// The share-my-location sheet: position in both forms, share by any app,
/// SMS or WhatsApp, the emergency numbers for where the phone is, and the
/// VHF reminder.
Future<void> showSosSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const SosSheet(),
);

class SosSheet extends ConsumerWidget {
  const SosSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final fix = ref.watch(navFixProvider).value;
    final at = currentPosition(ref);
    final opener = ref.read(linkOpenerProvider);
    final message = at == null
        ? null
        : l.sosMessage(
            '${formatDm(at.lat, isLat: true)}, ${formatDm(at.lng, isLat: false)}'
            ' (${formatDecimal(at.lat, at.lng)})',
            mapLink(at.lat, at.lng).toString(),
          );
    String service(String key) => switch (key) {
      'police' => l.sosPolice,
      'coastGuard' => l.sosCoastGuard,
      'nationalGuard' => l.sosNationalGuard,
      _ => l.sosEmergency,
    };
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('sosSheet'),
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          0,
          KoooiTokens.space4,
          KoooiTokens.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.sosTitle, style: theme.headlineSmall),
            const SizedBox(height: KoooiTokens.space3),
            if (at == null)
              Text(l.sosNoPosition)
            else ...[
              Container(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                decoration: BoxDecoration(
                  color: KoooiTokens.colorNeutral100,
                  borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (fix != null)
                      Text(
                        l.sosPositionAt(Fmt(context).time(fix.at.toLocal())),
                        style: theme.bodySmall,
                      ),
                    SelectableText(
                      '${formatDm(at.lat, isLat: true)}\n${formatDm(at.lng, isLat: false)}',
                      textDirection: _ltr,
                      style: theme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    SelectableText(
                      formatDecimal(at.lat, at.lng),
                      textDirection: _ltr,
                      style: theme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KoooiTokens.space3),
              FilledButton.icon(
                key: const Key('sosShare'),
                style: FilledButton.styleFrom(
                  backgroundColor: KoooiTokens.danger,
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: message, subject: l.sosTitle),
                ),
                icon: const Icon(Icons.share_location),
                label: Text(l.sosShare),
              ),
              const SizedBox(height: KoooiTokens.space2),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('sosSms'),
                      onPressed: () => opener(
                        Uri(scheme: 'sms', queryParameters: {'body': message}),
                      ),
                      icon: const Icon(Icons.sms_outlined),
                      label: Text(l.sosSms),
                    ),
                  ),
                  const SizedBox(width: KoooiTokens.space2),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('sosWhatsApp'),
                      onPressed: () =>
                          opener(Uri.https('wa.me', '/', {'text': message})),
                      icon: const Icon(Icons.chat_outlined),
                      label: Text(l.sosWhatsApp),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: KoooiTokens.space3),
            for (final n in emergencyNumbersAt(at?.lat, at?.lng))
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: KoooiTokens.space2,
                ),
                child: OutlinedButton.icon(
                  key: Key('sosCall-${n.number}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KoooiTokens.danger,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => opener(Uri(scheme: 'tel', path: n.number)),
                  icon: const Icon(Icons.call),
                  label: Text(l.sosCall(n.number, service(n.labelKey))),
                ),
              ),
            const SizedBox(height: KoooiTokens.space2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.settings_input_antenna, size: 20),
                const SizedBox(width: KoooiTokens.space2),
                Expanded(child: Text(l.sosVhf, style: theme.bodyMedium)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Map overlays: depth shading and sea marks.
Future<void> showLayersSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final l = AppLocalizations.of(context);
          final o = ref.watch(mapOverlaysProvider);
          final c = ref.read(mapOverlaysProvider.notifier);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.mapLayers,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SwitchListTile(
                  key: const Key('layerDepth'),
                  secondary: const Icon(Icons.water),
                  title: Text(l.mapLayerDepth),
                  subtitle: Text(l.mapLayerDepthNote),
                  value: o.depth,
                  onChanged: (_) => c.toggleDepth(),
                ),
                SwitchListTile(
                  key: const Key('layerSeamarks'),
                  secondary: const Icon(Icons.anchor),
                  title: Text(l.mapLayerSeamarks),
                  value: o.seamarks,
                  onChanged: (_) => c.toggleSeamarks(),
                ),
              ],
            ),
          );
        },
      ),
    );

/// Downloads the area on screen for use without a connection.
Future<void> showOfflineSheet(
  BuildContext context, {
  required double south,
  required double west,
  required double north,
  required double east,
  required double zoom,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => OfflineSheet(
    south: south,
    west: west,
    north: north,
    east: east,
    zoom: zoom,
  ),
);

class OfflineSheet extends ConsumerStatefulWidget {
  const OfflineSheet({
    super.key,
    required this.south,
    required this.west,
    required this.north,
    required this.east,
    required this.zoom,
  });
  final double south;
  final double west;
  final double north;
  final double east;
  final double zoom;

  @override
  ConsumerState<OfflineSheet> createState() => _OfflineSheetState();
}

class _OfflineSheetState extends ConsumerState<OfflineSheet> {
  (int, int)? _progress;
  var _cancel = false;
  int? _areas;

  int get _minZoom => math.max(0, math.min(widget.zoom.floor() - 2, 10));

  @override
  void initState() {
    super.initState();
    ref.read(offlineTileStoreProvider)?.areas().then((a) {
      if (mounted) setState(() => _areas = a.length);
    });
  }

  @override
  void dispose() {
    _cancel = true;
    super.dispose();
  }

  Future<void> _download(int maxZoom) async {
    final store = ref.read(offlineTileStoreProvider)!;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _progress = (0, 1));
    final client = http.Client();
    try {
      final failed = await store.download(
        client: client,
        south: widget.south,
        west: widget.west,
        north: widget.north,
        east: widget.east,
        minZoom: _minZoom,
        maxZoom: maxZoom,
        onProgress: (d, t) {
          if (mounted) setState(() => _progress = (d, t));
        },
        cancelled: () => _cancel,
      );
      if (_cancel) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(failed == 0 ? l.mapOfflineDone : l.mapOfflineFailed),
        ),
      );
      navigator.pop();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.mapOfflineFailed)));
      if (mounted) setState(() => _progress = null);
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(offlineTileStoreProvider);
    final maxZoom = bestMaxZoom(
      south: widget.south,
      west: widget.west,
      north: widget.north,
      east: widget.east,
      minZoom: _minZoom,
    );
    final tiles = maxZoom == null
        ? 0
        : countTiles(
            south: widget.south,
            west: widget.west,
            north: widget.north,
            east: widget.east,
            minZoom: _minZoom,
            maxZoom: maxZoom,
          );
    final progress = _progress;
    return SafeArea(
      child: Padding(
        key: const Key('offlineSheet'),
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          0,
          KoooiTokens.space4,
          KoooiTokens.space4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.mapOfflineTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: KoooiTokens.space2),
            Text(l.mapOfflineHint),
            const SizedBox(height: KoooiTokens.space3),
            if (store == null)
              Text(l.mapOfflineUnavailable)
            else if (maxZoom == null)
              Text(l.mapOfflineTooBig)
            else ...[
              Text(
                l.mapOfflineInfo('$tiles', '$maxZoom'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: KoooiTokens.space3),
              if (progress != null) ...[
                LinearProgressIndicator(
                  value: progress.$2 == 0 ? null : progress.$1 / progress.$2,
                ),
                const SizedBox(height: KoooiTokens.space1),
                Text(l.mapOfflineProgress('${progress.$1}', '${progress.$2}')),
                TextButton(
                  onPressed: () {
                    _cancel = true;
                    Navigator.of(context).pop();
                  },
                  child: Text(l.cancel),
                ),
              ] else
                FilledButton.icon(
                  key: const Key('offlineDownload'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => _download(maxZoom),
                  icon: const Icon(Icons.download_for_offline_outlined),
                  label: Text(l.mapOfflineDownload),
                ),
            ],
            if (store != null && (_areas ?? 0) > 0) ...[
              const Divider(height: KoooiTokens.space6),
              Text(l.mapOfflineAreas('$_areas')),
              TextButton.icon(
                onPressed: progress != null
                    ? null
                    : () async {
                        await store.deleteAll();
                        if (mounted) setState(() => _areas = 0);
                      },
                icon: const Icon(Icons.delete_outline),
                label: Text(l.mapOfflineDelete),
              ),
            ],
            const SizedBox(height: KoooiTokens.space2),
            Text(
              openFreeMapAttribution,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the tracks and marks list.
void openTracks(BuildContext context) => context.push('/tracks');

/// Re-exported for the map: a marker is a NavTarget too.
NavTarget waypointTarget(Waypoint w) => (name: w.name, lat: w.lat, lng: w.lng);
