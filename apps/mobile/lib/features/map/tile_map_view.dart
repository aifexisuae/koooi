import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/catch_sync.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';

/// Real map (FR-02) with OpenStreetMap tiles, shown when the map.osm_tiles
/// flag is on. Signed-in anglers see their private spots (only they can)
/// and long-press to save a new one; the server derives the public locality.
class TileMapView extends ConsumerWidget {
  const TileMapView({
    super.key,
    required this.spots,
    required this.selected,
    required this.onSelect,
  });
  final List<Spot> spots;
  final Spot? selected;
  final ValueChanged<Spot?> onSelect;

  Future<void> _saveSpot(BuildContext context, WidgetRef ref, LatLng at) async {
    final l = AppLocalizations.of(context);
    final api = ref.read(conditionsApiProvider);
    if (api == null || !ref.read(realDataProvider)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.mapSignInToSave)));
      return;
    }
    final label = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.mapSaveSpotTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('spotLabel'),
              controller: label,
              autofocus: true,
              maxLength: 60,
              decoration: InputDecoration(labelText: l.mapSpotName),
            ),
            Text(l.mapSpotPrivateNote),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.mapSaveSpot),
          ),
        ],
      ),
    );
    final name = label.text.trim();
    label.dispose();
    if (!(ok ?? false) || name.isEmpty || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await api.saveSpot(
        clientUuid: newClientUuid(),
        label: name,
        lat: at.latitude,
        lng: at.longitude,
      );
      await ref.read(syncControllerProvider.notifier).sync();
      messenger.showSnackBar(SnackBar(content: Text(l.mapSpotSaved)));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.mapSpotNotSaved)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(mySpotsProvider).value ?? const [];
    final palette = context.palette;
    return Directionality(
      // Maps are never mirrored for right-to-left languages (doc 04 §3).
      textDirection: TextDirection.ltr,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: const LatLng(10.1, 76.4),
          initialZoom: 7.5,
          minZoom: 5,
          maxZoom: 17,
          onTap: (_, _) => onSelect(null),
          onLongPress: (_, at) => _saveSpot(context, ref, at),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.aifexis.koooi',
          ),
          MarkerLayer(
            markers: [
              for (final s in spots)
                Marker(
                  point: LatLng(s.lat, s.lng),
                  width: KoooiTokens.touchTargetMin,
                  height: KoooiTokens.touchTargetMin,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    key: Key('tilePin-${s.id}'),
                    onTap: () => onSelect(s),
                    child: Icon(
                      Icons.location_on,
                      size: s == selected ? 40 : 32,
                      color: s == selected
                          ? KoooiTokens.danger
                          : palette.primary,
                    ),
                  ),
                ),
              for (final p in mine)
                Marker(
                  point: LatLng(p.lat, p.lng),
                  width: KoooiTokens.touchTargetMin,
                  height: KoooiTokens.touchTargetMin,
                  alignment: Alignment.topCenter,
                  child: Tooltip(
                    message: p.label,
                    child: Icon(Icons.lock, size: 28, color: palette.secondary),
                  ),
                ),
            ],
          ),
          // Visible attribution, as the OpenStreetMap tile policy requires.
          const Align(
            alignment: Alignment.bottomRight,
            child: ColoredBox(
              color: Color(0xCCFFFFFF),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(
                    fontSize: 12,
                    color: KoooiTokens.colorNeutral900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
