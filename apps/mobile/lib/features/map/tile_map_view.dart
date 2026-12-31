import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/catch_sync.dart';
import '../../data/data_providers.dart';
import '../../data/device_location.dart';
import '../../data/local_db.dart';
import '../../data/map_tiles.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'map_sheet.dart';
import 'offshore.dart';

/// One marker on the real map: a public place or one of the angler's own
/// private spots (shown only to them).
class MapPin {
  const MapPin({
    required this.id,
    required this.lat,
    required this.lng,
    required this.label,
    required this.waterType,
    this.private = false,
    this.subtitle,
    this.route,
  });
  final String id;
  final double lat;
  final double lng;
  final String label;
  final String waterType;
  final bool private;
  final String? subtitle;

  /// Details page to open from the pin's card.
  final String? route;
}

/// Water types a spot can be saved as, as the server names them.
const spotWaterTypes = [
  'backwater',
  'river',
  'sea',
  'reservoir',
  'lake',
  'pond',
  'canal',
];

/// Real map (FR-02) with OpenStreetMap tiles, shown when the map.osm_tiles
/// flag is on. Long-press saves a private spot; the server derives the
/// public locality.
class TileMapView extends ConsumerStatefulWidget {
  const TileMapView({
    super.key,
    required this.pins,
    required this.selectedId,
    required this.onSelect,
    this.selectedCard,
    this.topInset = 0,
  });
  final List<MapPin> pins;
  final String? selectedId;
  final ValueChanged<MapPin?> onSelect;

  /// The card for the tapped pin, shown in the sheet.
  final Widget? selectedCard;

