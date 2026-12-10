import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Official high wave and ocean state alerts for India's coast (INCOIS).
final officialAdvisoriesUrl = Uri.parse(
  'https://incois.gov.in/site/services/hwa.jsp',
);

/// Numbers and units stay left to right in every language.
const _ltr = TextDirection.ltr;

/// km/h to knots.
const _kmhToKn = 0.539957;

/// Sea state from significant wave height (WMO code 3700), so an angler
/// can read the sea at a glance: calm, smooth, slight, moderate, rough,
/// very rough or high.
String seaStateKey(double waveM) => switch (waveM) {
  < 0.1 => 'calm',
  < 0.5 => 'smooth',
  < 1.25 => 'slight',
  < 2.5 => 'moderate',
  < 4 => 'rough',
  < 6 => 'veryRough',
  _ => 'high',
};

/// The colour for a sea state: green to red.
Color seaStateColour(String key) => switch (key) {
  'calm' || 'smooth' => KoooiTokens.success,
  'slight' => const Color(0xFF2E7D6B),
  'moderate' => KoooiTokens.warning,
  _ => KoooiTokens.danger,
};

/// Colour for a WMO weather code's icon.
Color weatherColour(int code) => switch (code) {
  0 || 1 => const Color(0xFFFFB300),
  2 => const Color(0xFFFFC233),
  >= 95 => const Color(0xFF5E35B1),
  >= 51 => const Color(0xFF1E88E5),
  _ => KoooiTokens.colorNeutral500,
};

/// Filled icons read better at a glance than outlines.
IconData weatherIconFilled(int code) => switch (code) {
  0 || 1 => Icons.wb_sunny_rounded,
  2 => Icons.wb_cloudy_rounded,
  3 => Icons.cloud_rounded,
  45 || 48 => Icons.foggy,
  >= 95 => Icons.thunderstorm_rounded,
  >= 51 => Icons.water_drop_rounded,
  _ => Icons.cloud_rounded,
};

/// Live weather now, the marine readings, the next days and the modelled
/// tide curve, with the source and data time always visible (FR-04,
/// doc 06). Laid out like a premium weather app: one big "now" block,
/// a grid of readings, day cards and a tide chart.
class ConditionsPanel extends StatelessWidget {
  const ConditionsPanel({super.key, required this.c, required this.now});
  final LiveConditions c;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final muted = theme.bodySmall?.copyWith(color: KoooiTokens.textMuted);
    final tides = c.nextTides(now);
    String n(double v, [int d = 0]) => fmt.number(v, decimals: d);
    final today = c.days.isEmpty ? null : c.days.first;

