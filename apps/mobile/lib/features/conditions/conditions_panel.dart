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

/// Live weather now, the next days, and the modelled tide curve, with the
/// source and data time always visible (FR-04, doc 06).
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
    final facts = <(IconData, String, String)>[
      if (c.weatherCode != null)
        (
          weatherIcon(c.weatherCode!),
          l.weatherCardTitle,
          l.weather(c.weatherCode!),
        ),
      if (c.tempC != null) (Icons.thermostat, l.liveAir, '${n(c.tempC!)} °C'),
      if (c.windKmh != null) (Icons.air, l.liveWind, '${n(c.windKmh!)} km/h'),
      if (c.rainChancePct != null)
        (Icons.umbrella_outlined, l.liveRain, '${n(c.rainChancePct!)}%'),
      if (c.waveM != null) (Icons.waves, l.liveWaves, '${n(c.waveM!, 1)} m'),
      if (c.wavePeriodS != null)
        (Icons.timelapse, l.liveWavePeriod, '${n(c.wavePeriodS!)} s'),
      if (c.seaTempC != null) (Icons.water, l.liveSea, '${n(c.seaTempC!)} °C'),
      if (tides.high != null)
        (Icons.arrow_upward, l.liveHighTide, _hm(tides.high!.at)),
      if (tides.low != null)
        (Icons.arrow_downward, l.liveLowTide, _hm(tides.low!.at)),
      if (c.sunrise != null) (Icons.wb_twilight, l.liveSunrise, c.sunrise!),
      if (c.sunset != null)
        (Icons.nights_stay_outlined, l.liveSunset, c.sunset!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: KoooiTokens.space4,
          runSpacing: KoooiTokens.space2,
          children: [
            for (final (icon, label, value) in facts)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: KoooiTokens.space1),
                  Flexible(child: Text('$label: ')),
                  // Numbers and units stay left to right in Arabic.
                  Text(value, textDirection: TextDirection.ltr),
                ],
              ),
            if (c.windDirDeg != null) WindArrow(degrees: c.windDirDeg!),
          ],
        ),
        if (c.days.length > 1) ...[
          const SizedBox(height: KoooiTokens.space3),
          Text(l.forecastTitle, style: theme.titleSmall),
          const SizedBox(height: KoooiTokens.space1),
          ForecastStrip(days: c.days, now: now),
        ],
        if (c.tideCurve.length > 2) ...[
          const SizedBox(height: KoooiTokens.space3),
          Text(l.tideChartTitle, style: theme.titleSmall),
          const SizedBox(height: KoooiTokens.space1),
          TideChart(curve: c.tideCurve, tides: c.tides, now: now),
        ],
        const SizedBox(height: KoooiTokens.space2),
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

/// An arrow showing where the wind blows to, with the bearing it comes from.
class WindArrow extends StatelessWidget {
  const WindArrow({super.key, required this.degrees});
  final double degrees;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = l.liveWindFrom(degrees.round().toString());
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        key: const Key('windArrow'),
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icons.navigation points north; wind from N blows south.
          Transform.rotate(
            angle: (degrees + 180) * math.pi / 180,
            child: const Icon(Icons.navigation, size: 18),
          ),
          const SizedBox(width: KoooiTokens.space1),
          Text(label),
        ],
      ),
    );
  }
}

/// One column per forecast day: weather, high and low, rain, wind.
class ForecastStrip extends StatelessWidget {
  const ForecastStrip({super.key, required this.days, required this.now});
  final List<DayForecast> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    String n(double? v) => v == null ? '–' : fmt.number(v, decimals: 0);
    final today = DateTime(now.year, now.month, now.day);
    return Row(
      key: const Key('forecastStrip'),
      children: [
        for (final d in days.take(3))
          Expanded(
            child: Container(
              margin: const EdgeInsetsDirectional.only(end: KoooiTokens.space2),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space2),
              decoration: BoxDecoration(
                color: context.palette.blue50,
                borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
              ),
              child: Column(
                children: [
                  Text(
                    DateUtils.isSameDay(d.date, today)
                        ? l.forecastToday
                        : fmt.date(d.date),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (d.weatherCode != null)
                    Tooltip(
                      message: l.weather(d.weatherCode!),
                      child: Icon(weatherIcon(d.weatherCode!)),
                    ),
                  Text(
                    '${n(d.tempMaxC)}° / ${n(d.tempMinC)}°',
                    textDirection: TextDirection.ltr,
                  ),
                  if (d.rainChancePct != null)
                    Text(
                      '☂ ${n(d.rainChancePct)}%',
                      textDirection: TextDirection.ltr,
                    ),
                  if (d.windMaxKmh != null)
                    Text(
                      '${n(d.windMaxKmh)} km/h',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: KoooiTokens.textMuted),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The modelled sea level as a curve, with high and low water marked and a
/// line at now. Charts are never mirrored for right-to-left languages.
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
    final p = context.palette;
    final summary = [
      for (final t in tides) '${t.high ? l.tideHigh : l.tideLow} ${_hm(t.at)}',
    ].join(', ');
    return Semantics(
      label: '${l.tideChartTitle}. $summary',
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          key: const Key('tideChart'),
          height: 140,
          width: double.infinity,
          child: CustomPaint(
            painter: _TidePainter(
              curve: curve,
              tides: tides,
              now: now,
              line: p.primary,
              fill: p.aqua100,
              nowColour: KoooiTokens.danger,
              nowLabel: l.tideChartNow,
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
    required this.fill,
    required this.nowColour,
    required this.nowLabel,
    required this.text,
  });
  final List<({DateTime at, double heightM})> curve;
  final List<Tide> tides;
  final DateTime now;
  final Color line;
  final Color fill;
  final Color nowColour;
  final String nowLabel;
  final TextStyle text;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 18.0;
    const bottom = 18.0;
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

    final path = Path()..moveTo(x(curve.first.at), y(curve.first.heightM));
    for (final p in curve.skip(1)) {
      path.lineTo(x(p.at), y(p.heightM));
    }
    final area = Path.from(path)
      ..lineTo(x(curve.last.at), size.height - bottom)
      ..lineTo(x(curve.first.at), size.height - bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    void label(String s, Offset at, {Color? colour}) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: text.copyWith(color: colour ?? text.color, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (at.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(dx, at.dy));
    }

    // Day boundaries.
    final grid = Paint()
      ..color = KoooiTokens.colorNeutral100
      ..strokeWidth = 1;
    var midnight = DateTime(t0.year, t0.month, t0.day + 1);
    while (midnight.isBefore(curve.last.at)) {
      final mx = x(midnight);
      canvas.drawLine(Offset(mx, top), Offset(mx, size.height - bottom), grid);
      midnight = DateTime(midnight.year, midnight.month, midnight.day + 1);
    }

    for (final t in tides) {
      if (t.at.isBefore(t0) || t.at.isAfter(curve.last.at)) continue;
      final at = Offset(x(t.at), y(t.heightM));
      canvas.drawCircle(at, 3.5, Paint()..color = line);
      label(
        _hm(t.at),
        t.high ? Offset(at.dx, at.dy - 16) : Offset(at.dx, at.dy + 4),
      );
    }

    if (!now.isBefore(t0) && !now.isAfter(curve.last.at)) {
      final nx = x(now);
      canvas.drawLine(
        Offset(nx, top),
        Offset(nx, size.height - bottom),
        Paint()
          ..color = nowColour
          ..strokeWidth = 1.5,
      );
      label(nowLabel, Offset(nx, size.height - bottom + 2), colour: nowColour);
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
