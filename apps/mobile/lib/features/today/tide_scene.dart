import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../ui/labels.dart';
import '../conditions/conditions_panel.dart';
import 'planner_state.dart';
import 'planner_widgets.dart';

/// "Living tide" (design of 26 Dec 2026): the top of the planner home is the
/// day's tide under a sky that follows the hour. Sliding across it looks at
/// any hour of the selected day. It shows modelled levels and moon windows
/// only, never a score or a catch probability (FR-04).

/// Sunrise and sunset of [date] in hours, or 6:00 and 18:00 without them.
({double rise, double set}) sunHours(LiveConditions? c, DateTime date) {
  final d = dayForecastFor(c, date);
  return (
    rise: (minutesOf(d?.sunrise) ?? 6 * 60) / 60,
    set: (minutesOf(d?.sunset) ?? 18 * 60) / 60,
  );
}

/// Sky colours, top and bottom, at [hour]. Kept dark enough for white text.
(Color, Color) tideSky(double hour, double rise, double set, KoooiPalette p) {
  const nightTop = Color(0xFF0A1434);
  const nightLow = Color(0xFF163060);
  final dayTop = Color.lerp(p.blue700, p.blue900, 0.2)!;
  final dayLow = p.blue700;
  final stops = <(double, Color, Color)>[
    (0, nightTop, nightLow),
    (rise - 1.5, nightTop, nightLow),
    (rise, const Color(0xFF343C78), const Color(0xFFA8483A)),
    (rise + 1.8, dayTop, dayLow),
    (set - 2, dayTop, dayLow),
    (set, const Color(0xFF4A3470), const Color(0xFFA8443A)),
    (set + 1.4, nightTop, nightLow),
    (24, nightTop, nightLow),
  ];
  for (var i = 0; i + 1 < stops.length; i++) {
    final (a, topA, lowA) = stops[i];
    final (b, topB, lowB) = stops[i + 1];
    if (hour <= b) {
      final f = b <= a ? 1.0 : ((hour - a) / (b - a)).clamp(0.0, 1.0);
      return (Color.lerp(topA, topB, f)!, Color.lerp(lowA, lowB, f)!);
    }
  }
  return (nightTop, nightLow);
}