    final tiles = <Widget>[
      if (c.windKmh != null)
        _Metric(
          key: const Key('metricWind'),
          icon: Icons.air,
          label: l.liveWind,
          value: '${n(c.windKmh!)} km/h',
          detail: '${n(c.windKmh! * _kmhToKn)} kn',
          trailing: c.windDirDeg == null
              ? null
              : WindArrow(degrees: c.windDirDeg!, compact: true),
        ),
      if (c.waveM != null)
        _Metric(
          key: const Key('metricWaves'),
          icon: Icons.waves,
          label: l.liveWaves,
          value: '${n(c.waveM!, 1)} m',
          detail: c.wavePeriodS == null
              ? null
              : '${l.liveWavePeriod} ${n(c.wavePeriodS!)} s',
          detailIsNumber: false,
        ),
      if (c.seaTempC != null)
        _Metric(
          icon: Icons.water,
          label: l.liveSea,
          value: '${n(c.seaTempC!)} °C',
        ),
      if (c.rainChancePct != null)
        _Metric(
          icon: Icons.umbrella,
          label: l.liveRain,
          value: '${n(c.rainChancePct!)}%',
        ),
      if (tides.high != null)
        _Metric(
          icon: Icons.arrow_upward_rounded,
          label: l.liveHighTide,
          value: _hm(tides.high!.at),
          detail: '${n(tides.high!.heightM, 2)} m',
        ),
      if (tides.low != null)
        _Metric(
          icon: Icons.arrow_downward_rounded,
          label: l.liveLowTide,
          value: _hm(tides.low!.at),
          detail: '${n(tides.low!.heightM, 2)} m',
        ),
      if (c.sunrise != null)
        _Metric(
          icon: Icons.wb_twilight,
          label: l.liveSunrise,
          value: c.sunrise!,
        ),
      if (c.sunset != null)
        _Metric(
          icon: Icons.nights_stay_rounded,
          label: l.liveSunset,
          value: c.sunset!,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NowHero(
          c: c,
          today: today,
          seaState: c.waveM == null ? null : seaStateKey(c.waveM!),
        ),
        if (tiles.isNotEmpty) ...[
          const SizedBox(height: KoooiTokens.space3),
          LayoutBuilder(
            builder: (context, box) {
              const gap = KoooiTokens.space2;
              final cols = box.maxWidth > 520 ? 4 : 2;
              final w = (box.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [for (final t in tiles) SizedBox(width: w, child: t)],
              );
            },
          ),
        ],
        if (c.hoursFrom(now).length > 1) ...[
          const SizedBox(height: KoooiTokens.space4),
          _SectionTitle(Icons.schedule_rounded, l.hourlyTitle),
          const SizedBox(height: KoooiTokens.space2),
          HourlyStrip(hours: c.hoursFrom(now), now: now),
        ],
        if (c.days.length > 1) ...[
          const SizedBox(height: KoooiTokens.space4),
          _SectionTitle(Icons.calendar_today_rounded, l.forecastTitle),
          const SizedBox(height: KoooiTokens.space2),
          ForecastStrip(days: c.days, now: now),
        ],
        if (c.tideCurve.length > 2) ...[
          const SizedBox(height: KoooiTokens.space4),
          _SectionTitle(Icons.show_chart_rounded, l.tideChartTitle),
          const SizedBox(height: KoooiTokens.space1),
          _TideNow(c: c, now: now),
          const SizedBox(height: KoooiTokens.space2),
          TideChart(curve: c.tideCurve, tides: c.tides, now: now),
        ],
        if (c.swellM != null || c.days.any((d) => d.swellMaxM != null)) ...[
          const SizedBox(height: KoooiTokens.space4),
          _SectionTitle(Icons.surfing_rounded, l.swellTitle),
          const SizedBox(height: KoooiTokens.space2),
          SwellPanel(c: c, now: now),
        ],
        const SizedBox(height: KoooiTokens.space3),
        if (c.tides.isNotEmpty) Text(l.liveTideNote, style: muted),
        if (c.sourceTime != null)
          Text(
            l.dataTime(fmt.dateTime(c.sourceTime!)),
            key: const Key('dataTime'),
            style: muted,
          ),
        if (c.fetchedAt != null)
          Text(
            l.updatedMinutesAgo(
              DateTime.now().difference(c.fetchedAt!).inMinutes,
            ),
            key: const Key('liveUpdated'),
            style: muted,
          ),
        Text(c.attribution, style: muted),
      ],
    );
  }
}

