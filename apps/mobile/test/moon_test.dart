import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/core/astronomy.dart';
import 'package:koooi/prototype/moon.dart';

/// Reference times are from PyEphem 4.2.1 (upper limb, standard refraction),
/// in Asia/Kolkata. Our low-precision formulae must land within 5 minutes.
void main() {
  void near(DateTime? got, int h, int m, {DateTime? on}) {
    expect(got, isNotNull);
    final day = on ?? got!;
    final want = DateTime(day.year, day.month, day.day, h, m);
    expect(
      got!.difference(want).inMinutes.abs(),
      lessThanOrEqualTo(5),
      reason: 'got $got, want $want',
    );
  }

  test('Kochi, 9 Dec 2026 (new moon): sun and moon events', () {
    final s = skyDay(
      DateTime(2026, 12, 9),
      9.93,
      76.26,
      utcOffset: kolkataOffset,
    );
    near(s.sunrise, 6, 30);
    near(s.sunset, 18, 4);
    near(s.moonrise, 6, 36);
    near(s.moonset, 18, 18);
    expect(s.upperTransits, hasLength(1));
    near(s.upperTransits.single, 12, 27);
    near(s.lowerTransits.single, 0, 1);
  });

  test('Kozhikode, 3 Jan 2027: moonrise before dawn', () {
    final s = skyDay(
      DateTime(2027, 1, 3),
      11.25,
      75.78,
      utcOffset: kolkataOffset,
    );
    near(s.sunrise, 6, 46);
    near(s.sunset, 18, 15);
    near(s.moonrise, 2, 53);
    near(s.moonset, 14, 36);
    near(s.upperTransits.single, 8, 45);
    near(s.lowerTransits.single, 21, 9);
  });

  test('a day with no moonset has no moonset window', () {
    // Thiruvananthapuram, 21 Jun 2026: the moon sets just after midnight.
    final s = skyDay(
      DateTime(2026, 6, 21),
      8.5,
      76.95,
      utcOffset: kolkataOffset,
    );
    expect(s.moonset, isNull);
    near(s.moonrise, 11, 52);
    final w = feedingWindows(
      DateTime(2026, 6, 21),
      lat: 8.5,
      lng: 76.95,
      utcOffset: kolkataOffset,
    );
    expect(w, hasLength(3));
    expect(w.where((x) => x.anchor == WindowAnchor.moonset), isEmpty);
  });

  test('a transit just after midnight opens its window the day before', () {
    final w = feedingWindows(DateTime(2026, 12, 9), utcOffset: kolkataOffset);
    final first = w.first;
    expect(first.kind, WindowKind.major);
    expect(first.anchor, WindowAnchor.moonUnderfoot);
    expect(first.start.day, 8);
    expect(first.end.day, 9);
    expect(first.end.difference(first.start).inMinutes, 120);
  });

  test('windows are two hours for transits, one for rise and set, sorted', () {
    final w = feedingWindows(
      DateTime(2027, 1, 3),
      lat: 11.25,
      lng: 75.78,
      utcOffset: kolkataOffset,
    );
    expect(w, hasLength(4));
    for (final x in w) {
      expect(
        x.end.difference(x.start).inMinutes,
        x.kind == WindowKind.major ? 120 : 60,
      );
    }
    for (var i = 1; i < w.length; i++) {
      expect(w[i].start.isAfter(w[i - 1].start), isTrue);
    }
  });

  test('known new moon (9 Dec 2026) and full moon (24 Dec 2026)', () {
    expect(moonPhase(DateTime.utc(2026, 12, 9, 1)), MoonPhase.newMoon);
    expect(moonIllumination(DateTime.utc(2026, 12, 9, 1)), lessThan(0.02));
    expect(moonPhase(DateTime.utc(2026, 12, 24, 1)), MoonPhase.fullMoon);
    expect(moonIllumination(DateTime.utc(2026, 12, 24, 1)), greaterThan(0.98));
  });

  test('another time zone shifts the same instants', () {
    final ist = skyDay(
      DateTime(2026, 12, 9),
      9.93,
      76.26,
      utcOffset: kolkataOffset,
    );
    final utc = skyDay(
      DateTime(2026, 12, 9),
      9.93,
      76.26,
      utcOffset: Duration.zero,
    );
    // Sunrise in Kochi is 01:00 UTC on the same day.
    expect(
      ist.sunrise!.difference(utc.sunrise!).inMinutes.abs() - 330,
      lessThanOrEqualTo(1),
    );
  });

  test('Dubai on UAE time: sunrise in the morning, not shifted to India', () {
    final s = skyDay(
      DateTime(2026, 12, 17),
      25.27,
      55.30,
      utcOffset: const Duration(hours: 4),
    );
    // Dubai sunrise in mid-December is about 07:00 local (03:00 UTC).
    expect(s.sunrise!.hour, 6);
    expect(s.sunset!.hour, 17);
  });

  test('times default to the phone clock', () {
    final day = DateTime(2026, 12, 17);
    final byDefault = skyDay(day, 25.27, 55.30);
    final explicit = skyDay(day, 25.27, 55.30, utcOffset: phoneUtcOffset(day));
    expect(byDefault.sunrise, explicit.sunrise);
    expect(byDefault.sunset, explicit.sunset);
  });
}
