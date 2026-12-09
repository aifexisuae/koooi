import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/catch_sync.dart';
import '../../data/data_providers.dart';
import '../../data/device_location.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';

/// Real map (FR-02) with OpenStreetMap tiles, shown when the map.osm_tiles
/// flag is on. Signed-in anglers see their private spots (only they can)
/// and long-press to save a new one; the server derives the public locality.
class TileMapView extends ConsumerStatefulWidget {
  const TileMapView({
    super.key,
    required this.spots,
    required this.selected,
    required this.onSelect,
  });
  final List<Spot> spots;
  final Spot? selected;
  final ValueChanged<Spot?> onSelect;

  @override
  ConsumerState<TileMapView> createState() => _TileMapViewState();
}

class _TileMapViewState extends ConsumerState<TileMapView> {
  final _map = MapController();
  var _ready = false;
  var _centredOnMe = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// Moves the map to the phone's position (once automatically, then on tap).
  void _goToMe(DevicePosition at) {
    if (!_ready) return;
    _centredOnMe = true;
    _map.move(LatLng(at.lat, at.lng), 12);
  }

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
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final spots = widget.spots;
    final selected = widget.selected;
    final onSelect = widget.onSelect;
    final mine = ref.watch(mySpotsProvider).value ?? const [];
    final me = ref.watch(devicePositionProvider).value?.position;
    if (me != null && !_centredOnMe && _ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_centredOnMe) _goToMe(me);
      });
    }
    final palette = context.palette;
    return Directionality(
      // Maps are never mirrored for right-to-left languages (doc 04 §3).
      textDirection: TextDirection.ltr,
      child: FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: me == null
              ? const LatLng(10.1, 76.4)
              : LatLng(me.lat, me.lng),
          initialZoom: me == null ? 7.5 : 12,
          minZoom: 3,
          onMapReady: () {
            _ready = true;
            if (me != null) _centredOnMe = true;
          },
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
              if (me != null)
                Marker(
                  point: LatLng(me.lat, me.lng),
                  width: 22,
                  height: 22,
                  child: Container(
                    key: const Key('myPosition'),
                    decoration: BoxDecoration(
                      color: palette.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
            ],
          ),
          if (me != null)
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 32),
                child: FloatingActionButton.small(
                  key: const Key('locateMe'),
                  heroTag: 'locateMe',
                  tooltip: l.mapMyLocation,
                  onPressed: () => _goToMe(me),
                  child: const Icon(Icons.my_location),
                ),
              ),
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
