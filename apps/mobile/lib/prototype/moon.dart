import '../core/astronomy.dart';

export '../core/astronomy.dart' show MoonPhase, moonMomentOf;

/// Moon phase and suggested fishing windows (FR-04, doc 05 §6), worked out
/// on the phone from the astronomy in core/astronomy.dart (no network).

/// Fraction of the disc lit, 0 (new) to 1 (full).
double moonIllumination(DateTime when) => moonIlluminationAt(when).fraction;

MoonPhase moonPhase(DateTime when) => moonPhaseAt(when);

enum WindowKind { major, minor }

/// What a window is centred on.
enum WindowAnchor { moonOverhead, moonUnderfoot, moonrise, moonset }

class FeedingWindow {
  const FeedingWindow(this.kind, this.start, this.end, {this.anchor});
  final WindowKind kind;
  final DateTime start;
  final DateTime end;
  final WindowAnchor? anchor;
}

/// Suggested windows for the local calendar day of [day] at a place: two
/// hours centred on each moon transit (major) and one hour centred on
/// moonrise and moonset (minor). A window centred near midnight may start
/// the day before or end the day after; a day without a moonrise or moonset
/// has no window for it. A planning suggestion, never a catch probability.
List<FeedingWindow> feedingWindows(
  DateTime day, {
  double lat = 9.93,
  double lng = 76.26,
  Duration utcOffset = kolkataOffset,
}) {
  final sky = skyDay(day, lat, lng, utcOffset: utcOffset);
  FeedingWindow around(DateTime c, WindowKind kind, WindowAnchor anchor) {
    final half = Duration(minutes: kind == WindowKind.major ? 60 : 30);
    return FeedingWindow(kind, c.subtract(half), c.add(half), anchor: anchor);
  }

  return [
    for (final t in sky.upperTransits)
      around(t, WindowKind.major, WindowAnchor.moonOverhead),
    for (final t in sky.lowerTransits)
      around(t, WindowKind.major, WindowAnchor.moonUnderfoot),
    if (sky.moonrise != null)
      around(sky.moonrise!, WindowKind.minor, WindowAnchor.moonrise),
    if (sky.moonset != null)
      around(sky.moonset!, WindowKind.minor, WindowAnchor.moonset),
  ]..sort((a, b) => a.start.compareTo(b.start));
}
