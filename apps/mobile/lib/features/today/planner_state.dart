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

/// Midnight of [d].
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today" at the place: the forecast's first day (the provider works in
/// the place's own time zone), else the phone's date.
final plannerTodayProvider = Provider<DateTime>((ref) {
  final c = ref.watch(plannerConditionsProvider).value;
  final now = ref.watch(nowProvider);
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

/// Modelled tide turns on [date]. Empty does not mean no tide: the
/// provider only sends the next two days.
List<Tide> tidesOn(LiveConditions c, DateTime date) => [
  for (final t in c.tides)
    if (dayOf(t.at) == date) t,
];

/// Whether the tide model covers all of [date] (curve points on it).
bool tideCoversDay(LiveConditions c, DateTime date) =>
    c.tideCurve.where((p) => dayOf(p.at) == date).length >= 12;