String _hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// The big "now" block: temperature, sky, today's high and low, wind and
/// the sea state, on the brand gradient.
class _NowHero extends StatelessWidget {
  const _NowHero({required this.c, required this.today, this.seaState});
  final LiveConditions c;
  final DayForecast? today;
  final String? seaState;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    String n(double v) => fmt.number(v, decimals: 0);
    const white = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.85);
    final code = c.weatherCode;
    return Container(
      key: const Key('nowHero'),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.blue700, p.aqua500],
        ),
        boxShadow: [
          BoxShadow(
            color: p.blue700.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (c.tempC != null)
                      Text(
                        '${n(c.tempC!)} °C',
                        textDirection: _ltr,
                        style: const TextStyle(
                          color: white,
                          fontSize: 56,
                          height: 1.05,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -2,
                        ),
                      ),
                    if (code != null)
                      Text(
                        l.weather(code),
                        style: const TextStyle(
                          color: white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (today?.tempMaxC != null && today?.tempMinC != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        textDirection: _ltr,
                        children: [
                          Icon(
                            Icons.arrow_upward_rounded,
                            size: 16,
                            color: soft,
                          ),
                          Text(
                            '${n(today!.tempMaxC!)}°',
                            style: TextStyle(color: soft, fontSize: 15),
                          ),
                          const SizedBox(width: KoooiTokens.space3),
                          Icon(
                            Icons.arrow_downward_rounded,
                            size: 16,
                            color: soft,
                          ),
                          Text(
                            '${n(today!.tempMinC!)}°',
                            style: TextStyle(color: soft, fontSize: 15),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (code != null)
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    weatherIconFilled(code),
                    size: 48,
                    color: code <= 2 ? KoooiTokens.colorSun400 : white,
                  ),
                ),
            ],
          ),
          if (c.windKmh != null || seaState != null) ...[
            const SizedBox(height: KoooiTokens.space3),
            Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space2,
              children: [
                if (c.windKmh != null)
                  _HeroChip(
                    ltr: true,
                    icon: Icons.air,
                    text:
                        '${n(c.windKmh!)} km/h · ${n(c.windKmh! * _kmhToKn)} kn'
                        '${c.windDirDeg == null ? '' : ' ${_compass(c.windDirDeg!)}'}',
                  ),
                if (seaState != null)
                  _HeroChip(
                    key: const Key('seaState'),
                    icon: Icons.sailing,
                    text: '${l.seaStateTitle}: ${l.seaState(seaState!)}',
                    dot: seaStateColour(seaState!),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _compass(double deg) {
  const points = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  return points[((deg % 360) / 45).round() % 8];
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({
    super.key,
    required this.icon,
    required this.text,
    this.dot,
    this.ltr = false,
  });
  final bool ltr;
  final IconData icon;
  final String text;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(
      KoooiTokens.space2,
      KoooiTokens.space1,
      KoooiTokens.space3,
      KoooiTokens.space1,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: KoooiTokens.space1),
        if (dot != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: KoooiTokens.space1),
        ],
        Flexible(
          child: Text(
            text,
            textDirection: ltr ? _ltr : null,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: context.palette.primary),
      const SizedBox(width: KoooiTokens.space2),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

/// One reading: a small label, a big number and an optional detail.
class _Metric extends StatelessWidget {
  const _Metric({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
    this.trailing,
    this.detailIsNumber = true,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  /// A bare number and unit, kept left to right in Arabic.
  final bool detailIsNumber;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
      decoration: BoxDecoration(
        color: p.blue50,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: p.primary),
                    const SizedBox(width: KoooiTokens.space1),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.labelMedium?.copyWith(
                          color: KoooiTokens.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KoooiTokens.space1),
                Text(
                  value,
                  textDirection: _ltr,
                  style: theme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    textDirection: detailIsNumber ? _ltr : null,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySmall?.copyWith(
                      color: KoooiTokens.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// An arrow showing where the wind blows to, with the bearing it comes from.
class WindArrow extends StatelessWidget {
  const WindArrow({super.key, required this.degrees, this.compact = false});
  final double degrees;

  /// Arrow only (in the wind tile); the label is read out to screen readers.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = l.liveWindFrom(degrees.round().toString());
    final arrow = Transform.rotate(
      // Icons.navigation points north; wind from N blows south.
      angle: (degrees + 180) * math.pi / 180,
      child: Icon(
        Icons.navigation_rounded,
        size: compact ? 26 : 18,
        color: context.palette.primary,
      ),
    );
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: compact
          ? SizedBox(key: const Key('windArrow'), child: arrow)
          : Row(
              key: const Key('windArrow'),
              mainAxisSize: MainAxisSize.min,
              children: [
                arrow,
                const SizedBox(width: KoooiTokens.space1),
                Text(label),
              ],
            ),
    );
  }
}

/// One card per forecast day: weather, high and low on a shared scale,
/// rain and wind.
class ForecastStrip extends StatelessWidget {
  const ForecastStrip({super.key, required this.days, required this.now});
  final List<DayForecast> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final theme = Theme.of(context).textTheme;
    String n(double? v) => v == null ? '–' : fmt.number(v, decimals: 0);
    final today = DateTime(now.year, now.month, now.day);
    final shown = days;
    // One temperature scale for all days, so the bars compare.
    final temps = [
      for (final d in shown) ...[?d.tempMinC, ?d.tempMaxC],
    ];
    final lo = temps.isEmpty ? 0.0 : temps.reduce(math.min);
    final hi = temps.isEmpty ? 1.0 : temps.reduce(math.max);
    return SingleChildScrollView(
      key: const Key('forecastStrip'),
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, d) in shown.indexed)
            SizedBox(
              key: Key('forecastDay-$i'),
              width: _dayCardWidth,
              child: Container(
                margin: EdgeInsetsDirectional.only(
                  end: i == shown.length - 1 ? 0 : KoooiTokens.space2,
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: KoooiTokens.space2,
                  vertical: KoooiTokens.space3,
                ),
                decoration: BoxDecoration(
                  color: DateUtils.isSameDay(d.date, today)
                      ? p.blue100
                      : p.blue50,
                  borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                ),
                child: Column(
                  children: [
                    Text(
                      DateUtils.isSameDay(d.date, today)
                          ? l.forecastToday
                          : fmt.date(d.date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: KoooiTokens.space1),
                    if (d.weatherCode != null)
                      Tooltip(
                        message: l.weather(d.weatherCode!),
                        child: Icon(
                          weatherIconFilled(d.weatherCode!),
                          size: 34,
                          color: weatherColour(d.weatherCode!),
                        ),
                      ),
                    const SizedBox(height: KoooiTokens.space1),
                    Text(
                      '${n(d.tempMaxC)}° / ${n(d.tempMinC)}°',
                      textDirection: _ltr,
                      style: theme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (d.tempMinC != null && d.tempMaxC != null)
                      _RangeBar(
                        from: (d.tempMinC! - lo) / (hi - lo == 0 ? 1 : hi - lo),
                        to: (d.tempMaxC! - lo) / (hi - lo == 0 ? 1 : hi - lo),
                      ),
                    const SizedBox(height: KoooiTokens.space1),
                    if (d.rainChancePct != null)
                      _DayLine(
                        Icons.umbrella,
                        '${n(d.rainChancePct)}%',
                        colour: (d.rainChancePct ?? 0) >= 50
                            ? const Color(0xFF1E88E5)
                            : null,
                      ),
                    if (d.windMaxKmh != null)
                      _DayLine(
                        Icons.air,
                        '${n(d.windMaxKmh)} km/h',
                        turn: d.windDirDeg,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Width of one day card in the scrolling day strips.
const _dayCardWidth = 104.0;

/// Arrow showing where wind or swell goes, from the bearing it comes from.
Widget _towards(double fromDeg, {double size = 13, Color? colour}) =>
    Transform.rotate(
      // Icons.navigation points north; something from N travels south.
      angle: (fromDeg + 180) * math.pi / 180,
      child: Icon(
        Icons.navigation_rounded,
        size: size,
        color: colour ?? KoooiTokens.textMuted,
      ),
    );

/// Hour by hour from now to the end of the forecast, scrolled sideways:
/// sky, temperature, wind and swell. A date marks each midnight.
class HourlyStrip extends StatelessWidget {
  const HourlyStrip({super.key, required this.hours, required this.now});
  final List<HourForecast> hours;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    String n(double? v, [int d = 0]) =>
        v == null ? '–' : fmt.number(v, decimals: d);
    return SizedBox(
      height: 158,
      child: ListView.separated(
        key: const Key('hourlyStrip'),
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        separatorBuilder: (_, _) => const SizedBox(width: KoooiTokens.space2),
        itemBuilder: (context, i) {
          final h = hours[i];
          final first = i == 0;
          final midnight = h.at.hour == 0;
          return Container(
            key: Key('hour-$i'),
            width: 68,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: KoooiTokens.space1,
              vertical: KoooiTokens.space2,
            ),
            decoration: BoxDecoration(
              color: first ? p.blue100 : p.blue50,
              borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
              border: midnight && !first
                  ? Border.all(color: p.primary.withValues(alpha: 0.4))
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  first
                      ? l.hourNow
                      : midnight
                      ? fmt.date(h.at)
                      : _hm(h.at),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: first || midnight ? null : _ltr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: midnight ? p.primary : null,
                  ),
                ),
                const SizedBox(height: KoooiTokens.space1),
                if (h.weatherCode != null)
                  Icon(
                    weatherIconFilled(h.weatherCode!),
                    size: 26,
                    color: weatherColour(h.weatherCode!),
                  )
                else
                  const SizedBox(height: 26),
                const SizedBox(height: KoooiTokens.space1),
                Text(
                  '${n(h.tempC)}°',
                  textDirection: _ltr,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (h.windKmh != null)
                  _DayLine(Icons.air, n(h.windKmh), turn: h.windDirDeg),
                if (h.rainChancePct != null && h.rainChancePct! >= 20)
                  _DayLine(
                    Icons.umbrella,
                    '${n(h.rainChancePct)}%',
                    colour: const Color(0xFF1E88E5),
                  ),
                if (h.swellM != null)
                  _DayLine(Icons.surfing_rounded, '${n(h.swellM, 1)} m'),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Swell now (height, period, where it comes from), the combined sea, and
/// the day's highest swell for every forecast day. Days past the end of
/// the wave model say so instead of guessing.
class SwellPanel extends StatelessWidget {
  const SwellPanel({super.key, required this.c, required this.now});
  final LiveConditions c;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final theme = Theme.of(context).textTheme;
    String n(double? v, [int d = 0]) =>
        v == null ? '–' : fmt.number(v, decimals: d);
    final today = DateTime(now.year, now.month, now.day);
    final days = c.days.where((d) => !d.date.isBefore(today)).toList();
    final gap = days.any((d) => d.swellMaxM == null);
    final tiles = <Widget>[
      if (c.swellM != null)
        _Metric(
          key: const Key('swellHeight'),
          icon: Icons.surfing_rounded,
          label: l.swellHeight,
          value: '${n(c.swellM, 1)} m',
          detail: c.waveM == null ? null : '${l.liveWaves} ${n(c.waveM, 1)} m',
          detailIsNumber: false,
        ),
      if (c.swellPeriodS != null)
        _Metric(
          key: const Key('swellPeriod'),
          icon: Icons.timer_outlined,
          label: l.swellPeriod,
          value: '${n(c.swellPeriodS)} s',
        ),
      if (c.swellDirDeg != null)
        _Metric(
          key: const Key('swellDirection'),
          icon: Icons.explore_outlined,
          label: l.swellFrom(c.swellDirDeg!.round().toString()),
          value: _compass(c.swellDirDeg!),
          trailing: Semantics(
            label: l.swellFrom(c.swellDirDeg!.round().toString()),
            excludeSemantics: true,
            child: SizedBox(
              key: const Key('swellArrow'),
              child: _towards(c.swellDirDeg!, size: 26, colour: p.primary),
            ),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles.isNotEmpty)
          LayoutBuilder(
            builder: (context, box) {
              const space = KoooiTokens.space2;
              final cols = box.maxWidth > 520 ? 3 : 2;
              final w = (box.maxWidth - space * (cols - 1)) / cols;
              return Wrap(
                spacing: space,
                runSpacing: space,
                children: [for (final t in tiles) SizedBox(width: w, child: t)],
              );
            },
          ),
        if (days.isNotEmpty) ...[
          const SizedBox(height: KoooiTokens.space2),
          SingleChildScrollView(
            key: const Key('swellStrip'),
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, d) in days.indexed)
                  Container(
                    key: Key('swellDay-$i'),
                    width: _dayCardWidth - 16,
                    margin: EdgeInsetsDirectional.only(
                      end: i == days.length - 1 ? 0 : KoooiTokens.space2,
                    ),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: KoooiTokens.space2,
                      vertical: KoooiTokens.space3,
                    ),
                    decoration: BoxDecoration(
                      color: DateUtils.isSameDay(d.date, today)
                          ? p.blue100
                          : p.blue50,
                      borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateUtils.isSameDay(d.date, today)
                              ? l.forecastToday
                              : fmt.date(d.date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: KoooiTokens.space1),
                        Text(
                          d.swellMaxM == null ? '–' : '${n(d.swellMaxM, 1)} m',
                          textDirection: _ltr,
                          style: theme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (d.swellPeriodMaxS != null)
                          _DayLine(
                            Icons.timer_outlined,
                            '${n(d.swellPeriodMaxS)} s',
                          ),
                        if (d.swellDirDeg != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _towards(d.swellDirDeg!),
                              const SizedBox(width: 3),
                              Text(
                                _compass(d.swellDirDeg!),
                                textDirection: _ltr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KoooiTokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (gap) ...[
            const SizedBox(height: KoooiTokens.space1),
            Text(
              l.swellNoData,
              key: const Key('swellNoData'),
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
          ],
        ],
      ],
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.from, required this.to});
  final double from;
  final double to;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: _ltr,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: KoooiTokens.colorNeutral300.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Positioned(
              left: box.maxWidth * from.clamp(0, 1),
              width: math.max(6, box.maxWidth * (to - from).clamp(0, 1)),
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF29B6F6), Color(0xFFFFA726)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DayLine extends StatelessWidget {
  const _DayLine(this.icon, this.text, {this.colour, this.turn});
  final IconData icon;
  final String text;
  final Color? colour;

  /// Wind from this bearing: the icon becomes an arrow showing where it blows.
  final double? turn;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (turn != null)
        _towards(turn!)
      else
        Icon(icon, size: 13, color: colour ?? KoooiTokens.textMuted),
      const SizedBox(width: 3),
      Flexible(
        child: Text(
          text,
          textDirection: _ltr,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            color: colour ?? KoooiTokens.textMuted,
            fontWeight: colour == null ? null : FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

/// Whether the tide is rising or falling now, and the next turn.
class _TideNow extends StatelessWidget {
  const _TideNow({required this.c, required this.now});
  final LiveConditions c;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final next = c.tides.where((t) => !t.at.isBefore(now)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    // Heading to a high means the water is rising now.
    final rising = next.high;
    final colour = context.palette.primary;
    return Wrap(
      key: const Key('tideNow'),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          rising ? Icons.trending_up_rounded : Icons.trending_down_rounded,
          color: colour,
        ),
        const SizedBox(width: KoooiTokens.space1),
        Text(
          rising ? l.tideRising : l.tideFalling,
          style: TextStyle(fontWeight: FontWeight.w700, color: colour),
        ),
        Text(
          ' · ${next.high ? l.tideHigh : l.tideLow} ',
          style: const TextStyle(color: KoooiTokens.textMuted),
        ),
        Text(
          _hm(next.at),
          textDirection: _ltr,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// The modelled sea level as a smooth curve, with high and low water
/// marked and a line at now. Charts are never mirrored for right-to-left
/// languages.
class TideChart extends StatelessWidget {
  const TideChart({
    super.key,
    required this.curve,
    required this.tides,
    required this.now,
  });
  final List<({DateTime at, double heightM})> curve;
  final List<Tide> tides;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final summary = [
      for (final t in tides) '${t.high ? l.tideHigh : l.tideLow} ${_hm(t.at)}',
    ].join(', ');
    return Semantics(
      label: '${l.tideChartTitle}. $summary',
      excludeSemantics: true,
      child: Directionality(
        textDirection: _ltr,
        child: Container(
          key: const Key('tideChart'),
          height: 170,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          decoration: BoxDecoration(
            color: p.blue50,
            borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
          ),
          child: CustomPaint(
            painter: _TidePainter(
              curve: curve,
              tides: tides,
              now: now,
              line: p.primary,
              fillTop: p.aqua500.withValues(alpha: 0.45),
              fillBottom: p.aqua100.withValues(alpha: 0.15),
              nowColour: KoooiTokens.danger,
              nowLabel: l.tideChartNow,
              dayLabel: fmt.date,
              text: Theme.of(context).textTheme.bodySmall!,
            ),
          ),
        ),
      ),
    );
  }
}

class _TidePainter extends CustomPainter {
  _TidePainter({
    required this.curve,
    required this.tides,
    required this.now,
    required this.line,
    required this.fillTop,
    required this.fillBottom,
    required this.nowColour,
    required this.nowLabel,
    required this.dayLabel,
    required this.text,
  });
  final List<({DateTime at, double heightM})> curve;
  final List<Tide> tides;
  final DateTime now;
  final Color line;
  final Color fillTop;
  final Color fillBottom;
  final Color nowColour;
  final String nowLabel;
  final String Function(DateTime) dayLabel;
  final TextStyle text;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 22.0;
    const bottom = 20.0;
    final t0 = curve.first.at;
    final span = curve.last.at.difference(t0).inMinutes.toDouble();
    if (span <= 0) return;
    var lo = curve.map((p) => p.heightM).reduce(math.min);
    var hi = curve.map((p) => p.heightM).reduce(math.max);
    if (hi - lo < 0.1) {
      hi += 0.05;
      lo -= 0.05;
    }
    final h = size.height - top - bottom;
    double x(DateTime t) => size.width * t.difference(t0).inMinutes / span;
    double y(double m) => top + h * (1 - (m - lo) / (hi - lo));
    final pts = [for (final p in curve) Offset(x(p.at), y(p.heightM))];

    // Smooth curve through the hourly points (Catmull-Rom as cubic Béziers).
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    final base = size.height - bottom;
    final area = Path.from(path)
      ..lineTo(pts.last.dx, base)
      ..lineTo(pts.first.dx, base)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fillTop, fillBottom],
        ).createShader(Rect.fromLTWH(0, top, size.width, h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    void label(String s, Offset at, {Color? colour, bool bold = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: text.copyWith(
            color: colour ?? text.color,
            fontSize: 11,
            fontWeight: bold ? FontWeight.w700 : null,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (at.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(dx, at.dy));
    }

    // Day boundaries, with the day's date under the axis.
    final grid = Paint()
      ..color = KoooiTokens.colorNeutral300
      ..strokeWidth = 1;
    var midnight = DateTime(t0.year, t0.month, t0.day + 1);
    while (midnight.isBefore(curve.last.at)) {
      final mx = x(midnight);
      for (var dy = top; dy < base; dy += 6) {
        canvas.drawLine(Offset(mx, dy), Offset(mx, dy + 3), grid);
      }
      label(dayLabel(midnight), Offset(mx + 24, base + 4));
      midnight = DateTime(midnight.year, midnight.month, midnight.day + 1);
    }

    for (final t in tides) {
      if (t.at.isBefore(t0) || t.at.isAfter(curve.last.at)) continue;
      final at = Offset(x(t.at), y(t.heightM));
      canvas.drawCircle(at, 5, Paint()..color = Colors.white);
      canvas.drawCircle(at, 3.5, Paint()..color = line);
      label(
        _hm(t.at),
        t.high ? Offset(at.dx, at.dy - 17) : Offset(at.dx, at.dy + 6),
        bold: true,
      );
    }

    if (!now.isBefore(t0) && !now.isAfter(curve.last.at)) {
      final nx = x(now);
      canvas.drawLine(
        Offset(nx, top - 6),
        Offset(nx, base),
        Paint()
          ..color = nowColour
          ..strokeWidth = 1.5,
      );
      // A dot where now meets the curve.
      final i = curve.lastIndexWhere((p) => !p.at.isAfter(now));
      if (i >= 0 && i < curve.length - 1) {
        final a = curve[i];
        final b = curve[i + 1];
        final f =
            now.difference(a.at).inMinutes /
            math.max(1, b.at.difference(a.at).inMinutes);
        final m = a.heightM + (b.heightM - a.heightM) * f;
        canvas.drawCircle(Offset(nx, y(m)), 6, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(nx, y(m)), 4, Paint()..color = nowColour);
      }
      label(nowLabel, Offset(nx, base + 4), colour: nowColour, bold: true);
    }
  }

  @override
  bool shouldRepaint(_TidePainter old) =>
      old.curve != curve || old.now != now || old.line != line;
}

/// A link to the official sea warnings, shown wherever conditions are.
class OfficialAdvisoriesLink extends ConsumerWidget {
  const OfficialAdvisoriesLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Card(
      key: const Key('officialAdvisories'),
      child: ListTile(
        leading: const Icon(Icons.campaign_outlined),
        title: Text(l.officialAdvisories),
        subtitle: Text(l.officialAdvisoriesNote),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => ref.read(linkOpenerProvider)(officialAdvisoriesUrl),
      ),
    );
  }
}
