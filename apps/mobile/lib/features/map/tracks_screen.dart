import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/nav.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../trip/trip_screens.dart';

/// Recorded tracks and marked spots, kept on the phone: show one on the
/// map, navigate to a mark, export as GPX, or delete.
class TracksScreen extends ConsumerWidget {
  const TracksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final tracks = ref.watch(tracksProvider).value ?? const <Track>[];
    final marks = ref.watch(waypointsProvider).value ?? const <Waypoint>[];
    final recording = ref.watch(trackRecorderProvider)?.trackId;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tracksTitle),
      ),
      body: ListView(
        key: const Key('tracksList'),
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(l.tracksPrivateNote, style: theme.bodySmall),
          const SizedBox(height: KoooiTokens.space3),
          Text(l.tracksTitle, style: theme.titleMedium),
          if (tracks.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: KoooiTokens.space2,
              ),
              child: Text(l.tracksEmpty),
            ),
          for (final t in tracks)
            Card(
              child: ListTile(
                key: Key('track-${t.id}'),
                leading: Icon(Icons.route, color: context.palette.primary),
                title: Text(t.name, textDirection: TextDirection.ltr),
                subtitle: Text(
                  [
                    '${(t.distanceM / metresPerNm).toStringAsFixed(1)} nm',
                    if (t.endedAt != null)
                      _duration(t.endedAt!.difference(t.startedAt))
                    else if (t.id != recording)
                      l.trackUnfinished,
                  ].join(' · '),
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (a) => _trackAction(context, ref, t, a),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'summary',
                      child: Text(l.tripSummaryTitle),
                    ),
                    PopupMenuItem(value: 'show', child: Text(l.trackShow)),
                    PopupMenuItem(value: 'gpx', child: Text(l.trackExport)),
                    if (t.id != recording)
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l.trackDelete),
                      ),
                  ],
                ),
                onTap: () => _trackAction(context, ref, t, 'summary'),
              ),
            ),
          const SizedBox(height: KoooiTokens.space4),
          Text(l.waypointsTitle, style: theme.titleMedium),
          if (marks.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: KoooiTokens.space2,
              ),
              child: Text(l.waypointsEmpty),
            ),
          for (final w in marks)
            Card(
              child: ListTile(
                key: Key('mark-${w.id}'),
                leading: Icon(Icons.flag, color: context.palette.accent),
                title: Text(w.name),
                subtitle: Text(
                  '${formatDm(w.lat, isLat: true)}  ${formatDm(w.lng, isLat: false)}\n'
                  '${fmt.dateTime(w.createdAt)}',
                  textDirection: TextDirection.ltr,
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (a) async {
                    if (a == 'go') {
                      ref.read(navTargetProvider.notifier).set((
                        name: w.name,
                        lat: w.lat,
                        lng: w.lng,
                      ));
                      context.pop();
                    } else if (a == 'delete') {
                      await ref.read(localDbProvider).deleteWaypoint(w.id);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'go', child: Text(l.navNavigateHere)),
                    PopupMenuItem(value: 'delete', child: Text(l.trackDelete)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _duration(Duration d) =>
      '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')} h';

  Future<void> _trackAction(
    BuildContext context,
    WidgetRef ref,
    Track t,
    String action,
  ) async {
    final db = ref.read(localDbProvider);
    switch (action) {
      case 'show':
        await ref.read(shownTrackProvider.notifier).show(t.id);
        if (context.mounted) context.pop();
      case 'summary':
        await context.push('/trip/${t.id}');
      case 'delete':
        final photos = await db.tripPhotosOf(t.id);
        await db.deleteTrack(t.id);
        await deleteTripPhotoFiles(photos);
        await ref.read(syncControllerProvider.notifier).sync();
      case 'gpx':
        final pts = await db.pointsOf(t.id);
        final marks = ref.read(waypointsProvider).value ?? const <Waypoint>[];
        final gpx = buildGpx(
          name: 'Koooi ${t.name}',
          points: [
            for (final p in pts)
              (at: p.at, lat: p.lat, lng: p.lng, speedMs: p.speedMs),
          ],
          waypoints: [
            for (final w in marks) (name: w.name, lat: w.lat, lng: w.lng),
          ],
        );
        final dir = await getTemporaryDirectory();
        final file = File(
          '${dir.path}/koooi-${t.name.replaceAll(RegExp(r'[^0-9]'), '')}.gpx',
        );
        await file.writeAsString(gpx);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/gpx+xml')],
          ),
        );
    }
  }
}
