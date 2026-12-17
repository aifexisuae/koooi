import 'dart:math' as math;

/// Sun and moon events for a place and a local calendar day (FR-04, doc 05
/// §6), worked out on the phone with no network and no data sent.
///
/// Positions use the standard low-precision formulae (Meeus, "Astronomical
/// Algorithms", ch. 25 and 47, truncated), good to a few minutes for rise,
/// set and transit times: enough for a planning suggestion. Events are found
/// by sampling the local day every ten minutes and refining each crossing by
/// bisection, so a day with no moonrise or moonset simply has none.
///
/// Times are returned as wall-clock times in the region's time zone (a
/// non-UTC [DateTime] whose fields are the local time there), the same
/// convention as the forecast's tide and sunrise times.
const astronomyAlgorithmVersion = 'meeus-lp-1';

/// India's time zone (Asia/Kolkata has no daylight saving).
const kolkataOffset = Duration(hours: 5, minutes: 30);

/// The phone's own UTC offset on the calendar day of [day] (noon, so a
/// daylight-saving change that night doesn't matter). Sun and moon times
/// default to it, so they read in the angler's own clock wherever they are.
Duration phoneUtcOffset(DateTime day) =>
    DateTime(day.year, day.month, day.day, 12).timeZoneOffset;

const _rad = math.pi / 180;
const _obliquity = 23.4397 * _rad;

/// Days since J2000.0 (1 Jan 2000 12:00 UTC).
double _days(DateTime utc) =>
    utc.millisecondsSinceEpoch / 86400000.0 + 2440587.5 - 2451545.0;

double _rightAscension(double l, double b) => math.atan2(
  math.sin(l) * math.cos(_obliquity) - math.tan(b) * math.sin(_obliquity),
  math.cos(l),
);

double _declination(double l, double b) => math.asin(
  math.sin(b) * math.cos(_obliquity) +
      math.cos(b) * math.sin(_obliquity) * math.sin(l),
);

typedef _Equatorial = ({double ra, double dec, double distKm});

_Equatorial _sun(double d) {
  final m = (357.5291 + 0.98560028 * d) * _rad;
  final c =
      (1.9148 * math.sin(m) +
          0.02 * math.sin(2 * m) +
          0.0003 * math.sin(3 * m)) *
      _rad;
  final l = m + c + 102.9372 * _rad + math.pi;
  return (
    ra: _rightAscension(l, 0),
    dec: _declination(l, 0),
    distKm: 149598000,
  );
}

_Equatorial _moon(double d) {
  final lMean = (218.316 + 13.176396 * d) * _rad;
  final m = (134.963 + 13.064993 * d) * _rad;
  final f = (93.272 + 13.229350 * d) * _rad;
  // Mean elongation and the sun's mean anomaly, for the largest periodic
  // terms (evection, variation, annual equation).
  final e = (297.850 + 12.190749 * d) * _rad;
  final ms = (357.529 + 0.98560028 * d) * _rad;
  final l =
      lMean +
      (6.289 * math.sin(m) +
              1.274 * math.sin(2 * e - m) +
              0.658 * math.sin(2 * e) +
              0.214 * math.sin(2 * m) -
              0.186 * math.sin(ms) -
              0.114 * math.sin(2 * f)) *
          _rad;
  final b =
      (5.128 * math.sin(f) +
          0.281 * math.sin(m + f) +
          0.278 * math.sin(m - f) +
          0.173 * math.sin(2 * e - f)) *
      _rad;
  return (
    ra: _rightAscension(l, b),
    dec: _declination(l, b),
    distKm:
        385001 -
        20905 * math.cos(m) -
        3699 * math.cos(2 * e - m) -
        2956 * math.cos(2 * e),
  );
}

double _siderealTime(double d, double lngRad) =>
    (280.16 + 360.9856235 * d) * _rad + lngRad;

/// Wraps an angle to (-pi, pi].
double _wrap(double a) {
  final r = (a + math.pi) % (2 * math.pi);
  return (r < 0 ? r + 2 * math.pi : r) - math.pi;
}

double _hourAngle(_Equatorial body, double d, double lngRad) =>
    _wrap(_siderealTime(d, lngRad) - body.ra);

double _altitude(_Equatorial body, double d, double latRad, double lngRad) {
  final h = _hourAngle(body, d, lngRad);
  return math.asin(
    math.sin(latRad) * math.sin(body.dec) +
        math.cos(latRad) * math.cos(body.dec) * math.cos(h),
  );
}

/// Sun at rise or set: upper limb on the horizon, with refraction.
const _sunHorizon = -0.833 * _rad;

/// Moon at rise or set: refraction and semi-diameter less parallax.
const _moonHorizon = 0.133 * _rad;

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

