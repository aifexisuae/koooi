import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/conditions_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import '../conditions/conditions_panel.dart';
import 'planner_state.dart';
import 'planner_widgets.dart';
import 'tide_scene.dart';

/// "One timeline" (design of 26 Dec 2026): feeding windows, tide, wind,
/// waves and rain of the selected day on one clock, with the values at the
/// hour being looked at. Hidden when the provider sent no hours for the day.
class HourTimelineCard extends ConsumerWidget {
  const HourTimelineCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(plannerConditionsProvider).value;
    final date = ref.watch(plannerDateProvider);
    final hours = c == null ? const <HourForecast>[] : hoursOn(c, date);
    if (c == null || hours.isEmpty) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final p = context.palette;
    final now = ref.watch(plannerNowProvider);
    final moment = ref.watch(plannerMomentProvider);
    final point = ref.watch(plannerPointProvider);
    final hour = hourOn(date, moment);
    final isNow = ref.watch(plannerIsNowProvider);
    final r = ref.watch(plannerReadingsProvider);
    final level = tideLevelAt(c, moment);
    final tide = tideThrough(c, date);
    final bands = feedingBands(
      date,
      now,
      point.lat,
      point.lng,
      ref.watch(plannerUtcOffsetProvider),
    );

    String time(double x) =>
        fmt.time(date.add(Duration(minutes: (x * 60 + 1e-6).floor())));
    String unit(double? v, String u, [int d = 0]) =>
        v == null ? '–' : '\u2066${fmt.number(v, decimals: d)} $u\u2069';
    String span(double? v, Spread? s, String u, [int d = 0]) =>
        v == null ? '–' : '\u2066${fmt.spread(v, s, decimals: d)} $u\u2069';
    final inBand = bands
        .where((b) => hour >= b.start && hour < b.end)
        .firstOrNull;
    final nextBand = bands.where((b) => b.start > hour).firstOrNull;
    final feeding = inBand != null
        ? '${inBand.major ? l.windowMajor : l.windowMinor} · '
              '${l.windowUntil(time(inBand.end))}'
        : nextBand != null
        ? l.planFeedingNext(time(nextBand.start))
        : l.planFeedingNone;

    List<double?> values(double? Function(HourForecast) f) {
      final out = List<double?>.filled(24, null);
      for (final x in hours) {
        out[x.at.hour] = f(x);
      }
      return out;
    }

    // The bars show the highest forecast.
    final wind = values((x) => x.windHighKmh);
    final waves = values((x) => x.waveHighM);
    final rain = values((x) => x.rainChancePct);
    final weather = [
      if (r.tempC != null) unit(r.tempC, '°C'),
      if (r.weatherCode != null) l.weather(r.weatherCode!),
      if (isNow && c.seaTempC != null) '${l.liveSea} ${unit(c.seaTempC, '°C')}',
    ].join(' · ');

