import 'dart:math' as math;
import 'dart:ui' show ClipOp, lerpDouble;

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
import '../../ui/scenes.dart';
import '../conditions/conditions_panel.dart';
import 'planner_state.dart';
import 'planner_widgets.dart';

/// "Living tide" (design of 26 Dec 2026): the top of the planner home is the
/// tide under a sky that follows the hour. It scrolls sideways through the
/// coming days without a break, and the date strip follows. It shows modelled levels and moon windows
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
    this.readings = true,
    this.overlap = 44,
  });
  final Widget leading;
  final List<Widget> actions;
  final Widget place;

  /// Off when the card just below shows the same readings.
  final bool readings;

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
    final isNow = ref.watch(plannerIsNowProvider);
    final hour = hourOn(date, moment);
    final sun = sunHours(c, date);
    final (top, low) = tideSky(hour, sun.rise, sun.set, p);

    final code =
        ref.watch(plannerReadingsProvider).weatherCode ??
        dayForecastFor(c, date)?.weatherCode;
    final level = c == null ? null : tideLevelAt(c, moment);
    // After the model's last high or low water the curve still says which way
    // the tide is going.
    final later = level == null
        ? null
        : tideLevelAt(c!, moment.add(const Duration(minutes: 10)));
    final state =
        c?.tideStateAt(moment) ??
        (later == null ? null : (later >= level! ? 'rising' : 'falling'));
    final headline = switch (state) {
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
                    Row(
                      children: [
                        Expanded(child: place),
                        if (!isNow)
                          TextButton.icon(
                            key: const Key('tideBackToNow'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => lookAtNow(ref),
                            icon: const Icon(Icons.schedule_rounded, size: 18),
                            label: Text(l.tideChartNow),
                          ),
                      ],
                    ),
                    const SizedBox(height: KoooiTokens.space2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: KoooiTokens.space3,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _OneLine(
                                Text(
                                  dayOf(now) == date
                                      ? when
                                      : '${fmt.weekday(date)} ${fmt.date(date)} · $when',
                                  key: const Key('tideWhen'),
                                  style: theme.titleSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              _OneLine(
                                height: 48,
                                Text(
                                  headline,
                                  key: const Key('tideHeadline'),
                                  style: theme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                    fontSize: 36,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                              ),
                              if (next != null)
                                _OneLine(
                                  Text(
                                    '${next.high ? l.liveHighTide : l.liveLowTide} · '
                                    '${fmt.time(next.at)} · '
                                    '\u2066${fmt.number(next.heightM, decimals: 2)} m\u2069',
                                    key: const Key('tideNext'),
                                    style: theme.titleMedium?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else if (level != null ||
                                  !ref
                                      .watch(plannerConditionsProvider)
                                      .isLoading)
                                _OneLine(
                                  Text(
                                    level == null
                                        ? l.planNoTideData
                                        : '\u2066${fmt.number(level, decimals: 2)} m\u2069',
                                    key: Key(
                                      level == null
                                          ? 'tideNoData'
                                          : 'tideLevel',
                                    ),
                                    style: theme.titleMedium?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (readings) const HourReadings(),
                      ],
                    ),
                  ],
                ),
              ),
              _TideStrip(
                key: const Key('tideScene'),
                height: sceneHeight + overlap,
                overlap: overlap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text kept to one line of a fixed height, made smaller if it must be, so
/// the page does not move as the words change under a scrolling finger.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {this.height = 26});
  final Widget text;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(height),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: text,
    ),
  );
}

/// The first hour on screen when [hour] is looked at. The marker sits a
/// quarter of the way in, so most of the picture is what comes next, and
/// drifts to the edges only at the first and last hours.
double sceneStart(double hour) {
  if (hour < 18) return hour / 1.5;
  if (hour < plannerHours - 36) return hour - 6;
  return plannerHours - 42 + (hour - (plannerHours - 36)) / 2;
}

/// The hour looked at when the picture starts at [start].
double hourAtSceneStart(double start) {
  if (start < 12) return math.max(0, start * 1.5);
  if (start < plannerHours - 42) return start + 6;
  return math.min(
    plannerHours.toDouble(),
    plannerHours - 36 + (start - (plannerHours - 42)) * 2,
  );
}

/// Feeding windows of the day at this offset from today.
final _dayBandsProvider =
    Provider.family<List<({double start, double end, bool major})>, int>((
      ref,
      offset,
    ) {
      final today = ref.watch(plannerTodayProvider);
      final point = ref.watch(plannerPointProvider);
      return feedingBands(
        DateTime(today.year, today.month, today.day + offset),
        ref.watch(nowProvider),
        point.lat,
        point.lng,
        ref.watch(phoneUtcOffsetProvider),
      );
    });

/// The tide picture: 24 hours wide, scrolling through every day of the
/// planner. Scrolling or tapping changes the hour (and day) looked at, and a
/// change made elsewhere on the screen scrolls it there. Time runs left to
/// right in every language.
class _TideStrip extends ConsumerStatefulWidget {
  const _TideStrip({super.key, required this.height, required this.overlap});
  final double height;
  final double overlap;

  @override
  ConsumerState<_TideStrip> createState() => _TideStripState();
}

class _TideStripState extends ConsumerState<_TideStrip> {
  ScrollController? _scroll;
  double _perHour = 1;

  /// Scrolling to follow the rest of the screen, not a finger.
  bool _following = false;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  double get _start => _scroll!.hasClients
      ? _scroll!.offset / _perHour
      : _scroll!.initialScrollOffset / _perHour;

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _following = false;
    }
    if (n is ScrollUpdateNotification && !_following) {
      final day = ref.read(plannerDayOffsetProvider);
      lookAtHour(ref, hourAtSceneStart(_start));
      if (ref.read(plannerDayOffsetProvider) != day) {
        HapticFeedback.selectionClick();
      }
    }
    // The page below must not take these for its own scrolling.
    return true;
  }

  Future<void> _follow(double hour, {required bool jump}) async {
    final scroll = _scroll;
    if (!mounted || scroll == null || !scroll.hasClients) return;
    final to = sceneStart(hour) * _perHour;
    if ((scroll.offset - to).abs() < 1) return;
    _following = true;
    if (jump) {
      scroll.jumpTo(to);
    } else {
      await scroll.animateTo(
        to,
        duration: KoooiTokens.motionSlow,
        curve: Curves.easeOutCubic,
      );
    }
    _following = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final c = ref.watch(plannerConditionsProvider).value;
    final today = ref.watch(plannerTodayProvider);
    final date = ref.watch(plannerDateProvider);
    final moment = ref.watch(plannerMomentProvider);
    final sun = sunHours(c, date);
    final tide = ref.watch(plannerTideProvider);
    final dayHour = hourOn(date, moment);
    final hour = ref.watch(plannerDayOffsetProvider) * 24 + dayHour;
    final still = MediaQuery.disableAnimationsOf(context);
    DateTime at(double h) => DateTime(
      today.year,
      today.month,
      today.day,
      0,
      (h.clamp(0, plannerHours - 1 / 60) * 60).round(),
    );
    String say(double h) =>
        '${fmt.weekday(at(h))} ${fmt.date(at(h))}, ${fmt.time(at(h))}';

    return Semantics(
      slider: true,
      label: l.planTimeOfDay,
      value: say(hour),
      increasedValue: say(hour + 0.5),
      decreasedValue: say(hour - 0.5),
      onIncrease: () => lookAtHour(ref, hour + 0.5),
      onDecrease: () => lookAtHour(ref, hour - 0.5),
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, box) {
                final perHour = box.maxWidth / 24;
                final resized = _scroll != null && perHour != _perHour;
                _perHour = perHour;
                _scroll ??= ScrollController(
                  initialScrollOffset: sceneStart(hour) * perHour,
                  keepScrollOffset: false,
                );
                // A finger's own scroll already matches, so it stays put.
                if (resized || (hourAtSceneStart(_start) - hour).abs() > 0.05) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _follow(hour, jump: resized || still),
                  );
                }
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedBuilder(
                      animation: _scroll!,
                      builder: (context, _) {
                        final start = _start
                            .clamp(0, plannerHours - 24)
                            .toDouble();
                        final first = start ~/ 24;
                        final days = [
                          first,
                          if (first < planMaxOffset) first + 1,
                        ];
                        return CustomPaint(
                          painter: _ScenePainter(
                            start: start,
                            hour: hour,
                            dayHour: dayHour,
                            rise: sun.rise,
                            set: sun.set,
                            tide: tide,
                            turns: [
                              for (final t in c?.tides ?? const <Tide>[])
                                if (t.high)
                                  (
                                    hourOn(today, t.at),
                                    t.heightM,
                                    fmt.time(t.at),
                                  ),
                            ],
                            windows: [
                              for (final d in days)
                                for (final w in ref.watch(_dayBandsProvider(d)))
                                  (
                                    start: d * 24 + w.start,
                                    end: d * 24 + w.end,
                                    major: w.major,
                                  ),
                            ],
                            ticks: [
                              for (
                                var h = start ~/ 6 * 6;
                                h <= start + 30;
                                h += 6
                              )
                                (
                                  h,
                                  h % 24 == 0
                                      ? fmt.weekday(at(h.toDouble()))
                                      : fmt.time(at(h.toDouble())),
                                ),
                            ],
                            noTide:
                                ref.watch(plannerConditionsProvider).isLoading
                                ? null
                                : l.planNoTideData,
                            palette: context.palette,
                            overlap: widget.overlap,
                            textStyle: Theme.of(context).textTheme.labelMedium!
                                .copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  // Labels may pass over the sun or moon.
                                  shadows: const [
                                    Shadow(
                                      color: Color(0xB3000000),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                            textScaler: MediaQuery.textScalerOf(context)
                                .clamp(maxScaleFactor: 1.3),
                          ),
                        );
                      },
                    ),
                    NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        physics: const ClampingScrollPhysics(),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) =>
                              lookAtHour(ref, d.localPosition.dx / _perHour),
                          child: SizedBox(
                            width: plannerHours * perHour,
                            height: widget.height,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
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
    required this.start,
    required this.hour,
    required this.dayHour,
    required this.rise,
    required this.set,
    required this.tide,
    required this.turns,
    required this.windows,
    required this.ticks,
    required this.noTide,
    required this.palette,
    required this.overlap,
    required this.textStyle,
    required this.textScaler,
  });

  /// Hours are counted from midnight today; [start] is the left edge.
  final double start;
  final double hour;

  /// [hour] within its own day, with that day's sunrise and sunset.
  final double dayHour;
  final double rise;
  final double set;
  final List<(double, double)> tide;
  final List<(double, double, String)> turns;
  final List<({double start, double end, bool major})> windows;
  final List<(int, String)> ticks;

  /// Written where the tide model has no data; null while it loads.
  final String? noTide;
  final KoooiPalette palette;
  final double overlap;
  final TextStyle textStyle;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    final bedTop = size.height - overlap - 34;
    final mid = bedTop - 80;
    double x(double h) => (h - start) / 24 * size.width;
    canvas.clipRect(Offset.zero & size);

    // One scale for every day, so bigger tides look bigger, but a tiny tide
    // is never blown up.
    var lo = 0.0;
    var hi = 0.0;
    if (tide.isNotEmpty) {
      lo = tide.map((t) => t.$2).reduce(math.min);
      hi = tide.map((t) => t.$2).reduce(math.max);
    }
    final centre = (lo + hi) / 2;
    final half = math.max((hi - lo) / 2, 0.15);
    double y(double m) => mid - (m - centre) / half * 42;

    // Where the tide model has no data the water is faded under a dashed
    // line that says so, never drawn as a flat tide.
    // Points are ten minutes apart with no gaps, so the index is direct.
    double? level(double h) {
      if (tide.isEmpty || h < tide.first.$1 || h > tide.last.$1) return null;
      final i = (h - tide.first.$1) * 6;
      final a = math.min(i.floor(), tide.length - 1);
      final b = math.min(a + 1, tide.length - 1);
      return lerpDouble(tide[a].$2, tide[b].$2, i - a);
    }

    double surface(double h) {
      if (tide.isEmpty) return mid;
      final v = level(h.clamp(tide.first.$1, tide.last.$1).toDouble());
      return y(v ?? centre);
    }

    // Sun by day, moon by night, crossing left to right with the hour.
    final day = dayHour >= rise && dayHour <= set;
    final length = set - rise;
    final f = day
        ? (dayHour - rise) / length
        : ((dayHour - set) % 24) / (24 - length);
    final sky = Offset(
      lerpDouble(30, size.width - 30, f)!,
      34 + (1 - math.sin(math.pi * f)) * 70,
    );
    final light = day ? palette.accent : const Color(0xFFE9EEF8);
    canvas
      ..drawCircle(sky, 38, Paint()..color = light.withValues(alpha: 0.22))
      ..drawCircle(sky, 22, Paint()..color = light);

    final land = Color.lerp(palette.blue900, Colors.black, 0.25)!;
    _island(
      canvas,
      Offset(size.width * 0.38, mid + (tide.isEmpty ? -12 : 10)),
      land,
    );

    final water = Path()..moveTo(0, size.height);
    final crest = Path();
    // Sampled at fixed times, not fixed places, so it does not shimmer.
    final from = (start * 6).floor();
    water.lineTo(x(from / 6), size.height);
    var drawing = false;
    for (var i = from; i <= from + 145; i++) {
      final h = i / 6;
      final at = Offset(x(h), surface(h));
      water.lineTo(at.dx, at.dy);
      if (level(h) == null) {
        drawing = false;
      } else if (drawing) {
        crest.lineTo(at.dx, at.dy);
      } else {
        crest.moveTo(at.dx, at.dy);
        drawing = true;
      }
    }
    water
      ..lineTo(x((from + 145) / 6), size.height)
      ..close();
    final waterColour = Color.lerp(palette.aqua700, palette.blue900, 0.45)!;
    final end = start + 24;
    final gaps = [
      if (tide.isEmpty)
        (start, end)
      else ...[
        if (tide.first.$1 > start) (start, math.min(tide.first.$1, end)),
        if (tide.last.$1 < end) (math.max(tide.last.$1, start), end),
      ],
    ];
    canvas.save();
    for (final (a, b) in gaps) {
      canvas.clipRect(
        Rect.fromLTRB(x(a), 0, x(b), size.height),
        clipOp: ClipOp.difference,
      );
    }
    canvas.drawPath(water, Paint()..color = waterColour);
    canvas.restore();
    for (final (a, b) in gaps) {
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(x(a), 0, x(b), size.height));
      canvas.drawPath(
        water,
        Paint()..color = Color.lerp(waterColour, palette.blue900, 0.5)!,
      );
      canvas.restore();
    }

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

    for (final (h, _) in ticks) {
      if (h % 24 != 0 || h == 0) continue;
      canvas.drawLine(
        Offset(x(h.toDouble()), 24),
        Offset(x(h.toDouble()), bedTop),
        Paint()..color = Colors.white.withValues(alpha: 0.4),
      );
    }

    for (final (a, b) in gaps) {
      final top = surface((a + b) / 2);
      final dash = Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 2;
      // Dashes stay with the hours, so they move with the picture.
      for (var i = (a * 4).ceil(); i / 4 < b; i++) {
        final left = i / 4;
        canvas.drawLine(
          Offset(x(left), top),
          Offset(x(math.min(left + 0.13, b)), top),
          dash,
        );
      }
      if (noTide != null && b - a > 8) {
        _text(canvas, noTide!, Offset(x((a + b) / 2), top - 26));
      }
    }

    // The sea bed carries the hours, and each day's name at its midnight.
    canvas.drawRect(
      Rect.fromLTRB(0, bedTop, size.width, size.height),
      Paint()..color = Color.lerp(palette.aqua700, palette.blue900, 0.8)!,
    );
    for (final (h, label) in ticks) {
      _text(canvas, label, Offset(x(h.toDouble()), bedTop + 16));
    }
    for (final (h, m, label) in turns) {
      if (h < start - 3 || h > start + 27) continue;
      // Above the boat when it is riding this turn.
      final lift = (h - hour).abs() < 3 ? 40 : 20;
      _text(canvas, label, Offset(x(h), y(m) - lift));
    }

    final at = Offset(x(hour), surface(hour));
    canvas.drawLine(
      at,
      Offset(at.dx, bedTop),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );
    // A boat marks the hour, leaning with the slope of the tide.
    final lean = math.atan2(
      surface(hour + 0.5) - surface(hour - 0.5),
      x(hour + 0.5) - x(hour - 0.5),
    );
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(lean.clamp(-0.4, 0.4));
    drawBoat(canvas, palette, const Offset(-26 * 0.85, 0), 0.85);
    canvas.restore();
  }

  void _text(Canvas canvas, String s, Offset centre) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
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

