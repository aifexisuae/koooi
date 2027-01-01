import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/core/astronomy.dart';

/// Sun and moon on 1 January and 1 July 2027 at places on every inhabited
/// continent, both hemispheres, both sides of the date line, with half-hour
/// and 45-minute time zones and daylight saving. Reference times are from
/// PyEphem 4.2.1 (upper limb, standard refraction) in each place's zone:
/// (name, lat, lng, minutes from UTC, month, sunrise, sunset, moonrise,
/// moonset), null where there is none that day.
const places =
    <(String, double, double, int, int, String?, String?, String?, String?)>[
      ('New York', 40.7, -74.01, -300, 1, '07:19', '16:39', '01:45', '12:07'),
      ('New York', 40.7, -74.01, -240, 7, '05:28', '20:31', '02:31', '18:24'),
      (
        'Los Angeles',
        33.99,
        -118.48,
        -480,
        1,
        '06:59',
        '16:56',
        '01:38',
        '12:23',
      ),
      (
        'Los Angeles',
        33.99,
        -118.48,
        -420,
        7,
        '05:46',
        '20:09',
        '02:57',
        '18:07',
      ),
      ("St John's", 47.57, -52.7, -210, 1, '07:48', '16:20', '02:01', '11:52'),
      ("St John's", 47.57, -52.7, -150, 7, '05:06', '21:02', '02:05', '18:57'),
      (
        'Rio de Janeiro',
        -22.97,
        -43.18,
        -180,
        1,
        '05:10',
        '18:42',
        '00:16',
        '13:35',
      ),
      (
        'Rio de Janeiro',
        -22.97,
        -43.18,
        -180,
        7,
        '06:34',
        '17:19',
        '03:48',
        '14:40',
      ),
      ('Ushuaia', -54.81, -68.3, -180, 1, '04:59', '22:13', '00:56', '16:39'),
      ('Ushuaia', -54.81, -68.3, -180, 7, '09:57', '17:16', '07:42', '14:12'),
      ('Honolulu', 21.28, -157.84, -600, 1, '07:08', '18:01', '02:02', '13:26'),
      ('Honolulu', 21.28, -157.84, -600, 7, '05:52', '19:17', '03:14', '17:16'),
      ('London', 51.5, 0.0, 0, 1, '08:05', '16:01', '02:01', '11:37'),
      ('London', 51.5, 0.0, 60, 7, '04:46', '21:20', '01:38', '19:08'),
      ('Tromso', 69.65, 18.96, 60, 1, null, null, '03:26', '09:25'),
      ('Tromso', 69.65, 18.96, 120, 7, null, null, null, null),
      ('Cape Town', -33.9, 18.42, 120, 1, '05:38', '20:00', '00:49', '14:37'),
      ('Cape Town', -33.9, 18.42, 120, 7, '07:52', '17:48', '04:58', '14:55'),
      ('Dubai', 25.08, 55.135, 240, 1, '07:04', '17:41', '01:22', '12:47'),
      ('Dubai', 25.08, 55.135, 240, 7, '05:32', '19:13', '02:21', '16:34'),
      ('Kochi', 9.97, 76.24, 330, 1, '06:41', '18:15', '01:09', '13:10'),
      ('Kochi', 9.97, 76.24, 330, 7, '06:07', '18:49', '02:55', '16:02'),
      ('Kathmandu', 27.72, 85.32, 345, 1, '06:54', '17:20', '01:05', '12:25'),
      ('Kathmandu', 27.72, 85.32, 345, 7, '05:11', '19:03', '01:55', '16:20'),
      ('Tokyo', 35.63, 139.78, 540, 1, '06:50', '16:38', '00:43', '11:45'),
      ('Tokyo', 35.63, 139.78, 540, 7, '04:28', '19:00', '01:05', '16:09'),
      ('Adelaide', -34.98, 138.51, 630, 1, '06:04', '20:33', '01:08', '14:48'),
      ('Adelaide', -34.98, 138.51, 570, 7, '07:24', '17:15', '04:08', '14:04'),
      ('Sydney', -33.89, 151.28, 660, 1, '05:46', '20:09', '00:47', '14:23'),
      ('Sydney', -33.89, 151.28, 600, 7, '07:00', '16:56', '03:41', '13:45'),
      ('Auckland', -36.84, 174.77, 780, 1, '06:04', '20:43', '01:08', '14:50'),
      ('Auckland', -36.84, 174.77, 720, 7, '07:34', '17:15', '04:11', '13:59'),
      ('Chatham', -43.95, -176.56, 825, 1, '05:51', '21:17', '01:08', '15:12'),
      ('Chatham', -43.95, -176.56, 765, 7, '08:06', '17:03', '04:43', '13:43'),
      ('Kiritimati', 1.98, -157.48, 840, 1, '06:32', '18:33', '00:50', '13:08'),
      ('Kiritimati', 1.98, -157.48, 840, 7, '06:26', '18:40', '02:55', '15:30'),
    ];

void main() {
  for (final (name, lat, lng, offset, month, sr, ss, mr, ms) in places) {
    test('$name, 1/$month: sun and moon on the place clock', () {
      final s = skyDay(
        DateTime(2027, month),
        lat,
        lng,
        utcOffset: Duration(minutes: offset),
      );
      // Low over the horizon near the poles, a small error is more minutes.
      final tolerance = lat.abs() > 60 ? 15 : 5;
      void near(String what, DateTime? got, String? want) {
        if (want == null) return expect(got, isNull, reason: what);
        expect(got, isNotNull, reason: what);
        final at = DateTime.parse(
          '2027-${'$month'.padLeft(2, '0')}-01 $want:00',
        );
        expect(
          got!.difference(at).inMinutes.abs(),
          lessThanOrEqualTo(tolerance),
          reason: '$what: got $got, want $at',
        );
      }

      near('sunrise', s.sunrise, sr);
      near('sunset', s.sunset, ss);
      near('moonrise', s.moonrise, mr);
      near('moonset', s.moonset, ms);
    });
  }

  test('a phone clock is moved to any place, across the date line too', () {
    // Noon on 1 January in London.
    final noon = DateTime(2027, 1, 1, 12);
    DateTime at(int minutes) =>
        wallClockAt(noon, Duration.zero, Duration(minutes: minutes));
    expect(at(-600), DateTime(2027, 1, 1, 2)); // Honolulu
    expect(at(-210), DateTime(2027, 1, 1, 8, 30)); // St John's
    expect(at(345), DateTime(2027, 1, 1, 17, 45)); // Kathmandu
    expect(at(825), DateTime(2027, 1, 2, 1, 45)); // Chatham Islands
    expect(at(840), DateTime(2027, 1, 2, 2)); // Kiritimati
    expect(
      wallClockAt(
        DateTime(2027, 1, 2, 2),
        const Duration(hours: 14),
        const Duration(hours: -10),
      ),
      DateTime(2027, 1, 1, 2),
    );
  });
}
