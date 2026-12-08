import 'dart:math' as math;

/// Approximate lunar phase and feeding windows, computed on the device with
/// no network. Accuracy is within a few hours, which is enough for the
/// prototype; Phase 3 replaces this with an astronomy library or provider
/// (doc 06) and shows dated windows per spot.

const double synodicMonthDays = 29.530588853;

/// A reference new moon: 6 Jan 2000 18:14 UTC.
final DateTime _referenceNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

enum MoonPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent,
}

/// Moon age in days since the last new moon (0 to 29.53).
double moonAgeDays(DateTime when) {
  final days = when.toUtc().difference(_referenceNewMoon).inSeconds / 86400.0;
  final age = days % synodicMonthDays;
  return age < 0 ? age + synodicMonthDays : age;
}

/// Fraction of the disc lit, 0 (new) to 1 (full).
double moonIllumination(DateTime when) {
  final angle = 2 * math.pi * moonAgeDays(when) / synodicMonthDays;
  return (1 - math.cos(angle)) / 2;
}

MoonPhase moonPhase(DateTime when) {
  final index = ((moonAgeDays(when) / synodicMonthDays) * 8 + 0.5).floor() % 8;
  return MoonPhase.values[index];
}

enum WindowKind { major, minor }

class FeedingWindow {
  const FeedingWindow(this.kind, this.start, this.end);
  final WindowKind kind;
  final DateTime start;
  final DateTime end;
}

/// Solunar-style windows for the local calendar day of [day].
///
/// Major windows (2 h) centre on moon transit and the opposite transit;
/// minor windows (1 h) centre on approximate moonrise and moonset. Moon
/// transit is roughly local noon at new moon and moves about 50 minutes
/// later each day.
List<FeedingWindow> feedingWindows(DateTime day) {
  final midnight = DateTime(day.year, day.month, day.day);
  final noon = midnight.add(const Duration(hours: 12));
  final age = moonAgeDays(noon);
  final lunarDayMinutes = 24 * 60 * synodicMonthDays / (synodicMonthDays - 1);
  final transitMinutes =
      (12 * 60 + age * (lunarDayMinutes - 24 * 60)) % (24 * 60);
  final halfLunarDay = lunarDayMinutes / 2;
  final quarterLunarDay = lunarDayMinutes / 4;

  final centres = <(WindowKind, double)>[
    (WindowKind.major, transitMinutes),
    (WindowKind.major, transitMinutes + halfLunarDay),
    (WindowKind.minor, transitMinutes - quarterLunarDay),
    (WindowKind.minor, transitMinutes + quarterLunarDay),
  ];

  final windows = <FeedingWindow>[];
  for (final (kind, centre) in centres) {
    final c = centre % (24 * 60);
    final half = kind == WindowKind.major ? 60 : 30;
    final start = midnight.add(Duration(minutes: (c - half).round()));
    windows.add(
      FeedingWindow(kind, start, start.add(Duration(minutes: half * 2))),
    );
  }
  windows.sort((a, b) => a.start.compareTo(b.start));
  return windows;
}