  /// Space covered by the search bar floating over the map.
  final double topInset;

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
    var water = 'backwater';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.mapSaveSpotTitle),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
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
              DropdownButtonFormField<String>(
                key: const Key('spotWater'),
                initialValue: water,
                decoration: InputDecoration(labelText: l.mapWaterType),
                items: [
                  for (final w in spotWaterTypes)
                    DropdownMenuItem(value: w, child: Text(l.waterKey(w))),
                ],
                onChanged: (w) => setState(() => water = w ?? water),
              ),
              const SizedBox(height: KoooiTokens.space2),
              Text(l.mapSpotPrivateNote),
            ],
          ),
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
        waterType: water,
      );
      await ref.read(syncControllerProvider.notifier).sync();
      messenger.showSnackBar(SnackBar(content: Text(l.mapSpotSaved)));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.mapSpotNotSaved)));
    }
  }

  /// Follows the boat: the map recentres on each fix until the angler
  /// moves the map by hand.
  var _follow = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pins = widget.pins;
    final onSelect = widget.onSelect;
    final lang = Localizations.localeOf(context).languageCode;
    final appDirection = Directionality.of(context);
    final style = ref.watch(mapStyleProvider(lang));
    final fix = ref.watch(navFixProvider).value;
    final me =
        (fix == null ? null : (lat: fix.lat, lng: fix.lng)) ??
        ref.watch(devicePositionProvider).value?.position;
    final overlays = ref.watch(mapOverlaysProvider);
    final rec = ref.watch(trackRecorderProvider);
    final shown = ref.watch(shownTrackProvider);
    final target = ref.watch(navTargetProvider);
    final marks = ref.watch(waypointsProvider).value ?? const <Waypoint>[];
    if (me != null && !_centredOnMe && _ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_centredOnMe) _goToMe(me);
      });
    }
    if (_follow && fix != null && _ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _follow) {
          _map.move(LatLng(fix.lat, fix.lng), _map.camera.zoom);
        }
      });
    }
    final palette = context.palette;
    final vector = style.value;
    LatLng ll(({double lat, double lng}) p) => LatLng(p.lat, p.lng);
    final hasStyle = vector != null;
    return Directionality(
      // Maps are never mirrored for right-to-left languages (doc 04 §3).
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: me == null
                  ? ll(ref.watch(fallbackPointProvider))
                  : LatLng(me.lat, me.lng),
              initialZoom: me == null ? 7.5 : 12,
              minZoom: 3,
              maxZoom: 18,
              backgroundColor: palette.aqua100,
              onMapReady: () {
                _ready = true;
                if (me != null) _centredOnMe = true;
              },
              onPositionChanged: (_, hasGesture) {
                if (hasGesture && _follow) setState(() => _follow = false);
              },
              onTap: (_, _) => onSelect(null),
              onLongPress: (_, at) => _saveSpot(context, ref, at),
            ),
            children: [
              if (hasStyle)
                vt.VectorTileLayer(
                  key: ValueKey('vector-$lang'),
                  theme: vector.theme,
                  tileProviders: vector.providers,
                  rasterSources: vector.rasterSources,
                  sprites: vector.sprites,
                  glyphs: vector.glyphs,
                )
              else if (!style.isLoading)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.aifexis.koooi',
                ),
              if (overlays.depth)
                TileLayer(
                  key: const Key('depthLayer'),
                  wmsOptions: WMSTileLayerOptions(
                    baseUrl: 'https://wms.gebco.net/mapserv?',
                    layers: const ['GEBCO_LATEST'],
                  ),
                  tileDisplay: const TileDisplay.fadeIn(),
                  userAgentPackageName: 'com.aifexis.koooi',
                  tileBuilder: (context, tile, _) =>
                      Opacity(opacity: 0.55, child: tile),
                ),
              if (overlays.seamarks)
                TileLayer(
                  key: const Key('seamarkLayer'),
                  urlTemplate:
                      'https://tiles.openseamap.org/seamark/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.aifexis.koooi',
                ),
              PolylineLayer(
                polylines: [
                  if (shown.length > 1)
                    Polyline(
                      points: [for (final p in shown) ll(p)],
                      strokeWidth: 4,
                      color: palette.secondary.withValues(alpha: 0.8),
                    ),
                  if (rec != null && rec.points.length > 1)
                    Polyline(
                      points: [for (final p in rec.points) ll(p)],
                      strokeWidth: 4,
                      color: KoooiTokens.danger,
                    ),
                  if (target != null && me != null)
                    Polyline(
                      points: [ll(me), LatLng(target.lat, target.lng)],
                      strokeWidth: 3,
                      color: palette.primary,
                      pattern: StrokePattern.dashed(segments: const [12, 8]),
                    ),
                ],
              ),
              if (fix?.accuracyM != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(fix!.lat, fix.lng),
                      radius: fix.accuracyM!,
                      useRadiusInMeter: true,
                      color: palette.primary.withValues(alpha: 0.12),
                      borderColor: palette.primary.withValues(alpha: 0.4),
                      borderStrokeWidth: 1,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final p in pins)
                    Marker(
                      point: LatLng(p.lat, p.lng),
                      width: KoooiTokens.touchTargetMin,
                      height: KoooiTokens.touchTargetMin,
                      child: Semantics(
                        button: true,
                        label: p.label,
                        child: GestureDetector(
                          key: Key('tilePin-${p.id}'),
                          onTap: () => onSelect(p),
                          child: _PinBadge(
                            private: p.private,
                            selected: p.id == widget.selectedId,
                          ),
                        ),
                      ),
                    ),
                  for (final w in marks)
                    Marker(
                      point: LatLng(w.lat, w.lng),
                      width: KoooiTokens.touchTargetMin,
                      height: KoooiTokens.touchTargetMin,
                      alignment: Alignment.topCenter,
                      child: Semantics(
                        button: true,
                        label: w.name,
                        child: GestureDetector(
                          key: Key('markPin-${w.id}'),
                          onTap: () => ref
                              .read(navTargetProvider.notifier)
                              .set(waypointTarget(w)),
                          child: Icon(
                            Icons.flag,
                            size: 30,
                            color: palette.accent,
                            shadows: const [
                              Shadow(blurRadius: 3, color: Colors.black45),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (me != null)
                    Marker(
                      point: LatLng(me.lat, me.lng),
                      width: 34,
                      height: 34,
                      child: _BoatMarker(courseDeg: fix?.courseDeg),
                    ),
                ],
              ),
              // Visible attribution, as the tile providers require.
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.only(top: widget.topInset),
                  child: ColoredBox(
                    color: const Color(0xCCFFFFFF),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        [
                          hasStyle
                              ? openFreeMapAttribution
                              : '© OpenStreetMap contributors',
                          if (overlays.depth) 'GEBCO',
                          if (overlays.seamarks) 'OpenSeaMap',
                        ].join(' · '),
                        style: const TextStyle(
                          fontSize: 10,
                          color: KoooiTokens.colorNeutral900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Map tools, top right.
          Positioned(
            top: widget.topInset + 28,
            right: 12,
            child: Column(
              children: [
                _MapTool(
                  key: const Key('mapLayersButton'),
                  icon: Icons.layers_outlined,
                  tooltip: l.mapLayers,
                  onPressed: () => showLayersSheet(context),
                ),
                _MapTool(
                  key: const Key('mapOfflineButton'),
                  icon: Icons.download_for_offline_outlined,
                  tooltip: l.mapOffline,
                  onPressed: () {
                    final b = _map.camera.visibleBounds;
                    showOfflineSheet(
                      context,
                      south: b.south,
                      west: b.west,
                      north: b.north,
                      east: b.east,
                      zoom: _map.camera.zoom,
                    );
                  },
                ),
                if (rec != null && rec.points.isNotEmpty)
                  _MapTool(
                    key: const Key('backToStart'),
                    icon: Icons.u_turn_left,
                    tooltip: l.navBackToStart,
                    onPressed: () => ref.read(navTargetProvider.notifier).set((
                      name: l.navTripStart,
                      lat: rec.points.first.lat,
                      lng: rec.points.first.lng,
                    )),
                  ),
                if (me != null)
                  _MapTool(
                    key: const Key('locateMe'),
                    icon: _follow ? Icons.navigation : Icons.my_location,
                    tooltip: l.mapMyLocation,
                    selected: _follow,
                    onPressed: () {
                      _goToMe(me);
                      setState(() => _follow = true);
                    },
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Directionality(
              // The sheet reads in the app language; only the map is LTR.
              textDirection: appDirection,
              child: MapSheet(selectedCard: widget.selectedCard),
            ),
          ),
        ],
      ),
    );
  }
}

/// The boat: a heading arrow while moving, a dot when still.
class _BoatMarker extends StatelessWidget {
  const _BoatMarker({this.courseDeg});
  final double? courseDeg;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (courseDeg == null) {
      return Center(
        child: Container(
          key: const Key('myPosition'),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: p.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
          ),
        ),
      );
    }
    return Transform.rotate(
      key: const Key('myPosition'),
      angle: courseDeg! * math.pi / 180,
      child: Icon(
        Icons.navigation,
        size: 34,
        color: p.primary,
        shadows: const [Shadow(blurRadius: 4, color: Colors.white)],
      ),
    );
  }
}

/// Round pin: a lock for the angler's own spots, a hook for public places.
class _PinBadge extends StatelessWidget {
  const _PinBadge({required this.private, required this.selected});
  final bool private;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final size = selected ? 44.0 : 36.0;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: selected
              ? KoooiTokens.danger
              : private
              ? p.secondary
              : p.primary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
        ),
        child: Icon(
          private ? Icons.lock : Icons.phishing,
          size: size * 0.5,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _MapTool extends StatelessWidget {
  const _MapTool({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? p.primary : KoooiTokens.colorWhite,
        shape: const CircleBorder(),
        elevation: 3,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: selected ? Colors.white : p.primary),
        ),
      ),
    );
  }
}
