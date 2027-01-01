import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';

/// Fishing Planner (spec v1.1, FR-04): the day and place being planned.
/// Both live in the app-wide provider scope, so they survive tab switches
/// and opening detail screens.

/// Days shown in the date strip, and how far the forecast reaches (the
/// provider gives 16 days of weather; waves end sooner).
const planStripDays = 7;
const planHorizonDays = 16;

/// The last day that can be picked: the end of the strip page that holds
/// the horizon, so days past it can be seen to have no forecast.
const planMaxOffset =
    (planHorizonDays + planStripDays - 1) ~/ planStripDays * planStripDays - 1;

/// A place picked to plan for instead of the phone's position: one of the
/// angler's own spots (private) or a public place.
class PlannerPlace {
  const PlannerPlace({
    required this.label,
    required this.lat,
    required this.lng,
    this.private = false,
  });
  final String label;
  final double lat;
  final double lng;

  /// The angler's own spot: never shown or sent anywhere public.
  final bool private;

  @override
  bool operator ==(Object other) =>
      other is PlannerPlace &&
      other.label == label &&
      other.lat == lat &&
      other.lng == lng;

  @override
  int get hashCode => Object.hash(label, lat, lng);
}

/// Null means "here": the phone's position, as before.
class PlannerPlaceNotifier extends Notifier<PlannerPlace?> {
  @override
  PlannerPlace? build() => null;

  void set(PlannerPlace? place) => state = place;
}

final plannerPlaceProvider =
    NotifierProvider<PlannerPlaceNotifier, PlannerPlace?>(
      PlannerPlaceNotifier.new,
    );

/// The forecast for the place being planned. Changing the place changes
/// every section that reads this.
final plannerConditionsProvider = FutureProvider<LiveConditions?>((ref) async {
  final place = ref.watch(plannerPlaceProvider);
  if (place == null) return ref.watch(liveConditionsProvider.future);
  return ref.watch(
    conditionsAtProvider((lat: place.lat, lng: place.lng)).future,
  );
});

/// The time zone of the place being planned, which the whole screen uses: the
/// forecast's own, else (offline, or an older forecast) the phone's.
final plannerUtcOffsetProvider = Provider<Duration>(
  (ref) =>
      ref.watch(plannerConditionsProvider).value?.utcOffset ??
      ref.watch(phoneUtcOffsetProvider),
);

/// The time now at the place being planned, on its own clock.
final plannerNowProvider = Provider<DateTime>(
  (ref) => wallClockAt(
    ref.watch(nowProvider),
    ref.watch(phoneUtcOffsetProvider),
    ref.watch(plannerUtcOffsetProvider),
  ),
);

/// Midnight of [d].
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today" at the place: the forecast's first day (the provider works in
/// the place's own time zone), else the phone's date.
final plannerTodayProvider = Provider<DateTime>((ref) {
  final c = ref.watch(plannerConditionsProvider).value;
  final now = ref.watch(plannerNowProvider);
  final first = c == null || c.days.isEmpty ? null : c.days.first.date;
  return dayOf(first ?? now);
});

/// The day picked, or null for today. Kept as an offset from today so it
/// stays sensible across midnight and place changes.
class PlannerDayNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int offset) => state = offset.clamp(0, planMaxOffset).toInt();
}

final plannerDayOffsetProvider = NotifierProvider<PlannerDayNotifier, int>(
  PlannerDayNotifier.new,
);

/// The selected calendar day (midnight, place-local).
final plannerDateProvider = Provider<DateTime>((ref) {
  final today = ref.watch(plannerTodayProvider);
  final off = ref.watch(plannerDayOffsetProvider);
  return DateTime(today.year, today.month, today.day + off);
});

/// The forecast row for [date], or null when the provider has none.
DayForecast? dayForecastFor(LiveConditions? c, DateTime date) {
  if (c == null) return null;
  for (final d in c.days) {
    if (d.date.year == date.year &&
        d.date.month == date.month &&
        d.date.day == date.day) {
      return d;
    }
  }
  return null;
}

/// Hours of the forecast that fall on [date].
List<HourForecast> hoursOn(LiveConditions c, DateTime date) => [
  for (final h in c.hours)
    if (dayOf(h.at) == date) h,
];

/// Modelled tide turns on [date]. Empty does not mean no tide: the model
/// ends after about 10 days.
List<Tide> tidesOn(LiveConditions c, DateTime date) => [
  for (final t in c.tides)
    if (dayOf(t.at) == date) t,
];

/// Whether the tide model covers all of [date] (curve points on it).
bool tideCoversDay(LiveConditions c, DateTime date) =>
    c.tideCurve.where((p) => dayOf(p.at) == date).length >= 12;

/// The hour being looked at on the selected day, as hours after midnight
/// (13.5 is 13:30). Null means the default: now for today, noon for a later
/// day. The tide scene and the hourly timeline share it, and picking another
/// day or place starts again.
class PlannerHourNotifier extends Notifier<double?> {
  @override
  double? build() {
    ref.watch(plannerDayOffsetProvider);
    ref.watch(plannerPlaceProvider);
    return null;
  }

  void set(double hour) => state = hour.clamp(0, planLastHour).toDouble();
}

/// Looks at [hour], counted from midnight today, on whichever day it falls.
/// The day goes first: changing it clears the hour.
void lookAtHour(WidgetRef ref, double hour) {
  final h = hour.clamp(0, plannerHours - 1 / 60).toDouble();
  final day = h ~/ 24;
  ref.read(plannerDayOffsetProvider.notifier).select(day);
  ref.read(plannerHourProvider.notifier).set(h - day * 24);
}

