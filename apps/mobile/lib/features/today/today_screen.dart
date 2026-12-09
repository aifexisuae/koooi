import 'dart:async';

import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/device_location.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../prototype/sample_data.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import 'live_conditions_card.dart';

/// Today (FR-04, doc 04 §4): saved spots, dated lunar windows, separate
/// weather and tide cards, an advisory banner and a quick log action.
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
  AppLifecycleListener? _lifecycle;
  DateTime _lastRefresh = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(TodayScreen.refreshEvery, (_) => _refresh());
    // Coming back to the app refreshes only if the data is a few minutes
    // old: closing a system dialog (permission, location accuracy) also
    // "resumes" the app and must not open the dialog again in a loop.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (DateTime.now().difference(_lastRefresh) >= _resumeGap) _refresh();
      },
    );
  }

  static const _resumeGap = Duration(minutes: 5);

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  /// Reads the position again; district and forecast follow from it.
  Future<void> _refresh() async {
    _lastRefresh = DateTime.now();
    ref.invalidate(devicePositionProvider);
    ref.invalidate(liveConditionsProvider);
    ref.invalidate(advisoriesProvider);
    await ref
        .read(liveConditionsProvider.future)
        .then<void>((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l = AppLocalizations.of(context);
    final now = ref.watch(nowProvider);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final live = ref.watch(liveConditionsProvider).value != null;
    final prototype = ref.watch(prototypeModeProvider);
    // Only real builds list the angler's spots (the prototype shows samples).
    final mySpots = prototype || !ref.watch(realDataProvider)
        ? const <MySpot>[]
        : ref.watch(mySpotsProvider).value ?? const <MySpot>[];
    return KoooiHeroScaffold(
      onRefresh: _refresh,
      hero: KoooiHero(
        leading: const KoooiLogo(),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: l.diary,
            onPressed: () => context.push('/diary'),
          ),
          ...commonAppBarActions(context),
        ],
        child: Column(
          key: const Key('todayHero'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.tabToday,
              style: theme.titleSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            Text(
              fmt.dateLong(now),
              style: theme.headlineMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: KoooiTokens.space3),
            const _HereLocationPill(),
          ],
        ),
      ),
      children: [
        _NextWindowCard(now: now),
        const LiveConditionsCard(),
        const PrototypeBanner(),
        // Sample advisory, weather and tides only explain the prototype;
        // real builds show live data or nothing.
        if (prototype) _AdvisoryBanner(now: now),
        _MoonCard(now: now),
        if (prototype && !live) const _WeatherCard(),
        if (prototype && !live) _TideCard(now: now),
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
                  onTap: () => context.go('/map'),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Where Today is for: the phone's district, "near you" abroad, or a
/// tap-to-allow hint when location is off. Before any position, the
/// prototype keeps its sample district.
class _HereLocationPill extends ConsumerWidget {
  const _HereLocationPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fix = ref.watch(devicePositionProvider).value;
    final district = ref.watch(locatedDistrictProvider).value;
    if (fix == null) {
      return _LocationPill(l.locationFinding);
    }
    final problem = fix.problem;
    if (problem == LocationProblem.unavailable) {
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
      district == null ? l.nearYou : l.nearDistrict(district.name),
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

/// The feeding window on now, or the next one today, as the first thing
/// on the screen. Worked out on the phone from the moon (no data sent).
class _NextWindowCard extends StatelessWidget {
  const _NextWindowCard({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final p = context.palette;
    final windows = [...feedingWindows(now)]
      ..sort((a, b) => a.start.compareTo(b.start));
    final current = windows
        .where((w) => !now.isBefore(w.start) && now.isBefore(w.end))
        .firstOrNull;
    final next =
        current ?? windows.where((w) => w.start.isAfter(now)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final major = next.kind == WindowKind.major;
    return Card(
      key: const Key('nextWindow'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Row(
          children: [
            IconTile(
              icon: current != null
                  ? Icons.phishing_rounded
                  : Icons.schedule_rounded,
              color: KoooiTokens.colorNeutral900,
              background: p.accent,
              size: 60,
            ),
            const SizedBox(width: KoooiTokens.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current != null ? l.windowOnNowTitle : l.nextWindowTitle,
                    style: theme.bodyMedium?.copyWith(
                      color: KoooiTokens.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    current != null
                        ? l.windowUntil(fmt.time(next.end))
                        : l.windowStartsAt(fmt.time(next.start)),
                    style: theme.titleLarge,
                  ),
                  const SizedBox(height: KoooiTokens.space1),
                  Wrap(
                    spacing: KoooiTokens.space2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _KindTag(major: major),
                      Text(
                        '${fmt.time(next.start)} – ${fmt.time(next.end)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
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

class _KindTag extends StatelessWidget {
  const _KindTag({required this.major});
  final bool major;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space2 + 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: major ? p.blue100 : p.aqua100,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
      ),
      child: Text(
        major ? l.windowMajor : l.windowMinor,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: major ? p.blue900 : p.aqua700,
        ),
      ),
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

class _MoonCard extends StatelessWidget {
  const _MoonCard({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final windows = feedingWindows(now);
    return _CardShell(
      icon: Icons.nightlight_round,
      tone: TileTone.blue,
      title: l.moonCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l.moon(moonPhase(now))} · ${l.moonLit(fmt.percent(moonIllumination(now)))}',
            style: const TextStyle(color: KoooiTokens.textMuted),
          ),
          const SizedBox(height: KoooiTokens.space2),
          for (final w in windows)
            _WindowRow(
              window: w,
              active: !now.isBefore(w.start) && now.isBefore(w.end),
            ),
          const SizedBox(height: KoooiTokens.space2),
          Text(
            l.moonApproximate,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: KoooiTokens.textMuted),
          ),
        ],
      ),
    );
  }
}

class _WindowRow extends StatelessWidget {
  const _WindowRow({required this.window, required this.active});
  final FeedingWindow window;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final major = window.kind == WindowKind.major;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: KoooiTokens.colorNeutral100)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _KindTag(major: major),
            ),
          ),
          Expanded(
            child: Text(
              '${fmt.time(window.start)} – ${fmt.time(window.end)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (active)
            Text(
              l.windowNow,
              style: const TextStyle(
                color: KoooiTokens.success,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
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
