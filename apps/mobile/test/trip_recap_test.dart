import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/trip_recap.dart';

final _t0 = DateTime(2026, 12, 15, 6);

/// A straight route north, one point a minute, about 185 m apart.
List<RoutePoint> _route(int n) => [
  for (var i = 0; i < n; i++)
    (at: _t0.add(Duration(minutes: i)), lat: 9.6 + i / 600, lng: 76.4),
];

RecapMoment _photo(int min) => RecapMoment(
  at: _t0.add(Duration(minutes: min)),
  kind: RecapMomentKind.photo,
  photoPath: '/p$min.jpg',
);

RecapMoment _catch(int min) => RecapMoment(
  at: _t0.add(Duration(minutes: min)),
  kind: RecapMomentKind.catchLogged,
  caption: 'Pearl spot',
);

void main() {
  group('trimRouteEnds', () {
    test('drops about 300 m from each end', () {
      final trimmed = trimRouteEnds(_route(11));
      // 185 m steps: two points go from each end.
      expect(trimmed.length, 7);
      expect(trimmed.first.lat, closeTo(9.6 + 2 / 600, 1e-9));
      expect(trimmed.last.lat, closeTo(9.6 + 8 / 600, 1e-9));
    });

    test('a trip shorter than both margins shows no route', () {
      expect(trimRouteEnds(_route(3)), isEmpty);
    });

    test('drift at the jetty does not use up the margin', () {
      // An hour of 50 m GPS jumps beside the mooring, then the trip.
      final trip = _route(11);
      final jitter = [
        for (var i = 0; i < 60; i++)
          (at: _t0, lat: 9.6 + (i.isEven ? 0 : 0.00045), lng: 76.4),
      ];
      expect(
        trimRouteEnds([...jitter, ...trip]).first.lat,
        closeTo(9.6 + 2 / 600, 1e-9),
      );
    });

    test('zero metres keeps everything', () {
      expect(trimRouteEnds(_route(5), metres: 0), hasLength(5));
    });
  });

  group('progressAt', () {
    test('is 0 before the route, 1 after, and by distance between', () {
      final r = _route(11);
      expect(progressAt(r, _t0.subtract(const Duration(hours: 1))), 0);
      expect(progressAt(r, _t0.add(const Duration(hours: 1))), 1);
      expect(
        progressAt(r, _t0.add(const Duration(minutes: 5))),
        closeTo(0.5, 1e-6),
      );
      expect(
        progressAt(r, _t0.add(const Duration(minutes: 2, seconds: 30))),
        closeTo(0.25, 1e-6),
      );
    });

    test('is 0 without a route', () {
      expect(progressAt(const [], _t0), 0);
    });
  });

  group('pickMoments', () {
    test('keeps every catch first, then spreads photos', () {
      final all = [
        for (var i = 0; i < 10; i++) _photo(i),
        _catch(4),
        _catch(7),
      ];
      final picked = pickMoments(all, 4);
      expect(picked, hasLength(4));
      expect(
        picked.where((m) => m.kind == RecapMomentKind.catchLogged),
        hasLength(2),
      );
      expect(
        picked.map((m) => m.at),
        orderedEquals([...picked.map((m) => m.at)]..sort()),
      );
      final photos = picked.where((m) => m.kind == RecapMomentKind.photo);
      expect(photos.first.photoPath, '/p0.jpg');
      expect(photos.last.photoPath, '/p9.jpg');
    });

    test('returns all when they fit and none when there is no room', () {
      expect(pickMoments([_photo(1), _catch(2)], 5), hasLength(2));
      expect(pickMoments([_photo(1)], 0), isEmpty);
    });
  });

  group('planRecap', () {
    void checkTimeline(List<RecapScene> s, int length) {
      expect(s.first.kind, RecapSceneKind.title);
      expect(s.last.kind, RecapSceneKind.end);
      for (var i = 1; i < s.length; i++) {
        expect(s[i].start, closeTo(s[i - 1].end, 1e-9));
        expect(s[i].routeFrom, greaterThanOrEqualTo(s[i - 1].routeFrom));
      }
      expect(s.last.end, closeTo(length.toDouble(), 1e-9));
      expect(s.last.duration, closeTo(4, 1e-9));
    }

    test('30 s with photos and a catch, in trip order', () {
      final s = planRecap(
        route: _route(11),
        moments: [_photo(2), _catch(5), _photo(8)],
      );
      checkTimeline(s, 30);
      final moments = s.where((x) => x.kind == RecapSceneKind.moment).toList();
      expect(moments, hasLength(3));
      expect(moments[1].moment!.kind, RecapMomentKind.catchLogged);
      expect(moments[1].routeFrom, closeTo(0.5, 1e-6));
      expect(s.lastWhere((x) => x.kind == RecapSceneKind.route).routeTo, 1);
    });

    test('a 15 s video keeps only what fits', () {
      final s = planRecap(
        route: _route(11),
        moments: [for (var i = 0; i < 10; i++) _photo(i)],
        lengthS: 15,
      );
      checkTimeline(s, 15);
      // 9 s of flying, 60% for moments: one 3.5 s moment.
      expect(s.where((x) => x.kind == RecapSceneKind.moment), hasLength(1));
    });

    test('every length on offer adds up, even with no route', () {
      for (final len in recapLengths) {
        checkTimeline(planRecap(route: const [], moments: [_photo(1)]), 30);
        checkTimeline(
          planRecap(route: _route(11), moments: const [], lengthS: len),
          len,
        );
      }
    });
  });
}
