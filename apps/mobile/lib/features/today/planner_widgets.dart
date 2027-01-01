import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../data/nav.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../conditions/conditions_panel.dart';
import '../conditions/sky_card.dart';
import 'place_label.dart';
import 'planner_state.dart';

/// Fishing Planner pieces (spec v1.1 §3-4). They only show what the
/// provider sent: a missing value reads "no data" or "unknown", never a
/// guess, and there is no score or catch probability (FR-04).

/// Where the planner's moon and sun times are for.
final plannerPointProvider = Provider<({double lat, double lng})>((ref) {
  final place = ref.watch(plannerPlaceProvider);
  if (place != null) return (lat: place.lat, lng: place.lng);
  return ref.watch(skyPointProvider);
});

/// Live safety notices for the place being planned, in the app language.
/// Empty offline or without a backend; not behind a flag. A notice is only
/// left out when it is known to be for somewhere else: while the place is
/// unknown or its district can't be looked up, every notice shows.
final advisoriesProvider = FutureProvider<List<Advisory>>((ref) async {
  final api = ref.watch(conditionsApiProvider);
  if (api == null) return const [];
  final locale = (await ref.watch(localeProvider.future)).languageCode;
  final place = ref.watch(plannerPlaceProvider);
  final at = place != null
      ? (lat: place.lat, lng: place.lng)
      : (await ref.watch(devicePositionProvider.future)).position;
  try {
    if (at == null) return await api.advisories(locale);
    final (:district, :known) = await ref.watch(districtAtProvider(at).future);
    if (!known) return await api.advisories(locale);
    if (district != null) {
      return await api.advisories(locale, regionCode: district.code);
    }
    // Between districts or out at sea: everything for the country.
    final country = countryAt(at.lat, at.lng);
    return [
      for (final a in await api.advisories(locale))
        if (country != null && a.regionCode.split('-').first == country) a,
    ];
  } on Exception {
    return const [];
  }
});

/// "yyyy-MM-dd" for routes and keys.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// A noon moment on [date], or [now] when [date] is today: what the moon
/// card and windows are worked out for.
DateTime momentOn(DateTime date, DateTime now) =>
    dayOf(now) == date ? now : DateTime(date.year, date.month, date.day, 12);

String _n(BuildContext context, double v, [int d = 0]) =>
    Fmt(context).number(v, decimals: d);

/// Keeps a number and its unit in reading order inside Arabic text.
String _ltr(String s) => '\u2066$s\u2069';

