import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/prototype/moon.dart';

void main() {
  test('known new moon (9 Dec 2026) is a new moon', () {
    final when = DateTime.utc(2026, 12, 9, 1);
    expect(moonPhase(when), MoonPhase.newMoon);
    expect(moonIllumination(when), lessThan(0.02));
  });

  test('known full moon (24 Dec 2026) is a full moon', () {
    final when = DateTime.utc(2026, 12, 24, 1);
    expect(moonPhase(when), MoonPhase.fullMoon);
    expect(moonIllumination(when), greaterThan(0.98));
  });

  test('age stays within one synodic month', () {
    for (var d = 0; d < 400; d += 7) {
      final age = moonAgeDays(DateTime.utc(2026).add(Duration(days: d)));
      expect(age, inInclusiveRange(0, synodicMonthDays));
    }
  });

  test('two major and two minor windows inside the day, sorted', () {
    final day = DateTime(2026, 12, 7);
    final windows = feedingWindows(day);
    expect(windows, hasLength(4));
    expect(windows.where((w) => w.kind == WindowKind.major), hasLength(2));
    for (final w in windows) {
      expect(w.start.day, day.day);
      final length = w.end.difference(w.start).inMinutes;
      expect(length, w.kind == WindowKind.major ? 120 : 60);
    }
    for (var i = 1; i < windows.length; i++) {
      expect(windows[i].start.isAfter(windows[i - 1].start), isTrue);
    }
  });
}