/// Moon phase at an instant: [fraction] of the disc lit (0 new, 1 full) and
/// [phase] through the cycle (0 new, 0.25 first quarter, 0.5 full, 0.75
/// last quarter).
({double fraction, double phase}) moonIlluminationAt(DateTime when) {
  final d = _days(when.toUtc());
  final s = _sun(d);
  final m = _moon(d);
  final elongation = math.acos(
    (math.sin(s.dec) * math.sin(m.dec) +
            math.cos(s.dec) * math.cos(m.dec) * math.cos(s.ra - m.ra))
        .clamp(-1.0, 1.0),
  );
  final inc = math.atan2(
    s.distKm * math.sin(elongation),
    m.distKm - s.distKm * math.cos(elongation),
  );
  final angle = math.atan2(
    math.cos(s.dec) * math.sin(s.ra - m.ra),
    math.sin(s.dec) * math.cos(m.dec) -
        math.cos(s.dec) * math.sin(m.dec) * math.cos(s.ra - m.ra),
  );
  return (
    fraction: (1 + math.cos(inc)) / 2,
    phase: 0.5 + 0.5 * inc * (angle < 0 ? -1 : 1) / math.pi,
  );
}

MoonPhase moonPhaseAt(DateTime when) {
  final p = moonIlluminationAt(when).phase;
  return MoonPhase.values[((p * 8) + 0.5).floor() % 8];
}

/// One local day of sun and moon events at a place. Any event may be null:
/// the moon skips one rise and one set about once a month, and polar days
/// have no sunrise.
class SkyDay {
  const SkyDay({
    required this.day,
    this.sunrise,
    this.sunset,
    this.moonrise,
    this.moonset,
    this.upperTransits = const [],
    this.lowerTransits = const [],
  });

  /// Local midnight that starts the day.
  final DateTime day;
  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime? moonrise;
  final DateTime? moonset;

  /// Moon overhead (upper) and underfoot (lower). Usually one of each a day;
  /// the moon's 24 h 50 min cycle leaves one out now and then.
  final List<DateTime> upperTransits;
  final List<DateTime> lowerTransits;
}

/// Sun and moon events in the local day of [day] (its year, month and day
/// are read as the local calendar date) at [lat], [lng]. [utcOffset] is the
/// clock the times are given in; the phone's own by default.
SkyDay skyDay(DateTime day, double lat, double lng, {Duration? utcOffset}) {
  final offset = utcOffset ?? phoneUtcOffset(day);
  final midnight = DateTime(day.year, day.month, day.day);
  // The UTC instant of local midnight in the region.
  final startUtc = DateTime.utc(day.year, day.month, day.day).subtract(offset);
  final endUtc = DateTime.utc(
    day.year,
    day.month,
    day.day + 1,
  ).subtract(offset);
  final latRad = lat * _rad;
  final lngRad = lng * _rad;

  DateTime toLocal(DateTime utc) {
    final w = utc.add(offset);
    return DateTime(w.year, w.month, w.day, w.hour, w.minute, w.second);
  }

  double sunAlt(DateTime t) {
    final d = _days(t);
    return _altitude(_sun(d), d, latRad, lngRad) - _sunHorizon;
  }

  double moonAlt(DateTime t) {
    final d = _days(t);
    return _altitude(_moon(d), d, latRad, lngRad) - _moonHorizon;
  }

  double moonHa(DateTime t) {
    final d = _days(t);
    return _hourAngle(_moon(d), d, lngRad);
  }

  final sun = _crossings(sunAlt, startUtc, endUtc);
  final moon = _crossings(moonAlt, startUtc, endUtc);
  final upper = _crossings(moonHa, startUtc, endUtc, wrapped: true);
  final lower = _crossings(
    (t) => _wrap(moonHa(t) - math.pi),
    startUtc,
    endUtc,
    wrapped: true,
  );

  DateTime? first(List<_Crossing> xs, bool rising) =>
      xs.where((x) => x.rising == rising).map((x) => toLocal(x.at)).firstOrNull;

  return SkyDay(
    day: midnight,
    sunrise: first(sun, true),
    sunset: first(sun, false),
    moonrise: first(moon, true),
    moonset: first(moon, false),
    // Hour angle always increases, so every crossing of 0 is a transit.
    upperTransits: [for (final x in upper) toLocal(x.at)],
    lowerTransits: [for (final x in lower) toLocal(x.at)],
  );
}

typedef _Crossing = ({DateTime at, bool rising});

const _step = Duration(minutes: 10);

/// Times in [start, end) where [f] changes sign, refined to about 15 s. With
/// [wrapped], [f] is an angle in (-pi, pi] and the jump from pi to -pi is not
/// a crossing.
List<_Crossing> _crossings(
  double Function(DateTime) f,
  DateTime start,
  DateTime end, {
  bool wrapped = false,
}) {
  final out = <_Crossing>[];
  var t0 = start;
  var v0 = f(t0);
  while (t0.isBefore(end)) {
    var t1 = t0.add(_step);
    if (t1.isAfter(end)) t1 = end;
    final v1 = f(t1);
    final changes = (v0 < 0) != (v1 < 0);
    final isJump = wrapped && (v1 - v0).abs() > math.pi;
    if (changes && !isJump) {
      var a = t0;
      var b = t1;
      var va = v0;
      while (b.difference(a) > const Duration(seconds: 15)) {
        final mid = a.add(b.difference(a) ~/ 2);
        final vm = f(mid);
        if ((va < 0) == (vm < 0)) {
          a = mid;
          va = vm;
        } else {
          b = mid;
        }
      }
      final at = a.add(b.difference(a) ~/ 2);
      if (!at.isBefore(start) && at.isBefore(end)) {
        out.add((at: at, rising: v1 >= v0));
      }
    }
    t0 = t1;
    v0 = v1;
  }
  return out;
}
