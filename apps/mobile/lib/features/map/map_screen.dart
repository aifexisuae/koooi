import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../common/app_bar_actions.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../ui/brand.dart';
import 'kerala_outline.dart';
import 'live_map.dart';
import 'tile_map_view.dart';

/// Map (FR-02, FR-03): search in Malayalam or English, water-type filter,
/// shop layer, pins with details, list view. Sample outline map only.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String _query = '';
  WaterType? _water;
  bool _shops = false;
  bool _list = false;
  Spot? _selected;

  List<Spot> get _visible => SampleData.spots.where((s) {
    if (_water != null && s.water != _water) return false;
    if (_shops && !s.shop) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return s.name.en.toLowerCase().contains(q) ||
        s.name.ml.contains(_query) ||
        s.district.en.toLowerCase().contains(q) ||
        s.district.ml.contains(_query);
  }).toList();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!ref.watch(prototypeModeProvider) && flagOn(ref, 'map.osm_tiles')) {
      // Real builds: curated public places and the angler's own spots on
      // live tiles. Sample places stay in the prototype.
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          title: Text(l.tabMap),
          actions: [
            IconButton(
              tooltip: _list ? l.mapShowMap : l.mapShowList,
              icon: Icon(_list ? Icons.map_outlined : Icons.view_list),
              onPressed: () => setState(() => _list = !_list),
            ),
            ...commonAppBarActions(context),
          ],
        ),
        body: LiveMap(showList: _list),
      );
    }
    final spots = _visible;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tabMap),
        actions: [
          IconButton(
            tooltip: _list ? l.mapShowMap : l.mapShowList,
            icon: Icon(_list ? Icons.map_outlined : Icons.view_list),
            onPressed: () => setState(() => _list = !_list),
          ),
          ...commonAppBarActions(context),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              KoooiTokens.space4,
              KoooiTokens.space2,
              KoooiTokens.space4,
              0,
            ),
            child: TextField(
              key: const Key('mapSearch'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.mapSearchHint,
              ),
              onChanged: (v) => setState(() {
                _query = v.trim();
                _selected = null;
              }),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: KoooiTokens.space4,
                vertical: KoooiTokens.space2,
              ),
              children: [
                _chip(l.filterAll, _water == null && !_shops, () {
                  _water = null;
                  _shops = false;
                }),
                for (final w in [
                  WaterType.backwater,
                  WaterType.sea,
                  WaterType.reservoir,
                  WaterType.pond,
                ])
                  _chip(l.water(w), _water == w, () {
                    _water = _water == w ? null : w;
                  }),
                _chip(l.layerShops, _shops, () => _shops = !_shops),
              ],
            ),
          ),
          Expanded(
            child: spots.isEmpty
                ? ListView(
                    padding: const EdgeInsetsDirectional.all(
                      KoooiTokens.space4,
                    ),
                    children: [EmptyState(title: l.mapNoResults)],
                  )
                : _list
                ? _SpotList(spots: spots)
                : flagOn(ref, 'map.osm_tiles')
                ? Stack(
                    children: [
                      TileMapView(
                        pins: [
                          for (final s in spots)
                            MapPin(
                              id: s.id,
                              lat: s.lat,
                              lng: s.lng,
                              label: s.name.of(Localizations.localeOf(context)),
                              waterType: s.water.name,
                              private: s.private,
                              route: '/spot/${s.id}',
                            ),
                        ],
                        selectedId: _selected?.id,
                        onSelect: (p) => setState(
                          () => _selected = spots
                              .where((s) => s.id == p?.id)
                              .firstOrNull,
                        ),
                      ),
                      if (_selected != null)
                        PositionedDirectional(
                          start: KoooiTokens.space4,
                          end: KoooiTokens.space4,
                          bottom: KoooiTokens.space4,
                          child: _SpotCard(spot: _selected!),
                        ),
                    ],
                  )
                : _MapView(
                    spots: spots,
                    selected: _selected,
                    onSelect: (s) => setState(() => _selected = s),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: KoooiTokens.space2),
    child: FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() {
        onTap();
        _selected = null;
      }),
    ),
  );
}

class _MapView extends StatelessWidget {
  const _MapView({
    required this.spots,
    required this.selected,
    required this.onSelect,
  });
  final List<Spot> spots;
  final Spot? selected;
  final ValueChanged<Spot?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Stack(
      children: [
        // Maps are never mirrored for right-to-left languages (doc 04 §3).
        Directionality(
          textDirection: TextDirection.ltr,
          child: InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: AspectRatio(
                aspectRatio: mapAspect,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final size = box.biggest;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: () => onSelect(null),
                            child: CustomPaint(
                              painter: KeralaPainter(
                                water: context.palette.aqua100,
                                coast: context.palette.blue500,
                              ),
                            ),
                          ),
                        ),
                        for (final s in spots)
                          _Pin(
                            spot: s,
                            at: project(s.lat, s.lng, size),
                            selected: s == selected,
                            onTap: () => onSelect(s),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: KoooiTokens.space2,
          start: KoooiTokens.space4,
          end: KoooiTokens.space4,
          child: Text(
            l.mapSampleNote,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: KoooiTokens.textMuted),
          ),
        ),
        if (selected != null)
          PositionedDirectional(
            start: KoooiTokens.space4,
            end: KoooiTokens.space4,
            bottom: KoooiTokens.space4,
            child: _SpotCard(spot: selected!),
          ),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.spot,
    required this.at,
    required this.selected,
    required this.onTap,
  });
  final Spot spot;
  final Offset at;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const box = KoooiTokens.touchTargetMin;
    final colour = spot.private
        ? context.palette.secondary
        : context.palette.primary;
    return Positioned(
      left: at.dx - box / 2,
      top: at.dy - box,
      width: box,
      height: box,
      child: Semantics(
        button: true,
        label: spot.name.of(Localizations.localeOf(context)),
        child: InkResponse(
          key: Key('pin-${spot.id}'),
          onTap: onTap,
          child: Icon(
            spot.private ? Icons.lock : Icons.location_on,
            size: selected ? 40 : 32,
            color: selected ? KoooiTokens.danger : colour,
          ),
        ),
      ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return Card(
      elevation: 3,
      color: KoooiTokens.colorWhite,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              spot.name.of(locale),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              [
                spot.district.of(locale),
                l.water(spot.water),
                if (spot.private) l.privateSpot,
              ].join(' · '),
            ),
            const SizedBox(height: KoooiTokens.space2),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => context.push('/spot/${spot.id}'),
                child: Text(l.openSpot),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotList extends StatelessWidget {
  const _SpotList({required this.spots});
  final List<Spot> spots;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      itemCount: spots.length,
      separatorBuilder: (_, _) => const SizedBox(height: KoooiTokens.space2),
      itemBuilder: (context, i) {
        final s = spots[i];
        return Card(
          child: ListTile(
            leading: Icon(
              s.private ? Icons.lock_outline : Icons.place_outlined,
              color: context.palette.primary,
            ),
            title: Text(s.name.of(locale)),
            subtitle: Text(
              [
                s.district.of(locale),
                l.water(s.water),
                if (s.shop) l.spotShopNearby,
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/spot/${s.id}'),
          ),
        );
      },
    );
  }
}
