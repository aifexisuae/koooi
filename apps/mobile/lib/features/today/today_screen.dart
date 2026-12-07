import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import 'live_conditions_card.dart';

/// Today (FR-04, doc 04 §4): saved spots, dated lunar windows, separate
/// weather and tide cards, an advisory banner and a quick log action.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(nowProvider);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabToday),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: l.diary,
            onPressed: () => context.push('/diary'),
          ),
          ...commonAppBarActions(context),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => context.go('/log'),
        icon: const Icon(Icons.add),
        label: Text(l.logCatchCta),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          KoooiTokens.space2,
          KoooiTokens.space4,
          96,
        ),
        children: [
          Text(
            fmt.dateLong(now),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            l.nearDistrict(SampleConditions.homeDistrict.of(locale)),
            style: const TextStyle(color: KoooiTokens.textMuted),
          ),
          const SizedBox(height: KoooiTokens.space3),
          const LiveConditionsCard(),
          const PrototypeBanner(),
          const SizedBox(height: KoooiTokens.space3),
          _AdvisoryBanner(now: now),
          const SizedBox(height: KoooiTokens.space3),
          _MoonCard(now: now),
          const SizedBox(height: KoooiTokens.space3),
          const _WeatherCard(),
          const SizedBox(height: KoooiTokens.space3),
          _TideCard(now: now),
          SectionTitle(l.savedSpots),
          for (final id in SampleConditions.savedSpotIds) _SpotTile(spotId: id),
        ],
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
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        decoration: BoxDecoration(
          color: KoooiTokens.colorSun100,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
          border: const BorderDirectional(
            start: BorderSide(color: KoooiTokens.warning, width: 4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: KoooiTokens.warning),
            const SizedBox(width: KoooiTokens.space2),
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
    required this.title,
    required this.child,
    this.sample = false,
  });
  final IconData icon;
  final String title;
  final Widget child;
  final bool sample;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: context.palette.primary),
              const SizedBox(width: KoooiTokens.space2),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (sample) const SampleBadge(),
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          child,
        ],
      ),
    ),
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
      title: l.moonCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l.moon(moonPhase(now))} · ${l.moonLit(fmt.percent(moonIllumination(now)))}',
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
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space1,
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: KoooiTokens.space1,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: major ? context.palette.blue100 : context.palette.aqua100,
              borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
            ),
            child: Text(
              major ? l.windowMajor : l.windowMinor,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(width: KoooiTokens.space3),
          Expanded(
            child: Text('${fmt.time(window.start)} – ${fmt.time(window.end)}'),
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
      title: l.weatherCardTitle,
      sample: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${fmt.number(SampleConditions.tempC, decimals: 0)}°C',
                style: Theme.of(context).textTheme.headlineMedium,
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
                  padding: const EdgeInsetsDirectional.all(KoooiTokens.space2),
                  decoration: BoxDecoration(
                    color: high
                        ? context.palette.aqua100
                        : KoooiTokens.colorNeutral100,
                    borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        high ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 18,
                      ),
                      Text(high ? l.tideHigh : l.tideLow),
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
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
      child: ListTile(
        leading: Icon(
          spot.private ? Icons.lock_outline : Icons.place_outlined,
          color: context.palette.primary,
        ),
        title: Text(spot.name.of(locale)),
        subtitle: Text(
          [
            spot.district.of(locale),
            l.water(spot.water),
            if (spot.private) l.privateSpot,
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/spot/${spot.id}'),
      ),
    );
  }
}
