import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/astronomy.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../data/nav.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Who gives official warnings at a place: India's high wave and ocean state
/// alerts (INCOIS), the UAE's National Center of Meteorology (NCM), and
/// elsewhere the World Meteorological Organization's page of every national
/// service's warnings.
({String name, Uri url}) officialWarningsAt(double lat, double lng) =>
    switch (countryAt(lat, lng)) {
      'IN' => (
        name: 'INCOIS',
        url: Uri.parse('https://incois.gov.in/site/services/hwa.jsp'),
      ),
      'AE' => (name: 'NCM', url: Uri.parse('https://www.ncm.gov.ae/?lang=en')),
      _ => (name: 'WMO', url: Uri.parse('https://severeweather.wmo.int/')),
    };

/// Numbers and units stay left to right in every language.
const _ltr = TextDirection.ltr;

/// Metres to feet, which many boat crews use for the sea.
const metresToFeet = 3.28084;

/// The same range in another unit.
Spread? spreadTimes(Spread? s, double by) =>
    s == null ? null : (low: s.low * by, high: s.high * by);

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

/// Part of the day, for the colours of the sky behind the "now" block.
enum SkyPhase { dawn, day, dusk, night }

/// Minutes after midnight from a local "HH:mm" time.
int? minutesOf(String? hhmm) {
  if (hhmm == null) return null;
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(hhmm);
  if (m == null) return null;
  return int.parse(m[1]!) * 60 + int.parse(m[2]!);
}

/// Dawn and dusk run from a little before to a little after sunrise and
/// sunset; without times, 06:00 and 18:00 stand in.
SkyPhase skyPhaseAt(DateTime t, {String? sunrise, String? sunset}) {
  final rise = minutesOf(sunrise) ?? 6 * 60;
  final set = minutesOf(sunset) ?? 18 * 60;
  final m = t.hour * 60 + t.minute;
  if (m >= rise - 50 && m < rise + 40) return SkyPhase.dawn;
  if (m >= set - 40 && m < set + 50) return SkyPhase.dusk;
  if (m >= rise + 40 && m < set - 40) return SkyPhase.day;
  return SkyPhase.night;
}

/// Whether an hour falls between sunset and sunrise.
bool _isNight(DateTime t, String? sunrise, String? sunset) {
  final rise = minutesOf(sunrise) ?? 6 * 60;
  final set = minutesOf(sunset) ?? 18 * 60;
  final m = t.hour * 60 + t.minute;
  return m < rise || m >= set;
}

/// Sky colours, top to bottom: deep ocean blue, teal and sky by day, warm
/// at dawn and dusk, and night at sea after dark.
List<Color> skyColours(SkyPhase phase, KoooiPalette p) => switch (phase) {
  SkyPhase.dawn => const [
    Color(0xFF1B2A5C),
    Color(0xFF5B62A8),
    Color(0xFFF2A07E),
  ],
  SkyPhase.day => [p.blue900, p.blue700, p.aqua500],
  SkyPhase.dusk => const [
    Color(0xFF151A42),
    Color(0xFF6A3F86),
    Color(0xFFE8775A),
  ],
  SkyPhase.night => [
    const Color(0xFF020713),
    const Color(0xFF0A1730),
    p.blue900,
  ],
};

/// The sky icon, with a moon for clear nights.
IconData _skyIcon(int code, bool night) => switch (code) {
  0 || 1 when night => Icons.nightlight_round,
  2 when night => Icons.nights_stay_rounded,
  _ => weatherIconFilled(code),
};

/// Moonlight
const _moonlight = Color(0xFFF3EFD9);

Color _skyIconColour(int code, bool night) =>
    code <= 2 ? (night ? _moonlight : KoooiTokens.colorSun400) : Colors.white;

/// One-shot entrance animations, off when the system asks for less motion.
Duration _motion(BuildContext context, int ms) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false
    ? Duration.zero
    : Duration(milliseconds: ms);

const _tabular = [FontFeature.tabularFigures()];