/// Back to the present moment.
void lookAtNow(WidgetRef ref) {
  ref.read(plannerDayOffsetProvider.notifier).select(0);
  ref.invalidate(plannerHourProvider);
}

/// Every hour that can be looked at, from midnight today.
const plannerHours = 24 * (planMaxOffset + 1);

/// One minute before the next midnight.
const planLastHour = 24 - 1 / 60;

final plannerHourProvider = NotifierProvider<PlannerHourNotifier, double?>(
  PlannerHourNotifier.new,
);

/// The moment shown: the scrubbed hour on the selected day.
final plannerMomentProvider = Provider<DateTime>((ref) {
  final date = ref.watch(plannerDateProvider);
  final hour = ref.watch(plannerHourProvider);
  if (hour != null) return date.add(Duration(minutes: (hour * 60).round()));
  final now = ref.watch(plannerNowProvider);
  return dayOf(now) == date ? now : date.add(const Duration(hours: 12));
});

/// Hours after midnight of [t] on [date], which may fall outside 0 to 24.
double hourOn(DateTime date, DateTime t) => t.difference(date).inSeconds / 3600;

/// The forecast hour that holds [t], or null when there is none.
HourForecast? hourAt(LiveConditions? c, DateTime t) {
  if (c == null) return null;
  for (final h in c.hours) {
    if (!t.isBefore(h.at) && t.difference(h.at) < const Duration(hours: 1)) {
      return h;
    }
  }
  return null;
}

/// The modelled sea level at [t], smoothed between the model's points.
/// Null outside them: the curve is never stretched past the model.
double? tideLevelAt(LiveConditions c, DateTime t) {
  final pts = c.tideCurve;
  for (var i = 0; i + 1 < pts.length; i++) {
    final a = pts[i];
    final b = pts[i + 1];
    if (t.isBefore(a.at) || t.isAfter(b.at)) continue;
    final span = b.at.difference(a.at).inSeconds;
    if (span == 0) return a.heightM;
    final f = t.difference(a.at).inSeconds / span;
    final before = i == 0 ? a.heightM : pts[i - 1].heightM;
    final after = i + 2 < pts.length ? pts[i + 2].heightM : b.heightM;
    // Catmull-Rom: passes through every point the provider gave.
    return 0.5 *
        (2 * a.heightM +
            (b.heightM - before) * f +
            (2 * before - 5 * a.heightM + 4 * b.heightM - after) * f * f +
            (3 * a.heightM - before - 3 * b.heightM + after) * f * f * f);
  }
  return null;
}

/// Sea level through [date] as (hour, metres), every ten minutes where the
/// model has data. Empty inland and past the model.
List<(double, double)> tideThrough(LiveConditions? c, DateTime date) => [
  if (c != null)
    for (var m = 0; m <= 24 * 60; m += 10)
      if (tideLevelAt(c, date.add(Duration(minutes: m))) case final v?)
        (m / 60, v),
];

/// Sea level for as far as the model goes, as (hours from midnight today,
/// metres) every ten minutes. Kept, so scrolling does not work it out again.
final plannerTideProvider = Provider<List<(double, double)>>((ref) {
  final c = ref.watch(plannerConditionsProvider).value;
  final today = ref.watch(plannerTodayProvider);
  if (c == null || c.tideCurve.isEmpty) return const [];
  final days = c.tideCurve.last.at.difference(today).inDays;
  return [
    for (var d = 0; d <= days; d++)
      for (final (h, m) in tideThrough(
        c,
        DateTime(today.year, today.month, today.day + d),
      ))
        // Midnight belongs to the day it starts.
        if (h < 24) (d * 24 + h, m),
  ];
});

/// Readings at the hour being looked at. While that is now, the provider's
/// current readings are used, so every part of the screen agrees.
class PlannerReadings {
  const PlannerReadings({
    this.windKmh,
    this.windSpread,
    this.waveSpread,
    this.windDirDeg,
    this.waveM,
    this.rainChancePct,
    this.tempC,
    this.weatherCode,
  });
  final double? windKmh;
  final Spread? windSpread;
  final Spread? waveSpread;
  final double? windDirDeg;
  final double? waveM;
  final double? rainChancePct;
  final double? tempC;
  final int? weatherCode;
}

/// Whether the screen is looking at the present moment.
final plannerIsNowProvider = Provider<bool>(
  (ref) =>
      ref.watch(plannerHourProvider) == null &&
      dayOf(ref.watch(plannerNowProvider)) == ref.watch(plannerDateProvider),
);

final plannerReadingsProvider = Provider<PlannerReadings>((ref) {
  final c = ref.watch(plannerConditionsProvider).value;
  final h = hourAt(c, ref.watch(plannerMomentProvider));
  final live = ref.watch(plannerIsNowProvider) ? c : null;
  return PlannerReadings(
    windKmh: live?.windKmh ?? h?.windKmh,
    // Each range goes with the reading it is shown for.
    windSpread: live?.windKmh != null ? live!.windSpread : h?.windSpread,
    waveSpread: live?.waveM != null ? live!.waveSpread : h?.waveSpread,
    windDirDeg: live?.windDirDeg ?? h?.windDirDeg,
    waveM: live?.waveM ?? h?.waveM,
    rainChancePct: h?.rainChancePct ?? live?.rainChancePct,
    tempC: live?.tempC ?? h?.tempC,
    weatherCode: live?.weatherCode ?? h?.weatherCode,
  );
});