    return Card(
      key: const Key('hourTimeline'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.hourlyTitle,
              style: theme.bodyMedium?.copyWith(
                color: KoooiTokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              isNow
                  ? l.planHourNow(fmt.time(moment))
                  : l.planHourAt(fmt.time(moment)),
              key: const Key('timelineWhen'),
              style: theme.titleLarge,
            ),
            if (weather.isNotEmpty) Text(weather, style: theme.bodyMedium),
            const SizedBox(height: KoooiTokens.space2),
            HourScrubber(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Lane(
                    icon: Icons.phishing_rounded,
                    label: l.planFeeding,
                    value: feeding,
                    valueKey: const Key('timelineFeeding'),
                    height: 24,
                    painter: _BandPainter(hour, bands, p),
                  ),
                  if (tide.isNotEmpty)
                    _Lane(
                      icon: Icons.show_chart_rounded,
                      label: l.tideCardTitle,
                      value: unit(level, 'm', 2),
                      height: 84,
                      painter: _TidePainter(hour, tide, p),
                    ),
                  if (wind.any((v) => v != null))
                    _Lane(
                      icon: Icons.air,
                      label: l.liveWind,
                      value:
                          '${span(r.windKmh, r.windSpread, 'km/h')}'
                          '${r.windDirDeg == null ? '' : ' ${compass(r.windDirDeg!)}'}',
                      height: 56,
                      painter: _BarPainter(hour, wind, p.blue500, 20),
                    ),
                  if (waves.any((v) => v != null))
                    _Lane(
                      icon: Icons.waves,
                      label: l.liveWaves,
                      value: span(r.waveM, r.waveSpread, 'm', 1),
                      height: 48,
                      painter: _BarPainter(hour, waves, p.aqua700, 1.5),
                    ),
                  if (rain.any((v) => v != null))
                    _Lane(
                      icon: Icons.water_drop_outlined,
                      label: l.liveRain,
                      value: r.rainChancePct == null
                          ? '–'
                          : fmt.percent(r.rainChancePct! / 100),
                      height: 40,
                      painter: _BarPainter(
                        hour,
                        rain,
                        KoooiTokens.colorNeutral500,
                        100,
                      ),
                    ),
                  const SizedBox(height: KoooiTokens.space1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final x in const [0, 6, 12, 18])
                        Expanded(
                          child: Text(
                            time(x.toDouble()),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.labelSmall?.copyWith(
                              color: KoooiTokens.textMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: KoooiTokens.space2),
            Text(
              l.planScrubHint,
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One condition: its name and value above its own 24-hour chart.
class _Lane extends StatelessWidget {
  const _Lane({
    required this.icon,
    required this.label,
    required this.value,
    required this.height,
    required this.painter,
    this.valueKey,
  });
  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;
  final double height;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: KoooiTokens.space3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wraps to a second line rather than cutting a long translation.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: KoooiTokens.textMuted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: KoooiTokens.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              key: valueKey,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: KoooiTokens.space1),
        SizedBox(
          height: height,
          child: CustomPaint(painter: painter),
        ),
      ],
    ),
  );
}

void _marker(Canvas canvas, Size size, double hour) {
  final x = hour / 24 * size.width;
  canvas.drawLine(
    Offset(x, 0),
    Offset(x, size.height),
    Paint()
      ..color = KoooiTokens.danger
      ..strokeWidth = 2,
  );
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.hour, this.bands, this.p);
  final double hour;
  final List<({double start, double end, bool major})> bands;
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    const r = Radius.circular(6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = KoooiTokens.colorNeutral100,
    );
    for (final b in bands) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          b.start / 24 * size.width,
          // Minor windows are shorter as well as paler.
          b.major ? 0 : 6,
          b.end / 24 * size.width,
          size.height - (b.major ? 0 : 6),
          r,
        ),
        Paint()
          ..color = b.major
              ? p.accent
              : Color.lerp(p.accent, Colors.white, 0.45)!,
      );
    }
    _marker(canvas, size, hour);
  }

  @override
  bool shouldRepaint(_BandPainter old) => true;
}

class _TidePainter extends CustomPainter {
  _TidePainter(this.hour, this.tide, this.p);
  final double hour;
  final List<(double, double)> tide;
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = tide.map((t) => t.$2).reduce(math.min);
    final hi = tide.map((t) => t.$2).reduce(math.max);
    final span = math.max(hi - lo, 0.3);
    final centre = (hi + lo) / 2;
    Offset at((double, double) t) => Offset(
      t.$1 / 24 * size.width,
      size.height * 0.46 - (t.$2 - centre) / span * size.height * 0.76,
    );
    final line = Path()..moveTo(at(tide.first).dx, at(tide.first).dy);
    for (final t in tide.skip(1)) {
      line.lineTo(at(t).dx, at(t).dy);
    }
    final area = Path.from(line)
      ..lineTo(at(tide.last).dx, size.height)
      ..lineTo(at(tide.first).dx, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = p.aqua100)
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = p.aqua700,
      );
    _marker(canvas, size, hour);
  }

  @override
  bool shouldRepaint(_TidePainter old) => true;
}

/// Hourly bars. The scale starts at [floor], so a calm day looks calm.
class _BarPainter extends CustomPainter {
  _BarPainter(this.hour, this.values, this.colour, this.floor);
  final double hour;
  final List<double?> values;
  final Color colour;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    final top = values.whereType<double>().fold(floor, math.max);
    final w = size.width / 24;
    for (var i = 0; i < 24; i++) {
      final v = values[i];
      if (v == null) continue;
      final height = math.max(2.0, v / top * size.height);
      canvas.drawRRect(
        RRect.fromLTRBR(
          i * w + 1.5,
          size.height - height,
          (i + 1) * w - 1.5,
          size.height,
          const Radius.circular(3),
        ),
        Paint()..color = colour,
      );
    }
    _marker(canvas, size, hour);
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}