/// Seven days to pick from, with each day's weather and a bar for its
/// highest waves. Days past the forecast say so.
class PlanDateStrip extends ConsumerWidget {
  const PlanDateStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.watch(plannerConditionsProvider).value;
    final today = ref.watch(plannerTodayProvider);
    final offset = ref.watch(plannerDayOffsetProvider);
    final notifier = ref.read(plannerDayOffsetProvider.notifier);
    final page = offset ~/ planStripDays * planStripDays;
    final fmt = Fmt(context);
    final first = DateTime(today.year, today.month, today.day + page);
    final last = DateTime(first.year, first.month, first.day + 6);
    final days = [
      for (var i = 0; i < planStripDays; i++)
        dayForecastFor(c, DateTime(first.year, first.month, first.day + i)),
    ];
    // Each day's highest waves; inland, where there are none, its wind.
    final sea = days.any((d) => d?.waveMaxM != null);
    // The highest forecast: better to expect too much sea than too little.
    double? bar(DayForecast? d) =>
        sea ? _times(d?.waveHighM, metresToFeet) : d?.windHighKmh;
    // A calm week stays low: the tallest bar stands for 3 ft or 20 km/h at
    // least.
    final top = days.map((d) => bar(d) ?? 0).fold(sea ? 3.0 : 20.0, math.max);
    return Card(
      key: const Key('planStrip'),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space2,
          KoooiTokens.space1,
          KoooiTokens.space2,
          KoooiTokens.space3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('planPrev'),
                  tooltip: l.planPrevWeek,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: page == 0
                      ? null
                      : () => notifier.select(page - planStripDays),
                ),
                Expanded(
                  child: Text(
                    '${fmt.date(first)} – ${fmt.date(last)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: const Key('planNext'),
                  tooltip: l.planNextWeek,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: page + planStripDays >= planHorizonDays
                      ? null
                      : () => notifier.select(page + planStripDays),
                ),
                IconButton(
                  key: const Key('planCalendar'),
                  tooltip: l.planPickDate,
                  icon: const Icon(Icons.calendar_month_rounded),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(
                        today.year,
                        today.month,
                        today.day + offset,
                      ),
                      firstDate: today,
                      lastDate: DateTime(
                        today.year,
                        today.month,
                        today.day + planHorizonDays - 1,
                      ),
                    );
                    if (picked != null) {
                      notifier.select(dayOf(picked).difference(today).inDays);
                    }
                  },
                ),
              ],
            ),
            // Seven equal columns: fits 320 dp and keeps all days in view.
            Row(
              children: [
                for (var i = 0; i < planStripDays; i++)
                  Expanded(
                    child: _DayChip(
                      date: DateTime(first.year, first.month, first.day + i),
                      day: days[i],
                      bar: bar(days[i]),
                      barTop: top,
                      decimals: sea ? 1 : 0,
                      isToday: page + i == 0,
                      selected: page + i == offset,
                      onTap: () => notifier.select(page + i),
                    ),
                  ),
              ],
            ),
            if (days.any((d) => bar(d) != null))
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  KoooiTokens.space2,
                  KoooiTokens.space2,
                  KoooiTokens.space2,
                  0,
                ),
                child: Text(
                  sea ? l.planStripWaves : l.planStripWind,
                  key: const Key('planStripCaption'),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: KoooiTokens.textMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

double? _times(double? v, double by) => v == null ? null : v * by;

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.day,
    required this.bar,
    required this.barTop,
    required this.decimals,
    required this.isToday,
    required this.selected,
    required this.onTap,
  });
  final DateTime date;
  final DayForecast? day;

  /// The day's number under the bar, and what a full bar stands for.
  final double? bar;
  final double barTop;
  final int decimals;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final d = day;
    final name = isToday ? l.forecastToday : fmt.weekday(date);
    final fg = selected ? Colors.white : KoooiTokens.text;
    final muted = selected
        ? Colors.white.withValues(alpha: 0.85)
        : KoooiTokens.textMuted;
    final details = d == null
        ? l.planNoData
        : [
            if (d.weatherCode != null) l.weather(d.weatherCode!),
            if (d.windMaxKmh != null)
              '${l.liveWind} ${fmt.spread(d.windMaxKmh, d.windSpread)} km/h',
            if (d.waveMaxM != null)
              '${l.liveWaves} ${fmt.spread(d.waveMaxM! * metresToFeet, spreadTimes(d.waveSpread, metresToFeet), decimals: 1)} ft, '
                  '${fmt.spread(d.waveMaxM, d.waveSpread, decimals: 1)} m',
          ].join(', ');
    return Semantics(
      button: true,
      selected: selected,
      label: l.planDaySemantics('$name ${fmt.date(date)}', details),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
        child: Material(
          color: selected ? p.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
          child: InkWell(
            key: Key('planDay-${isoDay(date)}'),
            borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: KoooiTokens.space2,
              ),
              decoration: isToday && !selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                      border: Border.all(color: p.primary, width: 1.5),
                    )
                  : null,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: fg,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (d?.weatherCode != null)
                      Icon(
                        weatherIconFilled(d!.weatherCode!),
                        size: 22,
                        color: selected
                            ? Colors.white
                            : weatherColour(d.weatherCode!),
                      )
                    else
                      Icon(Icons.remove_rounded, size: 22, color: muted),
                    const SizedBox(height: 2),
                    SizedBox(
                      height: 30,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 14,
                          height: bar == null ? 0 : 5 + 25 * bar! / barTop,
                          decoration: BoxDecoration(
                            color: selected ? Colors.white : p.aqua700,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(KoooiTokens.radiusSm),
                              bottom: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bar == null ? '–' : _n(context, bar!, decimals),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A danger notice in force, whatever the day. Nothing when there is none.
class PlanWarning extends ConsumerWidget {
  const PlanWarning({super.key, this.gapBelow = false});
  final bool gapBelow;

  static bool inForce(WidgetRef ref) =>
      (ref.watch(advisoriesProvider).value ?? const <Advisory>[]).any(
        (a) => a.severity == 'danger',
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!inForce(ref)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('planWarning'),
      margin: EdgeInsetsDirectional.only(
        bottom: gapBelow ? KoooiTokens.space3 : 0,
      ),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: KoooiTokens.space2),
          Expanded(
            child: Text(
              l.planWarning,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The selected day at a glance: what the forecast says, the moon's
/// feeding windows in large type, tides when the model covers the day,
/// and where it all comes from. Warnings come first and outrank the rest.
class PlanDayOutlook extends ConsumerWidget {
  const PlanDayOutlook({
    super.key,
    this.showActions = true,
    this.showWarning = true,
    this.date,
  });

  /// The day to show; the selected day when null.
  final DateTime? date;

  /// Compare and details buttons (off on the details screen itself).
  final bool showActions;

  /// Off where [PlanWarning] already leads the screen.
  final bool showWarning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final p = context.palette;
    final async = ref.watch(plannerConditionsProvider);
    final c = async.value;
    final DateTime date = this.date ?? ref.watch(plannerDateProvider);
    final isToday = date == ref.watch(plannerTodayProvider);
    final now = ref.watch(plannerNowProvider);
    final point = ref.watch(plannerPointProvider);
    final day = dayForecastFor(c, date);
    final muted = theme.bodySmall?.copyWith(color: KoooiTokens.textMuted);
    final windows = feedingWindows(
      momentOn(date, now),
      lat: point.lat,
      lng: point.lng,
      utcOffset: ref.watch(plannerUtcOffsetProvider),
    );
    final live = isToday && c != null;

    final body = <Widget>[];
    if (showWarning) body.add(const PlanWarning(gapBelow: true));

    if (c == null) {
      if (!async.isLoading) {
        body.add(Text(l.planOffline, key: const Key('planOffline')));
      }
    } else if (day == null) {
      body.add(
        Text(
          l.planDayUnavailable(planHorizonDays),
          key: const Key('planUnavailable'),
        ),
      );
    } else {
      body.add(_WeatherRow(day: day));
      body.add(const SizedBox(height: KoooiTokens.space3));
      body.add(
        _Facts(day: day, marine: c.tideCurve.isNotEmpty || c.waveM != null),
      );
      body.add(const SizedBox(height: KoooiTokens.space3));
      body.add(_TideLine(c: c, date: date));
    }

    if (windows.isNotEmpty) {
      body.add(const SizedBox(height: KoooiTokens.space3));
      body.add(
        LayoutBuilder(
          key: const Key('planWindows'),
          builder: (context, box) {
            final w = (box.maxWidth - KoooiTokens.space3) / 2;
            return Wrap(
              spacing: KoooiTokens.space3,
              runSpacing: KoooiTokens.space2,
              children: [
                for (final win in windows.take(4))
                  SizedBox(
                    width: w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WindowKindTag(major: win.kind == WindowKind.major),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '${fmt.time(win.start)}–${fmt.time(win.end)}',
                            style: theme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      );
      body.add(const SizedBox(height: KoooiTokens.space1));
      body.add(Text(l.planWindowsNote, style: muted));
    }

    if (c != null) {
      body.add(const SizedBox(height: KoooiTokens.space2));
      if (c.hasSpread) body.add(Text(l.rangeNote, style: muted));
      if (c.fetchedAt != null) {
        body.add(
          Text(
            l.updatedMinutesAgo(
              DateTime.now().difference(c.fetchedAt!).inMinutes,
            ),
            style: muted,
          ),
        );
      }
      body.add(Text(c.attribution, style: muted));
    }

    if (showActions) {
      body.add(const SizedBox(height: KoooiTokens.space3));
      body.add(
        Row(
          children: [
            if (c != null && c.days.isNotEmpty) ...[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('planCompare'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.compare_arrows_rounded),
                  label: Text(l.planCompare, maxLines: 1),
                  onPressed: () => showCompareDays(context),
                ),
              ),
              const SizedBox(width: KoooiTokens.space2),
            ],
            Expanded(
              child: FilledButton.tonalIcon(
                key: const Key('planDetails'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                icon: const Icon(Icons.schedule_rounded),
                label: Text(l.planDetails, maxLines: 1),
                onPressed: () => context.push('/today/day/${isoDay(date)}'),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      key: const Key('planOutlook'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fmt.dateLong(date),
                        style: theme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        forecastPlace(context, ref)?.text(l) ??
                            l.planMyLocation,
                        key: const Key('planDayPlace'),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (c != null)
                  Container(
                    key: Key(live ? 'planBadgeLive' : 'planBadgeForecast'),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: KoooiTokens.space2,
                      vertical: KoooiTokens.space1,
                    ),
                    decoration: BoxDecoration(
                      color: live ? KoooiTokens.success : p.blue100,
                      borderRadius: BorderRadius.circular(
                        KoooiTokens.radiusPill,
                      ),
                    ),
                    child: Text(
                      live ? l.planLive : l.planForecastBadge,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: live ? Colors.white : p.blue900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            ...body,
          ],
        ),
      ),
    );
  }
}

class _WeatherRow extends StatelessWidget {
  const _WeatherRow({required this.day});
  final DayForecast day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final code = day.weatherCode;
    final hi = day.tempMaxC;
    final lo = day.tempMinC;
    return Row(
      children: [
        if (code != null)
          Icon(weatherIconFilled(code), size: 44, color: weatherColour(code)),
        const SizedBox(width: KoooiTokens.space3),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: KoooiTokens.space3,
            children: [
              if (hi != null)
                Text.rich(
                  TextSpan(
                    text: '${_n(context, hi)}°',
                    style: theme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    children: [
                      if (lo != null)
                        TextSpan(
                          text: ' / ${_n(context, lo)}°',
                          style: theme.titleLarge?.copyWith(
                            color: KoooiTokens.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              Text(
                code == null ? l.planUnknown : l.weather(code),
                style: theme.titleMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.day, required this.marine});
  final DayForecast day;

  /// The place is on the coast (the sea model answered), so a missing
  /// wave reading is unknown rather than not applicable.
  final bool marine;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final d = day;
    final facts = <(IconData, String, String, Widget?)>[
      (
        Icons.air,
        l.liveWind,
        d.windMaxKmh == null
            ? l.planUnknown
            : _ltr('${fmt.spread(d.windMaxKmh, d.windSpread)} km/h'),
        d.windDirDeg == null
            ? null
            : WindArrow(degrees: d.windDirDeg!, compact: true),
      ),
      if (marine || d.waveMaxM != null)
        (
          Icons.waves,
          l.liveWaves,
          d.waveMaxM == null
              ? l.planUnknown
              : _ltr(
                  [
                    '${fmt.spread(d.waveMaxM, d.waveSpread, decimals: 1)} m',
                    if (d.wavePeriodMaxS != null)
                      '${_n(context, d.wavePeriodMaxS!)} s',
                  ].join(' · '),
                ),
          d.waveDirDeg == null
              ? null
              : WindArrow(degrees: d.waveDirDeg!, compact: true, waves: true),
        ),
      (
        Icons.water_drop_outlined,
        l.liveRain,
        d.rainChancePct == null
            ? l.planUnknown
            : Fmt(context).percent(d.rainChancePct! / 100),
        null,
      ),
      if (d.sunrise != null)
        (Icons.wb_twilight, l.liveSunrise, d.sunrise!, null),
      if (d.sunset != null)
        (Icons.nights_stay_rounded, l.liveSunset, d.sunset!, null),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - KoooiTokens.space2) / 2;
        return Wrap(
          spacing: KoooiTokens.space2,
          runSpacing: KoooiTokens.space2,
          children: [
            for (final (icon, label, value, trailing) in facts)
              SizedBox(
                width: w,
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: KoooiTokens.textMuted),
                    const SizedBox(width: KoooiTokens.space2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: KoooiTokens.textMuted),
                          ),
                          Text(
                            value,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Tide turns on the day, or why there are none to show.
class _TideLine extends StatelessWidget {
  const _TideLine({required this.c, required this.date});
  final LiveConditions c;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: KoooiTokens.textMuted);
    final turns = tidesOn(c, date);
    if (c.tideCurve.isEmpty && c.tides.isEmpty) {
      return Text(
        l.tideUnavailable,
        key: const Key('planTideInland'),
        style: muted,
      );
    }
    if (turns.isEmpty) {
      return Text(
        l.planTideNotThisDay,
        key: const Key('planTideMissing'),
        style: muted,
      );
    }
    return Column(
      key: const Key('planTides'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final w = (box.maxWidth - KoooiTokens.space2) / 2;
            return Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space2,
              children: [
                for (final t in turns)
                  Container(
                    width: w,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: KoooiTokens.space2,
                      vertical: KoooiTokens.space1,
                    ),
                    decoration: BoxDecoration(
                      color: t.high
                          ? context.palette.aqua100
                          : KoooiTokens.colorNeutral100,
                      borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          t.high
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 18,
                        ),
                        const SizedBox(width: KoooiTokens.space1),
                        Expanded(
                          child: Text(
                            '${t.high ? l.tideHigh : l.tideLow} ${fmt.time(t.at)}'
                            ' · ${_ltr('${_n(context, t.heightM, 2)} m')}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: KoooiTokens.space1),
        Text(l.liveTideNote, style: muted),
      ],
    );
  }
}

/// The next days side by side: highest wind and waves, rain and tide turns
/// as the provider sent them. Tap a day to plan it.
Future<void> showCompareDays(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _CompareSheet(),
    );

class _CompareSheet extends ConsumerWidget {
  const _CompareSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final c = ref.watch(plannerConditionsProvider).value;
    final today = ref.watch(plannerTodayProvider);
    final offset = ref.watch(plannerDayOffsetProvider);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: KoooiTokens.textMuted);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        key: const Key('planCompareSheet'),
        controller: scroll,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
        children: [
          Text(l.planCompare, style: Theme.of(context).textTheme.titleLarge),
          Text(l.planCompareNote, style: muted),
          const SizedBox(height: KoooiTokens.space2),
          for (var i = 0; i < planStripDays; i++)
            Builder(
              builder: (context) {
                final date = DateTime(today.year, today.month, today.day + i);
                final d = dayForecastFor(c, date);
                final turns = c == null ? const <Tide>[] : tidesOn(c, date);
                String v(double? x, String unit, [int dec = 0]) =>
                    x == null ? '–' : _ltr('${_n(context, x, dec)} $unit');
                return ListTile(
                  key: Key('compare-${isoDay(date)}'),
                  selected: i == offset,
                  contentPadding: EdgeInsetsDirectional.zero,
                  minTileHeight: 56,
                  leading: SizedBox(
                    width: 56,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          i == 0 ? l.forecastToday : fmt.weekday(date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(fmt.date(date), style: muted, maxLines: 1),
                      ],
                    ),
                  ),
                  title: d == null
                      ? Text(l.planNoData)
                      : Wrap(
                          spacing: KoooiTokens.space3,
                          children: [
                            Text(
                              '${l.liveWind} ${_ltr(fmt.spread(d.windMaxKmh, d.windSpread, unit: ' km/h'))}',
                            ),
                            Text(
                              '${l.liveWaves} ${_ltr(fmt.spread(d.waveMaxM, d.waveSpread, decimals: 1, unit: ' m'))}'
                              '${d.wavePeriodMaxS == null ? '' : ' · ${v(d.wavePeriodMaxS, 's')}'}',
                            ),
                            Text(
                              '${l.liveRain} ${d.rainChancePct == null ? '–' : fmt.percent(d.rainChancePct! / 100)}',
                            ),
                          ],
                        ),
                  subtitle: turns.isEmpty
                      ? null
                      : Text(
                          [
                            for (final t in turns)
                              '${t.high ? l.tideHigh : l.tideLow} ${fmt.time(t.at)}',
                          ].join(' · '),
                        ),
                  trailing: d?.weatherCode == null
                      ? null
                      : Icon(
                          weatherIconFilled(d!.weatherCode!),
                          color: weatherColour(d.weatherCode!),
                        ),
                  onTap: () {
                    ref.read(plannerDayOffsetProvider.notifier).select(i);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Change the place being planned: the phone's position, one of the
/// angler's own spots, or a public place.
Future<void> showPlacePicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _PlaceSheet(),
    );

class _PlaceSheet extends ConsumerWidget {
  const _PlaceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(plannerPlaceProvider);
    final real =
        ref.watch(realDataProvider) && !ref.watch(prototypeModeProvider);
    final spots = real
        ? ref.watch(mySpotsProvider).value ?? const <MySpot>[]
        : const <MySpot>[];
    final places = ref.watch(publicPlacesProvider).value ?? const [];
    void pick(PlannerPlace? p) {
      ref.read(plannerPlaceProvider.notifier).set(p);
      Navigator.of(context).pop();
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        key: const Key('planPlaceSheet'),
        controller: scroll,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
        children: [
          Text(l.planPlaceTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: KoooiTokens.space2),
          GroupedList(
            children: [
              GroupedTile(
                key: const Key('planPlaceHere'),
                icon: Icons.my_location,
                tone: TileTone.blue,
                title: l.planMyLocation,
                trailing: current == null ? const Icon(Icons.check) : null,
                onTap: () => pick(null),
              ),
            ],
          ),
          if (spots.isNotEmpty) ...[
            GroupLabel(l.savedSpots),
            GroupedList(
              children: [
                for (final s in spots)
                  GroupedTile(
                    key: Key('planSpot-${s.id}'),
                    icon: Icons.lock_outline,
                    tone: TileTone.slate,
                    title: s.label,
                    subtitle: l.privateSpot,
                    onTap: () => pick(
                      PlannerPlace(
                        label: s.label,
                        lat: s.lat,
                        lng: s.lng,
                        private: true,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (places.isNotEmpty) ...[
            GroupLabel(l.planPublicPlaces),
            GroupedList(
              children: [
                for (final p in places)
                  GroupedTile(
                    key: Key('planPublic-${p.slug}'),
                    icon: Icons.place_outlined,
                    tone: TileTone.aqua,
                    title: p.name,
                    subtitle: p.districtName,
                    onTap: () => pick(
                      PlannerPlace(label: p.name, lat: p.lat, lng: p.lng),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The selected day hour by hour (spec §4): weather, wind and waves for
/// each hour the provider sent, the tide curve when the model covers the
/// day (else the turns or a gap), the moon, and the source.
class PlanDayScreen extends ConsumerWidget {
  const PlanDayScreen({super.key, required this.date});

  /// Midnight of the day to show.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final c = ref.watch(plannerConditionsProvider).value;
    final now = ref.watch(plannerNowProvider);
    final point = ref.watch(plannerPointProvider);
    final day = dayForecastFor(c, date);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: KoooiTokens.textMuted);
    final isToday = dayOf(now) == date;
    final hours = c == null
        ? const <HourForecast>[]
        : [
            for (final h in hoursOn(c, date))
              if (!isToday ||
                  !h.at.isBefore(
                    DateTime(now.year, now.month, now.day, now.hour),
                  ))
                h,
          ];
    final curve = c == null
        ? const <({DateTime at, double heightM})>[]
        : [
            for (final p in c.tideCurve)
              if (dayOf(p.at) == date) p,
          ];
    return Scaffold(
      appBar: AppBar(title: Text(fmt.dateLong(date))),
      body: ListView(
        key: const Key('planDayScreen'),
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          PlanDayOutlook(showActions: false, date: date),
          if (hours.isNotEmpty) ...[
            const SizedBox(height: KoooiTokens.space4),
            Text(
              l.hourlyTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: KoooiTokens.space2),
            // The strip is drawn for a dark sky background.
            Container(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
              decoration: BoxDecoration(
                color: context.palette.blue900,
                borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
              ),
              child: HourlyStrip(
                hours: hours,
                now: momentOn(date, now),
                sunrise: day?.sunrise,
                sunset: day?.sunset,
                highlightNow: isToday,
              ),
            ),
          ],
          if (c != null && curve.length > 2 && tideCoversDay(c, date)) ...[
            const SizedBox(height: KoooiTokens.space4),
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.tideCardTitle,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: KoooiTokens.space2),
                    TideChart(
                      key: const Key('planTideChart'),
                      curve: curve,
                      tides: tidesOn(c, date),
                      now: momentOn(date, now),
                    ),
                    Text(l.liveTideNote, style: muted),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: KoooiTokens.space4),
          SkyCard(
            now: momentOn(date, now),
            lat: point.lat,
            lng: point.lng,
            utcOffset: ref.watch(plannerUtcOffsetProvider),
          ),
          const SizedBox(height: KoooiTokens.space2),
          OfficialAdvisoriesLink(lat: point.lat, lng: point.lng),
        ],
      ),
    );
  }
}