/// Wind, waves, rain and air at the hour being looked at: in a row on a card,
/// or one under the other in white on the hero when that card is hidden or
/// moved. A reading the provider did not send shows as a dash.
class HourReadings extends ConsumerWidget {
  const HourReadings({super.key, this.onCard = false});
  final bool onCard;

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
      (
        Icons.air,
        l.liveWind,
        n(wind, ' km/h'),
        wind == null || r.windDirDeg == null ? null : compass(r.windDirDeg!),
      ),
      if (wave != null || c.waveM != null)
        (
          Icons.waves,
          l.liveWaves,
          n(wave == null ? null : wave * metresToFeet, ' ft', 1),
          wave == null ? null : n(wave, ' m', 1),
        ),
      (
        Icons.water_drop_outlined,
        l.planRainShort,
        rain == null ? '–' : fmt.percent(rain / 100),
        null,
      ),
      (Icons.thermostat_rounded, l.liveAir, n(temp, ' °C'), null),
    ];
    if (onCard) return _CardReadings(items);
    final style = Theme.of(context).textTheme.titleSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      key: const Key('hourReadings'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: KoooiTokens.space1,
      children: [
        for (final (icon, label, value, more) in items)
          Semantics(
            label: [label, value, ?more].join(' '),
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: KoooiTokens.space2,
              children: [
                Icon(icon, size: 18, color: Colors.white),
                Text(value, textDirection: TextDirection.ltr, style: style),
              ],
            ),
          ),
      ],
    );
  }
}

class _CardReadings extends StatelessWidget {
  const _CardReadings(this.items);

  /// Icon, name, value, and the same reading another way.
  final List<(IconData, String, String, String?)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    // Two by two once large text would squeeze four across.
    final across = MediaQuery.textScalerOf(context).scale(14) > 18
        ? 2
        : items.length;
    final muted = theme.bodySmall?.copyWith(color: KoooiTokens.textMuted);
    return LayoutBuilder(
      key: const Key('hourReadings'),
      builder: (context, box) => Wrap(
        runSpacing: KoooiTokens.space3,
        children: [
          for (final (icon, label, value, more) in items)
            SizedBox(
              width: box.maxWidth / across,
              child: Semantics(
                label: [label, value, ?more].join(' '),
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: KoooiTokens.space1,
                        children: [
                          Icon(icon, size: 16, color: context.palette.primary),
                          Text(label, style: muted),
                        ],
                      ),
                      Text(
                        value,
                        textDirection: TextDirection.ltr,
                        style: theme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (more != null)
                        Text(
                          more,
                          textDirection: TextDirection.ltr,
                          style: muted,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