/// Raised white card used by the sections below the sky.
BoxDecoration _cardDecoration(BuildContext context, {double radius = 24}) {
  final p = context.palette;
  return BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerLowest,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.blue100.withValues(alpha: 0.7)),
    boxShadow: [
      BoxShadow(
        color: p.blue900.withValues(alpha: 0.06),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

/// Live weather now, the marine readings, the next days and the modelled
/// tide curve, with the source and data time always visible (FR-04,
/// doc 06). Laid out like a premium weather app: a sky block with the
/// hours, a grid of readings, the tide, the swell and the days ahead.
class ConditionsPanel extends StatelessWidget {
  const ConditionsPanel({
    super.key,
    required this.c,
    required this.now,
    this.showNow = true,
  });
  final LiveConditions c;
  final DateTime now;

  /// The sky block, readings and tide chart. Off on the planner home, where
  /// the tide scene and the hourly timeline show them.
  final bool showNow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final muted = theme.bodySmall?.copyWith(color: KoooiTokens.textMuted);
    final tides = c.nextTides(now);
    String n(double v, [int d = 0]) => fmt.number(v, decimals: d);
    final today = c.days.isEmpty ? null : c.days.first;
    final hasSwell =
        c.waveM != null ||
        c.swellM != null ||
        c.swellPeriodS != null ||
        c.swellDirDeg != null;

    final tiles = <Widget>[
      if (c.windKmh != null)
        _Metric(
          key: const Key('metricWind'),
          icon: Icons.air,
          label: l.liveWind,
          value: '${fmt.spread(c.windKmh, c.windSpread)} km/h',
          detail:
              '${fmt.spread(c.windKmh! * _kmhToKn, spreadTimes(c.windSpread, _kmhToKn))} kn',
          trailing: c.windDirDeg == null
              ? null
              : WindArrow(degrees: c.windDirDeg!, compact: true),
        ),
      if (c.waveM != null)
        _Metric(
          key: const Key('metricWaves'),
          icon: Icons.waves,
          label: l.liveWaves,
          value: '${fmt.spread(c.waveM, c.waveSpread, decimals: 1)} m',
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
        if (showNow)
          _SkyHero(
            c: c,
            today: today,
            now: now,
            seaState: c.waveHighM == null ? null : seaStateKey(c.waveHighM!),
          ),
        if (showNow && tiles.isNotEmpty) ...[
          const SizedBox(height: KoooiTokens.space3),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 10.0;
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
        if (showNow && c.tideCurve.length > 2) ...[
          const SizedBox(height: KoooiTokens.space5),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
            decoration: _cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(Icons.show_chart_rounded, l.tideChartTitle),
                const SizedBox(height: KoooiTokens.space2),
                _TideNow(c: c, now: now),
                const SizedBox(height: KoooiTokens.space3),
                // Two days fit the width; the planner scrolls through more.
                TideChart(
                  curve: c.tideCurve.take(48).toList(),
                  tides: [
                    for (final t in c.tides)
                      if (t.at.difference(c.tideCurve.first.at).inHours < 48) t,
                  ],
                  now: now,
                ),
              ],
            ),
          ),
        ],
        if (hasSwell) ...[
          const SizedBox(height: KoooiTokens.space5),
          _SectionTitle(Icons.surfing_rounded, l.seaTitle),
          const SizedBox(height: KoooiTokens.space2),
          SwellPanel(c: c, now: now),
        ],
        if (c.days.length > 1) ...[
          const SizedBox(height: KoooiTokens.space5),
          _SectionTitle(Icons.calendar_today_rounded, l.forecastTitle),
          const SizedBox(height: KoooiTokens.space2),
          ForecastStrip(
            days: c.days,
            now: now,
            utcOffset: c.utcOffset ?? DateTime.now().timeZoneOffset,
          ),
        ],
        const SizedBox(height: KoooiTokens.space3),
        if (c.hasSpread)
          Text(l.rangeNote, key: const Key('rangeNote'), style: muted),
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

/// The big "now" block on a sky that follows the time of day: temperature,
/// sky, today's high and low, wind, rain and the sea state, then the hours
/// ahead on glass pills.
class _SkyHero extends StatelessWidget {
  const _SkyHero({
    required this.c,
    required this.today,
    required this.now,
    this.seaState,
  });
  final LiveConditions c;
  final DayForecast? today;
  final DateTime now;
  final String? seaState;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    String n(double v) => fmt.number(v, decimals: 0);
    const white = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.82);
    final code = c.weatherCode;
    final phase = skyPhaseAt(now, sunrise: c.sunrise, sunset: c.sunset);
    final night = phase == SkyPhase.night;
    final colours = skyColours(phase, p);
    final hours = c.hoursFrom(now);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      key: const Key('nowHero'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colours,
        ),
        boxShadow: [
          BoxShadow(
            color: colours[1].withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SkyDecorPainter(phase: phase, rtl: rtl),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 16),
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
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: n(c.tempC!),
                                    style: const TextStyle(
                                      fontSize: 76,
                                      height: 1.0,
                                      letterSpacing: -3,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' °C',
                                    style: TextStyle(fontSize: 26, color: soft),
                                  ),
                                ],
                              ),
                              textDirection: _ltr,
                              style: const TextStyle(
                                color: white,
                                fontFeatures: _tabular,
                              ),
                            ),
                          if (code != null)
                            Text(
                              l.weather(code),
                              style: const TextStyle(
                                color: white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (today?.tempMaxC != null &&
                              today?.tempMinC != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                textDirection: _ltr,
                                children: [
                                  Icon(
                                    Icons.arrow_upward_rounded,
                                    size: 15,
                                    color: soft,
                                  ),
                                  Text(
                                    '${n(today!.tempMaxC!)}°',
                                    style: TextStyle(
                                      color: soft,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: KoooiTokens.space3),
                                  Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 15,
                                    color: soft,
                                  ),
                                  Text(
                                    '${n(today!.tempMinC!)}°',
                                    style: TextStyle(
                                      color: soft,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (code != null) _SkyIcon(code: code, night: night),
                  ],
                ),
                if (c.windKmh != null ||
                    c.rainChancePct != null ||
                    seaState != null) ...[
                  const SizedBox(height: KoooiTokens.space4),
                  Wrap(
                    spacing: KoooiTokens.space2,
                    runSpacing: KoooiTokens.space2,
                    children: [
                      if (c.windKmh != null)
                        _HeroChip(
                          ltr: true,
                          icon: Icons.air,
                          text:
                              '${fmt.spread(c.windKmh, c.windSpread)} km/h'
                              '${c.windDirDeg == null ? '' : ' ${compass(c.windDirDeg!)}'}',
                        ),
                      if (c.rainChancePct != null)
                        _HeroChip(
                          key: const Key('heroRain'),
                          icon: Icons.umbrella_rounded,
                          text: '${l.liveRain} ${n(c.rainChancePct!)}%',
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
                if (hours.length > 1) ...[
                  const SizedBox(height: KoooiTokens.space4),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: KoooiTokens.space3),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 16, color: soft),
                      const SizedBox(width: 6),
                      Text(
                        l.hourlyTitle,
                        style: TextStyle(
                          color: soft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  HourlyStrip(
                    hours: hours,
                    now: now,
                    sunrise: c.sunrise,
                    sunset: c.sunset,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The weather icon in a soft glow, easing in when the screen opens.
class _SkyIcon extends StatelessWidget {
  const _SkyIcon({required this.code, required this.night});
  final int code;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final colour = _skyIconColour(code, night);
    final sunny = code <= 2;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _motion(context, 900),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 10),
          child: Transform.rotate(
            angle: sunny ? (1 - t) * -0.6 : 0,
            child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
          ),
        ),
      ),
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              colour.withValues(alpha: sunny ? 0.38 : 0.18),
              colour.withValues(alpha: 0),
            ],
          ),
        ),
        child: Icon(
          _skyIcon(code, night),
          size: 58,
          color: colour,
          shadows: [
            Shadow(color: colour.withValues(alpha: 0.6), blurRadius: 18),
          ],
        ),
      ),
    );
  }
}

/// A glow where the sun or moon sits, stars after dark and a low swell
/// along the bottom of the sky block.
class _SkyDecorPainter extends CustomPainter {
  _SkyDecorPainter({required this.phase, required this.rtl});
  final SkyPhase phase;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = switch (phase) {
      SkyPhase.day => KoooiTokens.colorSun400.withValues(alpha: 0.28),
      SkyPhase.dawn ||
      SkyPhase.dusk => const Color(0xFFFFB27A).withValues(alpha: 0.32),
      SkyPhase.night => _moonlight.withValues(alpha: 0.12),
    };
    final centre = Offset(size.width * (rtl ? 0.12 : 0.88), 60);
    canvas.drawCircle(
      centre,
      150,
      Paint()
        ..shader = RadialGradient(colors: [glow, glow.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: centre, radius: 150)),
    );

    if (phase == SkyPhase.night) {
      final r = math.Random(7);
      final star = Paint();
      for (var i = 0; i < 46; i++) {
        final at = Offset(
          r.nextDouble() * size.width,
          r.nextDouble() * size.height * 0.5,
        );
        star.color = Colors.white.withValues(
          alpha: 0.25 + r.nextDouble() * 0.6,
        );
        canvas.drawCircle(at, 0.5 + r.nextDouble() * 1.1, star);
      }
    }

    // Two low swells along the bottom edge.
    for (final (lift, alpha, phaseShift) in [
      (34.0, 0.05, 0.0),
      (20.0, 0.07, 1.6),
    ]) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 6) {
        path.lineTo(x, size.height - lift + math.sin(x / 38 + phaseShift) * 5);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyDecorPainter old) =>
      old.phase != phase || old.rtl != rtl;
}

String compass(double deg) {
  const points = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  return points[((deg % 360) / 45).round() % 8];
}

/// A glass chip on the sky.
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
    padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 12, 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 6),
        if (dot != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dot,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1),
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text,
            textDirection: ltr ? _ltr : null,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontFeatures: _tabular,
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
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: p.blue50,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: p.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
          ),
        ),
      ],
    );
  }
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
      padding: const EdgeInsetsDirectional.all(14),
      decoration: _cardDecoration(context, radius: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: p.blue50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 14, color: p.primary),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.labelMedium?.copyWith(
                          color: KoooiTokens.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KoooiTokens.space2),
                Text(
                  value,
                  textDirection: _ltr,
                  style: theme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.1,
                    fontFeatures: _tabular,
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
                      fontFeatures: _tabular,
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
  const WindArrow({
    super.key,
    required this.degrees,
    this.compact = false,
    this.waves = false,
  });
  final double degrees;

  /// Waves rather than wind: read out as such.
  final bool waves;

  /// Arrow only (in the wind tile); the label is read out to screen readers.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final from = degrees.round().toString();
    final label = waves
        ? '${l.liveWaves}: ${l.swellFrom(from)}'
        : l.liveWindFrom(from);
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

/// The days ahead, one card each: day, moon phase, sky, low and high on a
/// shared scale, and the day's highest waves. The coloured edge is the
/// sea state from the day's highest waves (green calm, amber moderate, red
/// rough); days past the wave model have a plain edge.
class ForecastStrip extends StatelessWidget {
  const ForecastStrip({
    super.key,
    required this.days,
    required this.now,
    required this.utcOffset,
  });
  final List<DayForecast> days;
  final DateTime now;

  /// The place's time zone, for its evening moon.
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final today = DateTime(now.year, now.month, now.day);
    // One temperature scale for all days, so the bars compare.
    final temps = [
      for (final d in days) ...[?d.tempMinC, ?d.tempMaxC],
    ];
    final lo = temps.isEmpty ? 0.0 : temps.reduce(math.min);
    final hi = temps.isEmpty ? 1.0 : temps.reduce(math.max);
    final upcoming = days.where((d) => !d.date.isBefore(today));
    final gap =
        upcoming.any((d) => (d.waveMaxM ?? d.swellMaxM) != null) &&
        upcoming.any((d) => (d.waveMaxM ?? d.swellMaxM) == null);
    return Column(
      key: const Key('forecastStrip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayList(
          count: days.length,
          itemBuilder: (i) => _DayCard(
            key: Key('forecastDay-$i'),
            day: days[i],
            utcOffset: utcOffset,
            today: DateUtils.isSameDay(days[i].date, today),
            lo: lo,
            hi: hi,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, top: 2),
          child: Wrap(
            spacing: KoooiTokens.space3,
            runSpacing: KoooiTokens.space1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.seaStateTitle,
                style: theme.bodySmall?.copyWith(
                  color: KoooiTokens.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final k in ['calm', 'moderate', 'rough'])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: seaStateColour(k),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l.seaState(k),
                      style: theme.bodySmall?.copyWith(
                        color: KoooiTokens.textMuted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (gap) ...[
          const SizedBox(height: KoooiTokens.space1),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text(
              l.swellNoData,
              key: const Key('swellNoData'),
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}

/// Shows [visibleRows] day cards and scrolls the rest inside a fixed box,
/// with the scrollbar always showing so it is clear more days are below.
class _DayList extends StatefulWidget {
  const _DayList({required this.count, required this.itemBuilder});
  final int count;
  final Widget Function(int i) itemBuilder;

  static const visibleRows = 3;

  /// A day card's height plus its bottom margin (see [_DayCard]).
  static const rowExtent = 68.0 + KoooiTokens.space2;

  @override
  State<_DayList> createState() => _DayListState();
}

class _DayListState extends State<_DayList> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count <= _DayList.visibleRows) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < widget.count; i++) widget.itemBuilder(i),
        ],
      );
    }
    return SizedBox(
      key: const Key('forecastList'),
      height: _DayList.rowExtent * _DayList.visibleRows,
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _controller,
          primary: false,
          padding: const EdgeInsetsDirectional.only(end: 10),
          itemExtent: _DayList.rowExtent,
          itemCount: widget.count,
          itemBuilder: (context, i) => widget.itemBuilder(i),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    super.key,
    required this.day,
    required this.utcOffset,
    required this.today,
    required this.lo,
    required this.hi,
  });
  final DayForecast day;
  final Duration utcOffset;
  final bool today;
  final double lo;
  final double hi;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final d = day;
    String n(double? v, [int dp = 0]) =>
        v == null ? '–' : fmt.number(v, decimals: dp);
    // The colour goes by the highest forecast: better to expect too much sea
    // than too little.
    final seaM = d.waveHighM ?? d.swellMaxM;
    final sea = seaM == null ? null : seaStateKey(seaM);
    final edge = sea == null
        ? KoooiTokens.colorNeutral300
        : seaStateColour(sea);
    final span = hi - lo == 0 ? 1 : hi - lo;
    final moonAt = moonMomentOf(d.date, utcOffset);
    final moon = moonIlluminationAt(moonAt);
    const numbers = TextStyle(fontFeatures: _tabular);
    return Semantics(
      container: true,
      label: sea == null ? null : '${l.seaStateTitle}: ${l.seaState(sea)}',
      child: Container(
        height: 68,
        margin: const EdgeInsets.only(bottom: KoooiTokens.space2),
        clipBehavior: Clip.antiAlias,
        decoration: _cardDecoration(
          context,
          radius: 18,
        ).copyWith(color: today ? p.blue50 : null),
        child: Row(
          children: [
            Container(width: 5, color: edge),
            const SizedBox(width: 12),
            SizedBox(
              width: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    today ? l.forecastToday : fmt.weekday(d.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    fmt.date(d.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: KoooiTokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: l.moon(moonPhaseAt(moonAt)),
              child: MoonDisc(phase: moon.phase, size: 18),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 36,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (d.weatherCode != null)
                    Tooltip(
                      message: l.weather(d.weatherCode!),
                      child: Icon(
                        weatherIconFilled(d.weatherCode!),
                        size: 26,
                        color: weatherColour(d.weatherCode!),
                      ),
                    ),
                  if ((d.rainChancePct ?? 0) >= 30)
                    Text(
                      '${n(d.rainChancePct)}%',
                      textDirection: _ltr,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E88E5),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                textDirection: _ltr,
                children: [
                  Text(
                    '${n(d.tempMinC)}°',
                    style: numbers.copyWith(
                      color: KoooiTokens.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: d.tempMinC == null || d.tempMaxC == null
                        ? const SizedBox.shrink()
                        : _RangeBar(
                            from: (d.tempMinC! - lo) / span,
                            to: (d.tempMaxC! - lo) / span,
                          ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${n(d.tempMaxC)}°',
                    style: numbers.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: _ltr,
                    children: [
                      Icon(Icons.waves, size: 12, color: p.aqua700),
                      const SizedBox(width: 3),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            seaM == null
                                ? '–'
                                : '${fmt.spread(d.waveMaxM ?? seaM, d.waveSpread, decimals: 1)} m',
                            textDirection: _ltr,
                            maxLines: 1,
                            style: numbers.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if ((d.wavePeriodMaxS ?? d.swellPeriodMaxS) != null)
                    Text(
                      '${n(d.wavePeriodMaxS ?? d.swellPeriodMaxS)} s',
                      textDirection: _ltr,
                      style: numbers.copyWith(
                        fontSize: 11,
                        color: KoooiTokens.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

/// The moon as seen that night: [phase] 0 new, 0.25 first quarter, 0.5
/// full, 0.75 last quarter.
class MoonDisc extends StatelessWidget {
  const MoonDisc({super.key, required this.phase, this.size = 18});
  final double phase;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _MoonPainter(phase)),
  );
}

class _MoonPainter extends CustomPainter {
  _MoonPainter(this.phase);
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = Offset(size.width / 2, size.height / 2);
    final disc = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF3A4763));
    // Lit half (right while waxing), widened or narrowed by the terminator.
    final waxing = phase < 0.5;
    final half = Path()
      ..addArc(disc, waxing ? -math.pi / 2 : math.pi / 2, math.pi)
      ..close();
    final k = math.cos(2 * math.pi * phase);
    final terminator = Path()
      ..addOval(
        Rect.fromCenter(center: c, width: 2 * r * k.abs(), height: 2 * r),
      );
    final lit = Path.combine(
      k > 0 ? PathOperation.difference : PathOperation.union,
      half,
      terminator,
    );
    canvas.drawPath(lit, Paint()..color = const Color(0xFFFFEBB0));
    canvas.drawCircle(
      c,
      r - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = KoooiTokens.colorNeutral300,
    );
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.phase != phase;
}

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

/// Shrinks a small reading to fit a pill (long numbers, large text).
Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);

/// Hour by hour from now to the end of the forecast, scrolled sideways on
/// glass pills: sky, temperature, wind and waves. The current hour is lit
/// in the accent colour; a date marks each midnight.
class HourlyStrip extends StatelessWidget {
  const HourlyStrip({
    super.key,
    required this.hours,
    required this.now,
    this.sunrise,
    this.sunset,
    this.highlightNow = true,
  });
  final List<HourForecast> hours;
  final DateTime now;
  final String? sunrise;
  final String? sunset;

  /// The first hour is "now" (false for a later day in the planner).
  final bool highlightNow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    String n(double? v, [int d = 0]) =>
        v == null ? '–' : fmt.number(v, decimals: d);
    return SizedBox(
      height: 156,
      child: ListView.separated(
        key: const Key('hourlyStrip'),
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        separatorBuilder: (_, _) => const SizedBox(width: KoooiTokens.space2),
        itemBuilder: (context, i) {
          final h = hours[i];
          final first = highlightNow && i == 0;
          final midnight = h.at.hour == 0;
          final night = _isNight(h.at, sunrise, sunset);
          final fg = first ? KoooiTokens.colorNeutral900 : Colors.white;
          final soft = first
              ? KoooiTokens.colorNeutral700
              : Colors.white.withValues(alpha: 0.75);
          final small = TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: soft,
            fontFeatures: _tabular,
          );
          return Container(
            key: Key('hour-$i'),
            width: 62,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 4,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: first ? p.accent : Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: first
                    ? p.accent
                    : Colors.white.withValues(alpha: midnight ? 0.5 : 0.18),
              ),
              boxShadow: first
                  ? [
                      BoxShadow(
                        color: p.accent.withValues(alpha: 0.45),
                        blurRadius: 14,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    color: fg,
                    fontFeatures: _tabular,
                  ),
                ),
                if (h.weatherCode != null)
                  Icon(
                    _skyIcon(h.weatherCode!, night),
                    size: 24,
                    color: first
                        ? KoooiTokens.colorNeutral900
                        : _skyIconColour(h.weatherCode!, night),
                  )
                else
                  const SizedBox(height: 24),
                Text(
                  '${n(h.tempC)}°',
                  textDirection: _ltr,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: fg,
                    fontFeatures: _tabular,
                  ),
                ),
                if (h.windKmh != null)
                  _fit(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (h.windDirDeg != null)
                          _towards(h.windDirDeg!, size: 11, colour: soft)
                        else
                          Icon(Icons.air, size: 11, color: soft),
                        const SizedBox(width: 2),
                        Text(
                          fmt.spread(h.windKmh, h.windSpread),
                          textDirection: _ltr,
                          style: small,
                        ),
                      ],
                    ),
                  ),
                if ((h.waveM ?? h.swellM) case final sea?)
                  _fit(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.waves, size: 11, color: soft),
                        const SizedBox(width: 2),
                        Text(
                          '${fmt.spread(sea, h.waveSpread, decimals: 1)} m',
                          textDirection: _ltr,
                          style: small,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The sea now on a deep-water card: wave height (what a boat feels: wind
/// waves and swell together) as a bold number, the swell part under it, the
/// swell period, and a
/// compass rose whose needle swings to where the swell travels.
class SwellPanel extends StatelessWidget {
  const SwellPanel({super.key, required this.c, required this.now});
  final LiveConditions c;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    String n(double? v, [int d = 0]) =>
        v == null ? '–' : fmt.number(v, decimals: d);
    final soft = Colors.white.withValues(alpha: 0.78);
    return Container(
      key: const Key('swellPanel'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.blue900, p.blue700, p.aqua700],
        ),
        boxShadow: [
          BoxShadow(
            color: p.blue900.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _WaveTexture())),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (c.waveM != null || c.swellM != null)
                        Column(
                          key: const Key('seaHeight'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.waves, size: 18, color: p.aqua100),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    c.waveM == null
                                        ? l.swellHeight
                                        : l.waveHeight,
                                    style: TextStyle(
                                      color: soft,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: fmt.spread(
                                      c.waveM ?? c.swellM,
                                      c.waveSpread,
                                      decimals: 1,
                                    ),
                                    style: TextStyle(
                                      fontSize: c.waveSpread == null ? 48 : 32,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' m · ${fmt.spread((c.waveM ?? c.swellM)! * metresToFeet, spreadTimes(c.waveSpread, metresToFeet), decimals: 1)}\u00a0ft',
                                    style: TextStyle(fontSize: 16, color: soft),
                                  ),
                                ],
                              ),
                              textDirection: _ltr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFeatures: _tabular,
                              ),
                            ),
                            if (c.waveM != null && c.swellM != null)
                              Text(
                                // Isolated, so Arabic keeps the number before its unit.
                                '${l.swellHeight} \u2066${n(c.swellM, 1)} m\u2069',
                                key: const Key('swellHeight'),
                                style: TextStyle(color: soft, fontSize: 12),
                              ),
                          ],
                        ),
                      if (c.swellPeriodS != null) ...[
                        const SizedBox(height: KoooiTokens.space3),
                        Container(
                          key: const Key('swellPeriod'),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            10,
                            6,
                            12,
                            6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              KoooiTokens.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.timer_outlined, size: 16, color: soft),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  l.swellPeriod,
                                  style: TextStyle(color: soft),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${n(c.swellPeriodS)} s',
                                textDirection: _ltr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (c.swellDirDeg != null) ...[
                  const SizedBox(width: KoooiTokens.space3),
                  Column(
                    key: const Key('swellDirection'),
                    children: [
                      Semantics(
                        label: l.swellFrom(c.swellDirDeg!.round().toString()),
                        excludeSemantics: true,
                        child: CompassRose(
                          key: const Key('swellArrow'),
                          fromDeg: c.swellDirDeg!,
                          size: 112,
                          accent: p.accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        compass(c.swellDirDeg!),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        l.swellFrom(c.swellDirDeg!.round().toString()),
                        style: TextStyle(color: soft, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fine wave lines across the swell card.
class _WaveTexture extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.06);
    for (var y = 14.0; y < size.height + 10; y += 16) {
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 6) {
        path.lineTo(x, y + math.sin(x / 22 + y / 30) * 3.5);
      }
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(_WaveTexture old) => false;
}

/// A compass rose with a needle pointing where something travels, given
/// the bearing it comes from. The needle swings into place on first show.
/// Never mirrored: north is always up.
class CompassRose extends StatelessWidget {
  const CompassRose({
    super.key,
    required this.fromDeg,
    this.size = 112,
    this.accent = KoooiTokens.colorSun400,
  });
  final double fromDeg;
  final double size;
  final Color accent;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: fromDeg - 140, end: fromDeg),
    duration: _motion(context, 1400),
    curve: Curves.elasticOut,
    builder: (context, deg, _) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CompassPainter(
          deg,
          accent,
          Theme.of(context).textTheme.labelSmall ?? const TextStyle(),
        ),
      ),
    ),
  );
}

class _CompassPainter extends CustomPainter {
  _CompassPainter(this.fromDeg, this.accent, this.font);
  final double fromDeg;
  final Color accent;

  /// The app's text style, so the letters use the app font.
  final TextStyle font;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      c,
      r - 1,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.drawCircle(
      c,
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      c,
      r * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.15),
    );
    // Ticks every 11.25°, longer at the cardinal points.
    for (var i = 0; i < 32; i++) {
      final a = i * math.pi / 16;
      final major = i % 8 == 0;
      final len = major ? 9.0 : (i.isEven ? 6.0 : 3.5);
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + dir * (r - 4),
        c + dir * (r - 4 - len),
        Paint()
          ..strokeWidth = major ? 2 : 1
          ..color = Colors.white.withValues(alpha: major ? 0.8 : 0.35),
      );
    }
    for (final (label, a) in [
      ('N', 0.0),
      ('E', math.pi / 2),
      ('S', math.pi),
      ('W', 3 * math.pi / 2),
    ]) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: font.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: label == 'N' ? accent : Colors.white.withValues(alpha: 0.85),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = c + Offset(math.sin(a), -math.cos(a)) * (r - 22);
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }

    // Needle: the bright tip points where the swell travels.
    final to = (fromDeg + 180) * math.pi / 180;
    final dir = Offset(math.sin(to), -math.cos(to));
    final side = Offset(-dir.dy, dir.dx);
    final tip = c + dir * (r * 0.62);
    final tail = c - dir * (r * 0.5);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((c + side * 7).dx, (c + side * 7).dy)
      ..lineTo((c - side * 7).dx, (c - side * 7).dy)
      ..close();
    final back = Path()
      ..moveTo(tail.dx, tail.dy)
      ..lineTo((c + side * 7).dx, (c + side * 7).dy)
      ..lineTo((c - side * 7).dx, (c - side * 7).dy)
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..color = accent.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(head, Paint()..color = accent);
    canvas.drawPath(back, Paint()..color = Colors.white.withValues(alpha: 0.7));
    canvas.drawCircle(c, 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(c, 2.5, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.fromDeg != fromDeg || old.accent != accent;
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
              height: 6,
              decoration: BoxDecoration(
                color: KoooiTokens.colorNeutral300.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Positioned(
              left: box.maxWidth * from.clamp(0, 1),
              width: math.max(8, box.maxWidth * (to - from).clamp(0, 1)),
              child: Container(
                height: 6,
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
    final p = context.palette;
    final colour = p.primary;
    return Container(
      key: const Key('tideNow'),
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 12, 4),
      decoration: BoxDecoration(
        color: p.blue50,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(
            rising ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            color: colour,
            size: 18,
          ),
          const SizedBox(width: KoooiTokens.space1),
          Text(
            rising ? l.tideRising : l.tideFalling,
            style: TextStyle(fontWeight: FontWeight.w800, color: colour),
          ),
          Text(
            ' · ${next.high ? l.tideHigh : l.tideLow} ',
            style: const TextStyle(color: KoooiTokens.textMuted),
          ),
          Text(
            _hm(next.at),
            textDirection: _ltr,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontFeatures: _tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// The modelled sea level as a smooth curve over an ocean fill, with high
/// and low water labelled on the curve and a glowing dot at now. The curve
/// draws in from the left on first show. Charts are never mirrored for
/// right-to-left languages.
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

  /// Coral for now: stands out from the blues without reading as danger.
  static const nowColour = Color(0xFFFF7A45);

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
        child: SizedBox(
          key: const Key('tideChart'),
          height: 196,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: _motion(context, 1100),
            curve: Curves.easeOutCubic,
            builder: (context, reveal, _) => CustomPaint(
              painter: _TidePainter(
                curve: curve,
                tides: tides,
                now: now,
                reveal: reveal,
                lineStart: p.blue700,
                lineEnd: p.aqua500,
                fillTop: p.aqua500.withValues(alpha: 0.5),
                fillBottom: p.blue50.withValues(alpha: 0.05),
                nowColour: nowColour,
                nowLabel: l.tideChartNow,
                dayLabel: fmt.date,
                heightLabel: (m) => '${fmt.number(m, decimals: 2)} m',
                text: Theme.of(context).textTheme.bodySmall!,
              ),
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
    required this.reveal,
    required this.lineStart,
    required this.lineEnd,
    required this.fillTop,
    required this.fillBottom,
    required this.nowColour,
    required this.nowLabel,
    required this.dayLabel,
    required this.heightLabel,
    required this.text,
  });
  final List<({DateTime at, double heightM})> curve;
  final List<Tide> tides;
  final DateTime now;
  final double reveal;
  final Color lineStart;
  final Color lineEnd;
  final Color fillTop;
  final Color fillBottom;
  final Color nowColour;
  final String nowLabel;
  final String Function(DateTime) dayLabel;
  final String Function(double) heightLabel;
  final TextStyle text;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 40.0;
    const bottom = 40.0;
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
    final shown = size.width * reveal;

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
    final base = size.height - bottom + 14;

    // Day boundaries, with the day's date under the axis.
    final grid = Paint()
      ..color = KoooiTokens.colorNeutral300
      ..strokeWidth = 1;
    void label(
      String s,
      Offset at, {
      Color? colour,
      bool bold = false,
      double fontSize = 11,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: text.copyWith(
            color: colour ?? KoooiTokens.textMuted,
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (at.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(dx, at.dy));
    }

    var midnight = DateTime(t0.year, t0.month, t0.day + 1);
    while (midnight.isBefore(curve.last.at)) {
      final mx = x(midnight);
      for (var dy = top - 10; dy < base; dy += 6) {
        canvas.drawLine(Offset(mx, dy), Offset(mx, dy + 3), grid);
      }
      label(dayLabel(midnight), Offset(mx + 26, base + 6));
      midnight = DateTime(midnight.year, midnight.month, midnight.day + 1);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, shown, size.height));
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
        ).createShader(Rect.fromLTWH(0, top, size.width, base - top)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(colors: [lineStart, lineEnd])
            .createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // High and low water, labelled on the curve once it has drawn in.
    for (final t in tides) {
      if (t.at.isBefore(t0) || t.at.isAfter(curve.last.at)) continue;
      final at = Offset(x(t.at), y(t.heightM));
      if (at.dx > shown) continue;
      canvas.drawCircle(at, 5.5, Paint()..color = Colors.white);
      canvas.drawCircle(at, 3.5, Paint()..color = t.high ? lineStart : lineEnd);
      final dy = t.high ? at.dy - 34 : at.dy + 8;
      label(_hm(t.at), Offset(at.dx, dy), colour: text.color, bold: true);
      label(heightLabel(t.heightM), Offset(at.dx, dy + 14), fontSize: 10);
    }

    if (!now.isBefore(t0) && !now.isAfter(curve.last.at)) {
      final nx = x(now);
      if (nx <= shown) {
        final nowLine = Paint()
          ..color = nowColour.withValues(alpha: 0.6)
          ..strokeWidth = 1.5;
        for (var dy = top - 14; dy < base; dy += 7) {
          canvas.drawLine(Offset(nx, dy), Offset(nx, dy + 4), nowLine);
        }
        // A glowing dot where now meets the curve.
        final i = curve.lastIndexWhere((p) => !p.at.isAfter(now));
        if (i >= 0 && i < curve.length - 1) {
          final a = curve[i];
          final b = curve[i + 1];
          final f =
              now.difference(a.at).inMinutes /
              math.max(1, b.at.difference(a.at).inMinutes);
          final m = a.heightM + (b.heightM - a.heightM) * f;
          final dot = Offset(nx, y(m));
          canvas.drawCircle(
            dot,
            14,
            Paint()
              ..color = nowColour.withValues(alpha: 0.45)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
          );
          canvas.drawCircle(dot, 7, Paint()..color = Colors.white);
          canvas.drawCircle(dot, 4.5, Paint()..color = nowColour);
        }
        label(nowLabel, Offset(nx, base + 6), colour: nowColour, bold: true);
      }
    }
  }

  @override
  bool shouldRepaint(_TidePainter old) =>
      old.curve != curve ||
      old.now != now ||
      old.reveal != reveal ||
      old.lineStart != lineStart;
}

/// A link to the official sea warnings, shown wherever conditions are.
class OfficialAdvisoriesLink extends ConsumerWidget {
  const OfficialAdvisoriesLink({
    super.key,
    required this.lat,
    required this.lng,
  });
  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final source = officialWarningsAt(lat, lng);
    return Card(
      key: const Key('officialAdvisories'),
      child: ListTile(
        leading: const Icon(Icons.campaign_outlined),
        title: Text(l.officialAdvisories(source.name)),
        subtitle: Text(l.officialAdvisoriesNote),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => ref.read(linkOpenerProvider)(source.url),
      ),
    );
  }
}