/// Turns taps and sideways drags on a 24-hour chart into an hour, and gives
/// screen readers a slider with half-hour steps. Time runs left to right in
/// every language, like the app's other charts.
class HourScrubber extends ConsumerWidget {
  const HourScrubber({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final date = ref.watch(plannerDateProvider);
    final moment = ref.watch(plannerMomentProvider);
    final hour = hourOn(date, moment);
    final notifier = ref.read(plannerHourProvider.notifier);
    String at(double h) => fmt.time(
      date.add(Duration(minutes: (h.clamp(0, planLastHour) * 60).round())),
    );
    return LayoutBuilder(
      builder: (context, box) {
        void pick(Offset local) {
          final next = local.dx / box.maxWidth * 24;
          if (next.floor() != hour.floor()) HapticFeedback.selectionClick();
          notifier.set(next);
        }

        return Semantics(
          slider: true,
          label: l.planTimeOfDay,
          value: at(hour),
          increasedValue: at(hour + 0.5),
          decreasedValue: at(hour - 0.5),
          onIncrease: () => notifier.set(hour + 0.5),
          onDecrease: () => notifier.set(hour - 0.5),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (d) => pick(d.localPosition),
            onHorizontalDragStart: (d) => pick(d.localPosition),
            onHorizontalDragUpdate: (d) => pick(d.localPosition),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// The hero of the planner home. [actions] and [place] come from the screen.
class TideHero extends ConsumerWidget {
  const TideHero({
    super.key,
    required this.leading,
    required this.actions,
    required this.place,
    this.overlap = 44,
  });
  final Widget leading;
  final List<Widget> actions;
  final Widget place;

  /// How far the first card rises over the water.
  final double overlap;

  static const sceneHeight = 214.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final p = context.palette;
    final c = ref.watch(plannerConditionsProvider).value;
    final date = ref.watch(plannerDateProvider);
    final moment = ref.watch(plannerMomentProvider);
    final now = ref.watch(nowProvider);
    final point = ref.watch(plannerPointProvider);
    final isNow = ref.watch(plannerIsNowProvider);
    final hour = hourOn(date, moment);
    final sun = sunHours(c, date);
    final (top, low) = tideSky(hour, sun.rise, sun.set, p);

    final code =
        ref.watch(plannerReadingsProvider).weatherCode ??
        dayForecastFor(c, date)?.weatherCode;
    final headline = switch (c?.tideStateAt(moment)) {
      'rising' => l.planTideUp,
      'falling' => l.planTideDown,
      'high' => l.liveHighTide,
      'low' => l.liveLowTide,
      // Inland or past the tide model: the weather, else just the day.
      _ => code == null ? fmt.dateLong(date) : l.weather(code),
    };
    final next = c?.tides.where((t) => t.at.isAfter(moment)).firstOrNull;
    final when = isNow
        ? l.planHourNow(fmt.time(moment))
        : l.planHourAt(fmt.time(moment));

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : KoooiTokens.motionFast,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, low],
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: IconTheme.merge(
          data: const IconThemeData(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(
                  top: MediaQuery.paddingOf(context).top + KoooiTokens.space1,
                  start: KoooiTokens.space3,
                  end: KoooiTokens.space3,
                ),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      // The logo gives way on narrow phones with large text.
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: leading,
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: KoooiTokens.space5,
                ),
                child: Column(
                  key: const Key('todayHero'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.plannerTitle,
                      style: theme.titleSmall?.copyWith(color: Colors.white),
                    ),
                    place,
                    const SizedBox(height: KoooiTokens.space2),
                    Text(
                      dayOf(now) == date ? when : '${fmt.date(date)} · $when',
                      key: const Key('tideWhen'),
                      style: theme.titleSmall?.copyWith(color: Colors.white),
                    ),
                    Text(
                      headline,
                      key: const Key('tideHeadline'),
                      style: theme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 36,
                        letterSpacing: -0.8,
                      ),
                    ),
                    if (next != null)
                      Text(
                        '${next.high ? l.liveHighTide : l.liveLowTide} · '
                        '${fmt.time(next.at)} · '
                        '\u2066${fmt.number(next.heightM, decimals: 2)} m\u2069',
                        key: const Key('tideNext'),
                        style: theme.titleMedium?.copyWith(color: Colors.white),
                      ),
                  ],
                ),
              ),
              HourScrubber(
                key: const Key('tideScene'),
                child: SizedBox(
                  height: sceneHeight + overlap,
                  child: CustomPaint(
                    painter: _ScenePainter(
                      hour: hour,
                      rise: sun.rise,
                      set: sun.set,
                      tide: tideThrough(c, date),
                      turns: [
                        if (c != null)
                          for (final t in tidesOn(c, date))
                            if (t.high)
                              (hourOn(date, t.at), t.heightM, fmt.time(t.at)),
                      ],
                      windows: feedingBands(
                        date,
                        now,
                        point.lat,
                        point.lng,
                        ref.watch(phoneUtcOffsetProvider),
                      ),
                      ticks: [
                        for (final h in const [6, 12, 18])
                          (h, fmt.time(date.add(Duration(hours: h)))),
                      ],
                      palette: p,
                      overlap: overlap,
                      textStyle: theme.labelMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The moon's feeding windows on [date] as hours, cut at midnight. The
/// neighbouring days are included so a window over midnight shows on both.
List<({double start, double end, bool major})> feedingBands(
  DateTime date,
  DateTime now,
  double lat,
  double lng,
  Duration utcOffset,
) {
  final seen = <int>{};
  final out = <({double start, double end, bool major})>[];
  for (final day in [-1, 0, 1]) {
    final moment = momentOn(
      DateTime(date.year, date.month, date.day + day),
      now,
    );
    for (final w in feedingWindows(
      moment,
      lat: lat,
      lng: lng,
      utcOffset: utcOffset,
    )) {
      final start = hourOn(date, w.start);
      final end = hourOn(date, w.end);
      if (end <= 0 || start >= 24) continue;
      if (!seen.add((start * 2).round())) continue;
      out.add((
        start: math.max(0, start),
        end: math.min(24, end),
        major: w.kind == WindowKind.major,
      ));
    }
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.hour,
    required this.rise,
    required this.set,
    required this.tide,
    required this.turns,
    required this.windows,
    required this.ticks,
    required this.palette,
    required this.overlap,
    required this.textStyle,
    required this.textScaler,
  });
  final double hour;
  final double rise;
  final double set;
  final List<(double, double)> tide;
  final List<(double, double, String)> turns;
  final List<({double start, double end, bool major})> windows;
  final List<(int, String)> ticks;
  final KoooiPalette palette;
  final double overlap;
  final TextStyle textStyle;
  final TextScaler textScaler;

  static const _coral = KoooiTokens.colorCoral500;

  @override
  void paint(Canvas canvas, Size size) {
    final bedTop = size.height - overlap - 34;
    final mid = bedTop - 80;
    double x(double h) => h / 24 * size.width;

    // Scale to the day's own range, but never blow a tiny tide up.
    var lo = 0.0;
    var hi = 0.0;
    if (tide.isNotEmpty) {
      lo = tide.map((t) => t.$2).reduce(math.min);
      hi = tide.map((t) => t.$2).reduce(math.max);
    }
    final centre = (lo + hi) / 2;
    final half = math.max((hi - lo) / 2, 0.15);
    double y(double m) => mid - (m - centre) / half * 42;

    // Where the tide model has no data the water is flat and unlabelled.
    double? level(double h) {
      if (tide.isEmpty || h < tide.first.$1 || h > tide.last.$1) return null;
      for (var i = 0; i + 1 < tide.length; i++) {
        final (a, ya) = tide[i];
        final (b, yb) = tide[i + 1];
        if (h >= a && h <= b) return lerpDouble(ya, yb, (h - a) / (b - a));
      }
      return tide.last.$2;
    }

    double surface(double h) {
      if (tide.isEmpty) return mid;
      final v = level(h.clamp(tide.first.$1, tide.last.$1).toDouble());
      return y(v ?? centre);
    }

    // Sun by day, moon by night, crossing left to right with the hour.
    final day = hour >= rise && hour <= set;
    final length = set - rise;
    final f = day
        ? (hour - rise) / length
        : ((hour - set) % 24) / (24 - length);
    canvas.drawCircle(
      Offset(
        x(hour).clamp(30, size.width - 30),
        34 + (1 - math.sin(math.pi * f)) * 70,
      ),
      22,
      Paint()..color = day ? palette.accent : const Color(0xFFE9EEF8),
    );

    final land = Color.lerp(palette.blue900, Colors.black, 0.25)!;
    _island(
      canvas,
      Offset(size.width * 0.38, mid + (tide.isEmpty ? -12 : 10)),
      land,
    );

    final water = Path()..moveTo(0, size.height);
    final crest = Path();
    for (var i = 0; i <= 144; i++) {
      final h = i / 6;
      water.lineTo(x(h), surface(h));
      if (level(h) != null) {
        if (h == 0 || level(h - 1 / 6) == null) {
          crest.moveTo(x(h), surface(h));
        } else {
          crest.lineTo(x(h), surface(h));
        }
      }
    }
    water
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      water,
      Paint()..color = Color.lerp(palette.aqua700, palette.blue900, 0.45)!,
    );

    canvas.save();
    canvas.clipPath(water);
    for (final w in windows) {
      canvas.drawRect(
        Rect.fromLTRB(x(w.start), 0, x(w.end), bedTop),
        Paint()
          ..color = w.major
              ? palette.accent
              : Color.lerp(palette.accent, Colors.white, 0.45)!,
      );
    }
    canvas.restore();
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white,
    );

    // The sea bed carries the hours.
    canvas.drawRect(
      Rect.fromLTRB(0, bedTop, size.width, size.height),
      Paint()..color = Color.lerp(palette.aqua700, palette.blue900, 0.8)!,
    );
    for (final (h, label) in ticks) {
      _text(canvas, label, Offset(x(h.toDouble()), bedTop + 16), size);
    }
    for (final (h, m, label) in turns) {
      _text(canvas, label, Offset(x(h), y(m) - 16), size);
    }

    final at = Offset(x(hour), surface(hour));
    canvas.drawLine(
      at,
      Offset(at.dx, bedTop),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );
    canvas.drawCircle(at, 13, Paint()..color = Colors.white);
    canvas.drawCircle(at, 9, Paint()..color = _coral);
  }

  void _text(Canvas canvas, String s, Offset centre, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final left = math.max(
      6.0,
      math.min(centre.dx - tp.width / 2, size.width - tp.width - 6),
    );
    tp.paint(canvas, Offset(left, centre.dy - tp.height / 2));
    tp.dispose();
  }

  /// A small palm island on the horizon.
  void _island(Canvas canvas, Offset at, Color colour) {
    final fill = Paint()..color = colour;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 60, at.dy + 60)
        ..quadraticBezierTo(at.dx - 34, at.dy + 2, at.dx, at.dy)
        ..quadraticBezierTo(at.dx + 36, at.dy + 4, at.dx + 62, at.dy + 60)
        ..close(),
      fill,
    );
    for (final (dx, s) in [(-15.0, 0.8), (3.0, 1.05), (19.0, 0.6)]) {
      canvas
        ..save()
        ..translate(at.dx + dx, at.dy + 6)
        ..scale(s);
      canvas.drawPath(
        Path()..quadraticBezierTo(2, -22, 8, -38),
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      for (final (cx, cy, ex, ey) in const [
        (-4.0, -48.0, -14.0, -36.0),
        (18.0, -50.0, 28.0, -37.0),
        (2.0, -56.0, 14.0, -58.0),
        (0.0, -38.0, -5.0, -24.0),
        (17.0, -38.0, 20.0, -24.0),
      ]) {
        canvas.drawPath(
          Path()
            ..moveTo(8, -38)
            ..quadraticBezierTo(cx, cy, ex, ey)
            ..quadraticBezierTo((cx + 8) / 2, (cy - 32) / 2, 8, -38)
            ..close(),
          fill,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => true;
}

/// Wind, waves, rain and air at the hour being looked at. A reading the
/// provider did not send shows as a dash.
class HourReadings extends ConsumerWidget {
  const HourReadings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final c = ref.watch(plannerConditionsProvider).value;
    if (c == null) return const SizedBox.shrink();
    final r = ref.watch(plannerReadingsProvider);
    final wind = r.windKmh;
    final wave = r.waveM;
    final temp = r.tempC;
    final rain = r.rainChancePct;
    if (wind == null && wave == null && temp == null && rain == null) {
      return const SizedBox.shrink();
    }
    String n(double? v, String unit, [int d = 0]) =>
        v == null ? '–' : '${fmt.number(v, decimals: d)}$unit';
    final items = [
      (Icons.air, l.liveWind, n(wind, ' km/h')),
      if (wave != null || c.waveM != null)
        (Icons.waves, l.liveWaves, n(wave, ' m', 1)),
      (
        Icons.water_drop_outlined,
        l.planRainShort,
        rain == null ? '–' : fmt.percent(rain / 100),
      ),
      (Icons.thermostat_rounded, l.liveAir, n(temp, ' °C')),
    ];
    final theme = Theme.of(context).textTheme;
    return Row(
      key: const Key('hourReadings'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (icon, label, value)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: KoooiTokens.space2),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: context.palette.primary),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySmall?.copyWith(
                      color: KoooiTokens.textMuted,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      textDirection: TextDirection.ltr,
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
