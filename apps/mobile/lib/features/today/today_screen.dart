import 'dart:async';

import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/device_location.dart';
import '../../data/place_namer.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../prototype/sample_data.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import '../conditions/conditions_panel.dart';
import '../conditions/sky_card.dart';
import 'live_conditions_card.dart';
import 'place_label.dart';
import 'planner_state.dart';
import 'hour_timeline.dart';
import 'planner_widgets.dart';
import 'tide_scene.dart';
import 'today_cards.dart';
import '../trip/checklist_screens.dart';
import '../trip/trip_screens.dart';
import '../regulations/regulations_screen.dart';

/// Fishing Planner, the Plan tab (FR-04, planner spec v1.1): pick a day
/// and a place, see that day's forecast, feeding windows and tides, then
/// prepare. Today is just the first day. The route stays /today so old
/// links keep working.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  /// How often live weather, tides and the phone's position refresh while
  /// Today is open.
  static const refreshEvery = Duration(minutes: 30);

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Timer? _timer;
  Timer? _clock;
  AppLifecycleListener? _lifecycle;
  DateTime _lastRefresh = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(TodayScreen.refreshEvery, (_) => _refresh());
    // The time shown as "now" moves on, and catches up on coming back.
    _clock = Timer.periodic(
      const Duration(minutes: 1),
      (_) => ref.invalidate(nowProvider),
    );
    // Coming back to the app refreshes only if the data is a few minutes
    // old: closing a system dialog (permission, location accuracy) also
    // "resumes" the app and must not open the dialog again in a loop.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(nowProvider);
        if (DateTime.now().difference(_lastRefresh) >= _resumeGap) {
          _refresh();
        } else {
          _refreshIfMoved();
        }
      },
    );
  }

  static const _resumeGap = Duration(minutes: 5);

  /// Further than this from the last position counts as somewhere else. The
  /// place name is looked up to about 1 km.
  static const _movedKm = 1.0;
  bool _checkingMove = false;

  /// Coming back soon after the last refresh: refreshes only when the phone
  /// has moved, or can now be located when it couldn't be (location allowed
  /// in Settings). Reads the position without ever asking for permission, so
  /// it can't reopen a dialog whose closing resumed the app.
  Future<void> _refreshIfMoved() async {
    final before = ref.read(devicePositionProvider);
    if (_checkingMove || before.isLoading) return;
    _checkingMove = true;
    try {
      final at = await ref.read(deviceLocationProvider).currentIfAllowed();
      if (!mounted || at == null) return;
      final was = before.value?.position;
      if (was == null ||
          distanceKm(was.lat, was.lng, at.lat, at.lng) >= _movedKm) {
        await _refresh();
      }
    } finally {
      _checkingMove = false;
    }
  }

  /// How many of the chosen cards come before the fishing rules.
  static const _rulesAfter = 3;

  @override
  void dispose() {
    _timer?.cancel();
    _clock?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  /// Reads the position again; district and forecast follow from it.
  Future<void> _refresh() async {
    _lastRefresh = DateTime.now();
    ref.invalidate(devicePositionProvider);
    ref.invalidate(districtAtProvider);
    ref.invalidate(placeNameProvider);
    ref.invalidate(liveConditionsProvider);
    ref.invalidate(conditionsAtProvider);
    ref.invalidate(advisoriesProvider);
    ref.invalidate(regulationsHereProvider);
    await ref
        .read(liveConditionsProvider.future)
        .then<void>((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l = AppLocalizations.of(context);
    final now = ref.watch(plannerNowProvider);
    final fmt = Fmt(context);
    final c = ref.watch(plannerConditionsProvider).value;
    final live = c != null;
    final prototype = ref.watch(prototypeModeProvider);
    final sky = ref.watch(plannerPointProvider);
    final date = ref.watch(plannerDateProvider);
    final isToday = ref.watch(plannerDayOffsetProvider) == 0;
    final place = ref.watch(plannerPlaceProvider);
    final hasHours = c != null && hoursOn(c, date).isNotEmpty;
    final offset = ref.watch(plannerUtcOffsetProvider);
    // Only real builds list the angler's spots (the prototype shows samples).
    final mySpots = prototype || !ref.watch(realDataProvider)
        ? const <MySpot>[]
        : ref.watch(mySpotsProvider).value ?? const <MySpot>[];
    final cards =
        ref.watch(todayLayoutProvider).value?.visible ?? TodayCard.values;
    List<Widget> build(TodayCard card) => switch (card) {
      TodayCard.window => [
        _WindowCard(readings: cards.first == TodayCard.window),
      ],
      TodayCard.days => const [PlanDateStrip()],
      TodayCard.hours => [if (hasHours) const HourTimelineCard()],
      TodayCard.trip => [
        if (isToday) const TripTodayButton(),
        StartChecklistButton(
          label: isToday ? null : l.planChecklistForDay,
          note: l.planTripNote(
            fmt.date(date),
            // Saved with the checklist, so never finer than the district.
            place?.label ??
                ref.watch(locatedDistrictProvider).value?.name ??
                l.planMyLocation,
          ),
        ),
      ],
      TodayCard.outlook => const [PlanDayOutlook(showWarning: false)],
      TodayCard.forecast => [if (live && isToday) const LiveConditionsCard()],
      TodayCard.moon => [
        SkyCard(
          now: momentOn(date, now),
          lat: sky.lat,
          lng: sky.lng,
          utcOffset: offset,
        ),
      ],
      TodayCard.spots => [
        if (prototype) ...[
          GroupLabel(l.savedSpots),
          GroupedList(
            children: [
              for (final id in SampleConditions.savedSpotIds)
                _SpotTile(spotId: id),
            ],
          ),
        ] else if (mySpots.isNotEmpty) ...[
          GroupLabel(l.savedSpots),
          GroupedList(
            children: [
              for (final s in mySpots.take(5))
                GroupedTile(
                  key: Key('mySpot-${s.id}'),
                  icon: Icons.lock_outline,
                  tone: TileTone.blue,
                  title: s.label,
                  subtitle: l.mapSpotPrivateNote,
                  onTap: () => context.push('/my-spot/${s.id}'),
                ),
            ],
          ),
        ],
      ],
    };
    return KoooiHeroScaffold(
      onRefresh: _refresh,
      hero: TideHero(
        // The first card carries the readings, right under the picture.
        readings: cards.firstOrNull != TodayCard.window,
        leading: const KoooiLogo(),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: l.diary,
            onPressed: () => context.push('/diary'),
          ),
          const RegulationsButton(),
          ...commonAppBarActions(context),
        ],
        place: Row(
          children: [
            Flexible(
              child: place == null
                  ? const _HereLocationPill()
                  : _LocationPill(
                      place.label,
                      key: const Key('planPlacePill'),
                      icon: place.private
                          ? Icons.lock_outline
                          : Icons.place_outlined,
                      onTap: () => showPlacePicker(context),
                    ),
            ),
            IconButton(
              key: const Key('planChangePlace'),
              tooltip: l.planChangePlace,
              color: Colors.white,
              icon: const Icon(Icons.edit_location_alt_outlined),
              onPressed: () => showPlacePicker(context),
            ),
          ],
        ),
      ),
      children: [
        // Never pass another place's sea off as the one the angler is on.
        if (live && !prototype && place == null)
          if (ref.watch(forecastElsewhereProvider) case final e?)
            Container(
              key: const Key('forecastElsewhere'),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
              decoration: BoxDecoration(
                color: KoooiTokens.colorSun100,
                borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
              ),
              child: Row(
                spacing: KoooiTokens.space2,
                children: [
                  const Icon(
                    Icons.location_off_outlined,
                    color: KoooiTokens.warning,
                  ),
                  Expanded(
                    child: Text(
                      l.forecastElsewhere(
                        e.spot ?? (e.dubai ? l.placeDubai : l.placeKochi),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        // Safety first, whatever the person chose to show.
        if (PlanWarning.inForce(ref)) const PlanWarning(),
        if (ref.watch(advisoriesProvider).value?.isNotEmpty ?? false)
          const SafetyNotices(),
        ...cards.take(_rulesAfter).expand(build),
        const RegulationsBanner(),
        ...cards.skip(_rulesAfter).expand(build),
        // Sample advisory, weather and tides only explain the prototype;
        // real builds show live data or nothing.
        const PrototypeBanner(),
        if (prototype && isToday) _AdvisoryBanner(now: now),
        if (prototype && !live && isToday) const _WeatherCard(),
        if (prototype && !live && isToday) _TideCard(now: now),
        // Real builds always point to the official warnings.
        if (live || !prototype)
          OfficialAdvisoriesLink(lat: sky.lat, lng: sky.lng),
        if (live &&
            !cards.contains(TodayCard.outlook) &&
            !(isToday && cards.contains(TodayCard.forecast)))
          _Source(c),
        const CustomiseTodayButton(),
      ],
    );
  }
}

/// Where the forecast comes from, when the cards that say so are hidden: the
/// tide picture still uses it.
class _Source extends StatelessWidget {
  const _Source(this.c);
  final LiveConditions c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final at = c.sourceTime;
    return Text(
      [
        if (c.hasSpread) l.rangeNote,
        if (c.tides.isNotEmpty) l.liveTideNote,
        if (at != null) l.dataTime(Fmt(context).dateTime(at)),
        c.attribution,
      ].join('\n'),
      key: const Key('todaySource'),
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: KoooiTokens.textMuted),
    );
  }
}

/// Where Today is for: the name of the phone's place, or a tap-to-allow hint when
/// location is off. Before any position, the prototype keeps its sample
/// district.
class _HereLocationPill extends ConsumerWidget {
  const _HereLocationPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fix = ref.watch(devicePositionProvider).value;
    if (fix == null) {
      return _LocationPill(l.locationFinding);
    }
    final problem = fix.problem;
    if (problem == LocationProblem.unavailable) {
      // Never names a sample district on a real build.
      if (!ref.watch(prototypeModeProvider)) {
        return _LocationPill(
          l.locationNotFound,
          key: const Key('locationNotFound'),
          onTap: () => ref.invalidate(devicePositionProvider),
        );
      }
      return _LocationPill(
        l.nearDistrict(SampleConditions.homeDistrict.of(locale)),
      );
    }
    if (problem != null) {
      return _LocationPill(
        l.locationOffTap,
        key: const Key('locationOff'),
        onTap: () async {
          if (problem == LocationProblem.denied) {
            ref.invalidate(devicePositionProvider);
          } else {
            await ref.read(deviceLocationProvider).openSettings();
          }
        },
      );
    }
    return _LocationPill(
      herePlace(context, ref)?.text(l) ?? l.nearYou,
      key: const Key('locationHere'),
      icon: Icons.my_location,
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill(
    this.text, {
    super.key,
    this.onTap,
    this.icon = Icons.location_on,
  });
  final String text;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => onTap == null
      ? _pill()
      : InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
          child: _pill(),
        );

  Widget _pill() => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(
      KoooiTokens.space2,
      KoooiTokens.space1,
      KoooiTokens.space3,
      KoooiTokens.space1,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: KoooiTokens.space1),
        Flexible(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The first card, over the water: the next feeding window, counted from now
/// today and from the hour being looked at on a later day. Always there, so
/// the page does not jump while the tide scrolls past midnight.
class _WindowCard extends ConsumerWidget {
  const _WindowCard({required this.readings});

  /// Whether the hour's wind, waves, rain and air show here.
  final bool readings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isToday = ref.watch(plannerDayOffsetProvider) == 0;
    final point = ref.watch(plannerPointProvider);
    final showReadings =
        readings && ref.watch(plannerConditionsProvider).value != null;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NextWindow(
                now: ref.watch(
                  isToday ? plannerNowProvider : plannerMomentProvider,
                ),
                isToday: isToday,
                lat: point.lat,
                lng: point.lng,
                utcOffset: ref.watch(plannerUtcOffsetProvider),
              ),
              if (showReadings) ...[
                const Divider(height: KoooiTokens.space6),
                const HourReadings(onCard: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The feeding window on now, or the next one after [now]. Worked out on the phone from
/// the moon (no data sent).
class _NextWindow extends StatelessWidget {
  const _NextWindow({
    required this.now,
    required this.isToday,
    required this.lat,
    required this.lng,
    required this.utcOffset,
  });
  final DateTime now;
  final bool isToday;
  final double lat;
  final double lng;
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final windows = upcomingWindows(now, lat, lng, utcOffset);
    final current = isToday
        ? windows
              .where((w) => !now.isBefore(w.start) && now.isBefore(w.end))
              .firstOrNull
        : null;
    final next =
        current ?? windows.where((w) => w.start.isAfter(now)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final wait = next.start.difference(now).inMinutes;
    final badge = !isToday
        ? '${fmt.weekday(next.start)} ${fmt.date(next.start)}'
        : current != null
        ? l.windowUntil(fmt.time(next.end))
        : wait < 60
        ? l.planInMinutes(wait)
        : l.planInHours(wait ~/ 60, wait % 60);
    return Column(
      key: const Key('nextWindow'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          current != null ? l.windowOnNowTitle : l.nextWindowTitle,
          style: theme.bodyMedium?.copyWith(
            color: KoooiTokens.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${fmt.time(next.start)} – ${fmt.time(next.end)}',
            style: theme.headlineSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: KoooiTokens.space1),
        Wrap(
          spacing: KoooiTokens.space2,
          runSpacing: KoooiTokens.space1,
          children: [
            WindowKindTag(major: next.kind == WindowKind.major),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: KoooiTokens.space2 + 2,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: context.palette.accent,
                borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
              ),
              child: Text(
                badge,
                key: const Key('windowBadge'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: KoooiTokens.colorNeutral900,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AdvisoryBanner extends StatelessWidget {
  const _AdvisoryBanner({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final until = Fmt(context).date(now.add(const Duration(days: 1)));
    return Semantics(
      container: true,
      label: l.advisoryLabel,
      child: Container(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        decoration: BoxDecoration(
          color: KoooiTokens.colorSun100,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
          border: Border.all(color: KoooiTokens.colorSun200, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_rounded, color: KoooiTokens.warning),
            const SizedBox(width: KoooiTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: KoooiTokens.space2,
                    runSpacing: KoooiTokens.space1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l.advisoryLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: KoooiTokens.warning,
                        ),
                      ),
                      const SampleBadge(),
                    ],
                  ),
                  const SizedBox(height: KoooiTokens.space1),
                  Text(SampleConditions.advisory.of(locale)),
                  const SizedBox(height: KoooiTokens.space1),
                  Text(
                    l.advisorySource(SampleConditions.advisorySource, until),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.icon,
    required this.tone,
    required this.title,
    required this.child,
    this.sample = false,
  });
  final IconData icon;
  final TileTone tone;
  final String title;
  final Widget child;
  final bool sample;

  @override
  Widget build(BuildContext context) => SectionCard(
    icon: icon,
    tone: tone,
    title: title,
    trailing: sample ? const SampleBadge() : null,
    child: child,
  );
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    const stale = SampleConditions.weatherAgeMinutes > 60;
    return _CardShell(
      icon: Icons.wb_cloudy_outlined,
      tone: TileTone.sun,
      title: l.weatherCardTitle,
      sample: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${fmt.number(SampleConditions.tempC, decimals: 0)}°C',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 36, letterSpacing: -1),
              ),
              const SizedBox(width: KoooiTokens.space3),
              Expanded(child: Text(l.weatherPartlyCloudy)),
            ],
          ),
          const SizedBox(height: KoooiTokens.space1),
          Text(
            l.weatherWind(
              fmt.number(SampleConditions.windKmh, decimals: 0),
              SampleConditions.windDirection,
            ),
          ),
          Text(l.weatherRain(fmt.percent(SampleConditions.rainChance))),
          const SizedBox(height: KoooiTokens.space2),
          Text(
            l.updatedMinutesAgo(SampleConditions.weatherAgeMinutes),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (stale)
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  size: 16,
                  color: KoooiTokens.warning,
                ),
                const SizedBox(width: KoooiTokens.space1),
                Expanded(
                  child: Text(
                    l.staleWarning,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: KoooiTokens.warning),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TideCard extends StatelessWidget {
  const _TideCard({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    return _CardShell(
      icon: Icons.waves,
      tone: TileTone.aqua,
      title: l.tideCardTitle,
      sample: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.tideStation(SampleConditions.tideStation.of(locale)),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: KoooiTokens.space2),
          Wrap(
            spacing: KoooiTokens.space2,
            runSpacing: KoooiTokens.space2,
            children: [
              for (final (high, h, m, metres) in SampleConditions.tides)
                Container(
                  width: 72,
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: KoooiTokens.space3,
                  ),
                  decoration: BoxDecoration(
                    color: high
                        ? context.palette.aqua100
                        : KoooiTokens.colorNeutral100,
                    borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        high ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 18,
                      ),
                      Text(
                        high ? l.tideHigh : l.tideLow,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        fmt.time(DateTime(now.year, now.month, now.day, h, m)),
                      ),
                      Text('${fmt.number(metres, decimals: 2)} m'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotTile extends StatelessWidget {
  const _SpotTile({required this.spotId});
  final String spotId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final spot = SampleData.spotById(spotId);
    return GroupedTile(
      icon: spot.private ? Icons.lock_outline : Icons.place_outlined,
      tone: spot.private ? TileTone.slate : TileTone.blue,
      title: spot.name.of(locale),
      subtitle: [
        spot.district.of(locale),
        l.water(spot.water),
        if (spot.private) l.privateSpot,
      ].join(' · '),
      onTap: () => context.push('/spot/${spot.id}'),
    );
  }
}
