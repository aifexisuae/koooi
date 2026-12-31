import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/data_providers.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import '../../ui/brand.dart';
import 'map_sheet.dart';
import 'tile_map_view.dart';

/// Pins for the real map: published public places, then the angler's own
/// private spots (only they ever receive these).
final livePinsProvider = Provider<List<MapPin>>((ref) {
  final places = ref.watch(publicPlacesProvider).value ?? const [];
  final mine = ref.watch(realDataProvider)
      ? ref.watch(mySpotsProvider).value ?? const []
      : const [];
  return [
    for (final p in places)
      MapPin(
        id: 'place-${p.slug}',
        lat: p.lat,
        lng: p.lng,
        label: p.name,
        waterType: p.waterType,
        subtitle: p.districtName,
        route: '/place/${p.slug}',
      ),
    for (final s in mine)
      MapPin(
        id: 'mine-${s.id}',
        lat: s.lat,
        lng: s.lng,
        label: s.label,
        waterType: s.waterType ?? 'backwater',
        private: true,
        route: '/my-spot/${s.id}',
      ),
  ];
});

/// Water types offered as filters, in display order.
const _filters = ['backwater', 'river', 'sea', 'reservoir', 'lake'];

bool _matchesWater(String filter, String water) =>
    filter == water || (filter == 'backwater' && water == 'canal');

/// The live map (FR-02): search, water-type filter, public places and the
/// angler's private spots on real tiles, a list view, and a card per pin.
class LiveMap extends ConsumerStatefulWidget {
  const LiveMap({super.key});

  @override
  ConsumerState<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends ConsumerState<LiveMap> {
  String _query = '';
  String? _water;
  String? _selectedId;
  bool _list = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mine = ref.watch(showMySpotsProvider);
    final all = [
      for (final p in ref.watch(livePinsProvider))
        if (mine || _list || !p.private) p,
    ];
    final q = _query.toLowerCase();
    final pins = [
      for (final p in all)
        if ((_water == null || _matchesWater(_water!, p.waterType)) &&
            (q.isEmpty ||
                p.label.toLowerCase().contains(q) ||
                (p.subtitle?.toLowerCase().contains(q) ?? false)))
          p,
    ];
    final selected = pins.where((p) => p.id == _selectedId).firstOrNull;
    final search = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: KoooiTokens.space4,
          ),
          child: Material(
            elevation: 4,
            shadowColor: const Color(0x550F1B33),
            color: KoooiTokens.colorWhite,
            borderRadius: BorderRadius.circular(KoooiTokens.radiusX2xl),
            child: TextField(
              key: const Key('liveMapSearch'),
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                prefixIcon: const Icon(Icons.search),
                hintText: l.mapSearchHint,
                hintMaxLines: 1,
                suffixIcon: IconButton(
                  key: const Key('mapListToggle'),
                  tooltip: _list ? l.mapShowMap : l.mapShowList,
                  icon: Icon(_list ? Icons.map_outlined : Icons.view_list),
                  onPressed: () => setState(() => _list = !_list),
                ),
              ),
              onChanged: (v) => setState(() {
                _query = v.trim();
                _selectedId = null;
              }),
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: KoooiTokens.space4,
              vertical: KoooiTokens.space1,
            ),
            children: [
              _chip(l.filterAll, _water == null, () => _water = null),
              for (final w in _filters)
                _chip(
                  l.waterKey(w),
                  _water == w,
                  () => _water = _water == w ? null : w,
                ),
            ],
          ),
        ),
      ],
    );
    if (_list) {
      return SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: KoooiTokens.space2),
            search,
            Expanded(
              child: pins.isEmpty
                  ? ListView(
                      padding: const EdgeInsetsDirectional.all(
                        KoooiTokens.space4,
                      ),
                      children: [EmptyState(title: l.mapNoResults)],
                    )
                  : _PinList(pins: pins),
            ),
          ],
        ),
      );
    }
    final top = MediaQuery.paddingOf(context).top + KoooiTokens.space2;
    return Stack(
      children: [
        Positioned.fill(
          child: TileMapView(
            key: const Key('realMap'),
            pins: pins,
            topInset: top + 108,
            selectedId: _selectedId,
            onSelect: (p) => setState(() => _selectedId = p?.id),
            selectedCard: selected == null ? null : PinCard(pin: selected),
          ),
        ),
        PositionedDirectional(top: top, start: 0, end: 0, child: search),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: KoooiTokens.space2),
    child: FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() {
        onTap();
        _selectedId = null;
      }),
    ),
  );
}

/// Details of the tapped pin, shown in the map's sheet.
class PinCard extends ConsumerWidget {
  const PinCard({super.key, required this.pin});
  final MapPin pin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return KeyedSubtree(
      key: Key('pinCard-${pin.id}'),
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(pin.label, style: Theme.of(context).textTheme.titleMedium),
            Text(
              [
                if (pin.subtitle != null) pin.subtitle!,
                l.waterKey(pin.waterType),
                pin.private ? l.privateSpot : l.publicPlace,
              ].join(' · '),
            ),
            const SizedBox(height: KoooiTokens.space2),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: KoooiTokens.space2,
              children: [
                OutlinedButton.icon(
                  key: Key('navigate-${pin.id}'),
                  onPressed: () => ref.read(navTargetProvider.notifier).set((
                    name: pin.label,
                    lat: pin.lat,
                    lng: pin.lng,
                  )),
                  icon: const Icon(Icons.navigation_outlined),
                  label: Text(l.navNavigateHere),
                ),
                if (pin.route != null)
                  FilledButton(
                    onPressed: () => context.push(pin.route!),
                    child: Text(l.openSpot),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PinList extends StatelessWidget {
  const _PinList({required this.pins});
  final List<MapPin> pins;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      itemCount: pins.length,
      separatorBuilder: (_, _) => const SizedBox(height: KoooiTokens.space2),
      itemBuilder: (context, i) {
        final p = pins[i];
        return Card(
          child: ListTile(
            leading: Icon(
              p.private ? Icons.lock_outline : Icons.place_outlined,
              color: context.palette.primary,
            ),
            title: Text(p.label),
            subtitle: Text(
              [
                if (p.subtitle != null) p.subtitle!,
                l.waterKey(p.waterType),
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: p.route == null ? null : () => context.push(p.route!),
          ),
        );
      },
    );
  }
}
