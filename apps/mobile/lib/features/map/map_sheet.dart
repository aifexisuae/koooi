import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/nav.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'offshore.dart';

/// What the map is being used for. One tap sets the layers that fit,
/// instead of a long list of switches; the layers button still fine-tunes.
enum MapMode { fishing, boating, weather }

final mapModeProvider = NotifierProvider<MapModeController, MapMode>(
  MapModeController.new,
);

class MapModeController extends Notifier<MapMode> {
  @override
  MapMode build() => MapMode.fishing;

  void select(MapMode mode) {
    state = mode;
    // Depth and sea marks belong to boating; the other two stay clear.
    final on = mode == MapMode.boating;
    ref.read(mapOverlaysProvider.notifier).set(depth: on, seamarks: on);
  }
}

/// Whether the angler's own private spots are drawn on the map.
final showMySpotsProvider = NotifierProvider<ShowMySpots, bool>(
  ShowMySpots.new,
);

class ShowMySpots extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool on) => state = on;
}

/// The pull-up sheet over the map. Pulled down, it keeps the record, mark
/// and SOS buttons (and the instruments during a trip) in reach.
class MapSheet extends ConsumerStatefulWidget {
  const MapSheet({super.key, this.selectedCard});

  /// The card of the tapped pin; it takes the place of the mode's rows.
  final Widget? selectedCard;

  @override
  ConsumerState<MapSheet> createState() => _MapSheetState();
}

class _MapSheetState extends ConsumerState<MapSheet> {
  var _open = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final mode = ref.watch(mapModeProvider);
    // A running trip or a target always shows the instruments.
    final underWay =
        ref.watch(trackRecorderProvider) != null ||
        ref.watch(navTargetProvider) != null;
    final selected = widget.selectedCard;
    return Material(
      key: const Key('mapSheet'),
      color: KoooiTokens.colorWhite,
      elevation: 8,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(KoooiTokens.radiusX2xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            KoooiTokens.space4,
            0,
            KoooiTokens.space4,
            KoooiTokens.space5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: _open ? l.mapSheetLess : l.mapSheetMore,
                excludeSemantics: true,
                onTap: () => setState(() => _open = !_open),
                child: GestureDetector(
                  key: const Key('mapSheetHandle'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _open = !_open),
                  onVerticalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v != 0) setState(() => _open = v < 0);
                  },
                  child: SizedBox(
                    height: 32,
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: KoooiTokens.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (selected != null) ...[
                selected,
                const SizedBox(height: KoooiTokens.space3),
              ] else if (_open) ...[
                Row(
                  spacing: KoooiTokens.space2,
                  children: [
                    for (final (m, icon, label) in [
                      (MapMode.fishing, Icons.phishing, l.mapModeFishing),
                      (
                        MapMode.boating,
                        Icons.sailing_outlined,
                        l.mapModeBoating,
                      ),
                      (MapMode.weather, Icons.air, l.mapModeWeather),
                    ])
                      Expanded(
                        child: _ModeButton(
                          key: Key('mapMode-${m.name}'),
                          icon: icon,
                          label: label,
                          selected: m == mode,
                          onTap: () =>
                              ref.read(mapModeProvider.notifier).select(m),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: KoooiTokens.space3),
                if (mode == MapMode.fishing) const _FishingRows(),
                if (mode == MapMode.weather) const _WeatherNow(),
              ],
              OffshorePanel(
                instruments:
                    underWay ||
                    (_open && selected == null && mode == MapMode.boating),
              ),
              if (_open && selected == null && mode == MapMode.boating)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: KoooiTokens.space2,
                  ),
                  child: Text(
                    l.mapLayerDepthNote,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.blue900),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.aqua100 : KoooiTokens.colorWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
          side: BorderSide(
            color: selected ? p.secondary : KoooiTokens.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: KoooiTokens.space2,
              horizontal: KoooiTokens.space1,
            ),
            child: Column(
              children: [
                Icon(icon, color: p.secondary),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The angler's own spots (on or off) and the way to recorded trips.
class _FishingRows extends ConsumerWidget {
  const _FishingRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final signedIn = ref.watch(realDataProvider);
    final spots = ref.watch(mySpotsProvider).value ?? const <MySpot>[];
    final tracks = ref.watch(tracksProvider).value ?? const <Track>[];
    return Column(
      children: [
        if (signedIn)
          SwitchListTile(
            key: const Key('showMySpots'),
            contentPadding: EdgeInsets.zero,
            secondary: Icon(Icons.lock_outline, color: p.secondary),
            title: Text(l.mapMySpots),
            subtitle: Text(l.mapMySpotsNote(spots.length)),
            value: ref.watch(showMySpotsProvider),
            onChanged: ref.read(showMySpotsProvider.notifier).set,
          ),
        ListTile(
          key: const Key('tracksButton'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.route_outlined, color: p.secondary),
          title: Text(l.tracksTitle),
          subtitle: tracks.isEmpty
              ? null
              : Text(
                  '${(tracks.first.distanceM / metresPerNm).toStringAsFixed(1)} nm · ${tracks.first.name}',
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openTracks(context),
        ),
        const SizedBox(height: KoooiTokens.space2),
      ],
    );
  }
}

/// Wind, waves, tide and air at the phone's position. One place only: the
/// app has no wind field to draw over the whole map.
class _WeatherNow extends ConsumerWidget {
  const _WeatherNow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final async = ref.watch(liveConditionsProvider);
    final c = async.value;
    if (c == null) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: KoooiTokens.space3,
        ),
        child: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Text(l.mapWeatherNone),
      );
    }
    final tide = c.tideStateAt(
      wallClockAt(
        ref.watch(nowProvider),
        ref.watch(phoneUtcOffsetProvider),
        c.utcOffset ?? ref.watch(phoneUtcOffsetProvider),
      ),
    );
    String n(double? v, String unit, [int d = 0]) =>
        v == null ? '–' : '${fmt.number(v, decimals: d)}$unit';
    final items = [
      (
        Icons.air,
        l.liveWind,
        fmt.spread(c.windKmh, c.windSpread, unit: ' km/h'),
      ),
      (
        Icons.waves,
        l.liveWaves,
        fmt.spread(c.waveM, c.waveSpread, decimals: 1, unit: ' m'),
      ),
      (Icons.swap_vert, l.mapTide, tide == null ? '–' : l.tideState(tide)),
      (Icons.thermostat, l.liveAir, n(c.tempC, ' °C')),
    ];
    return Column(
      key: const Key('mapWeather'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: KoooiTokens.space2,
          children: [
            for (final (icon, label, value) in items)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: context.palette.secondary),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        // Lowest first in Arabic too.
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: KoooiTokens.space2),
        Text(
          '${l.mapWeatherHere} ${c.attribution}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: KoooiTokens.space3),
      ],
    );
  }
}
