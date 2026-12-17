import 'dart:math' as math;

import 'nav.dart';

/// Plans the trip video recap (flag trip.video): which scene plays when,
/// how far along the route the camera is, and where photos and catches
/// appear. Pure Dart so it is the same on every phone and easy to test;
/// the 3D renderer only draws what this plan says.

typedef RoutePoint = ({DateTime at, double lat, double lng});

/// A photo or catch at a moment of the trip.
class RecapMoment {
  const RecapMoment({
    required this.at,
    required this.kind,
    this.photoPath,
    this.caption,
  });
  final DateTime at;
  final RecapMomentKind kind;
  final String? photoPath;
  final String? caption;
}

enum RecapMomentKind { photo, catchLogged }

enum RecapSceneKind { title, route, moment, end }

/// One scene of the video: [start] and [duration] in seconds; the camera
/// moves from [routeFrom] to [routeTo] (0 to 1 along the route).
class RecapScene {
  const RecapScene({
    required this.kind,
    required this.start,
    required this.duration,
    required this.routeFrom,
    required this.routeTo,
    this.moment,
  });
  final RecapSceneKind kind;
  final double start;
  final double duration;
  final double routeFrom;
  final double routeTo;
  final RecapMoment? moment;

  double get end => start + duration;
}

/// Video lengths on offer, in seconds; 30 is the default (owner decision).
const recapLengths = [15, 30, 60];
const defaultRecapLength = 30;

/// Seconds for the title card, each photo or catch, and the end card.
const _titleS = 2.0;
const _momentS = 3.5;
const _endS = 4.0;

/// Drops the first and last [metres] of the route so the video never shows
/// exactly where the trip started or ended (a jetty, a home). Keeps at least
/// two points when the route is long enough to have them.
List<RoutePoint> trimRouteEnds(List<RoutePoint> pts, {double metres = 300}) {
  if (pts.length < 3 || metres <= 0) return pts;
  var head = 0;
  var run = 0.0;
  while (head < pts.length - 1 && run < metres) {
    run += distanceM(
      pts[head].lat,
      pts[head].lng,
      pts[head + 1].lat,
      pts[head + 1].lng,
    );
    head++;
  }
  var tail = pts.length - 1;
  run = 0;
  while (tail > head && run < metres) {
    run += distanceM(
      pts[tail].lat,
      pts[tail].lng,
      pts[tail - 1].lat,
      pts[tail - 1].lng,
    );
    tail--;
  }
  if (tail - head < 1) return const [];
  return pts.sublist(head, tail + 1);
}

/// Where a moment falls along the route, 0 to 1, by time (photos taken
/// before the first fix go to the start).
double progressAt(List<RoutePoint> pts, DateTime at) {
  if (pts.length < 2) return 0;
  final cum = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    cum.add(
      cum.last +
          distanceM(pts[i - 1].lat, pts[i - 1].lng, pts[i].lat, pts[i].lng),
    );
  }
  final total = cum.last;
  if (total == 0) return 0;
  if (!at.isAfter(pts.first.at)) return 0;
  if (!at.isBefore(pts.last.at)) return 1;
  for (var i = 1; i < pts.length; i++) {
    if (!at.isAfter(pts[i].at)) {
      final span = pts[i].at.difference(pts[i - 1].at).inMilliseconds;
      final f = span == 0
          ? 1.0
          : at.difference(pts[i - 1].at).inMilliseconds / span;
      return (cum[i - 1] + (cum[i] - cum[i - 1]) * f) / total;
    }
  }
  return 1;
}

/// Picks at most [max] moments spread evenly over the trip, keeping every
/// catch before photos when there is no room for all.
List<RecapMoment> pickMoments(List<RecapMoment> all, int max) {
  final sorted = [...all]..sort((a, b) => a.at.compareTo(b.at));
  if (sorted.length <= max) return sorted;
  if (max <= 0) return const [];
  final catches = sorted
      .where((m) => m.kind == RecapMomentKind.catchLogged)
      .toList();
  if (catches.length >= max) return _spread(catches, max);
  final photos = sorted.where((m) => m.kind == RecapMomentKind.photo).toList();
  return [...catches, ..._spread(photos, max - catches.length)]
    ..sort((a, b) => a.at.compareTo(b.at));
}

List<T> _spread<T>(List<T> xs, int n) {
  if (n >= xs.length) return xs;
  if (n == 1) return [xs[xs.length ~/ 2]];
  return [
    for (var i = 0; i < n; i++) xs[(i * (xs.length - 1) / (n - 1)).round()],
  ];
}

/// The whole recap for [lengthS] seconds: title card, the route flown in
/// pieces with a pause at each moment, then the end card.
List<RecapScene> planRecap({
  required List<RoutePoint> route,
  required List<RecapMoment> moments,
  int lengthS = defaultRecapLength,
}) {
  final total = lengthS.toDouble();
  final flyS = math.max(0.0, total - _titleS - _endS);
  // Leave at least 40% of the flying time for the route itself.
  final maxMoments = (flyS * 0.6 / _momentS).floor();
  final picked = pickMoments(moments, maxMoments);
  final routeS = flyS - picked.length * _momentS;

  final scenes = <RecapScene>[
    const RecapScene(
      kind: RecapSceneKind.title,
      start: 0,
      duration: _titleS,
      routeFrom: 0,
      routeTo: 0,
    ),
  ];
  var t = _titleS;
  var at = 0.0;
  void fly(double to) {
    if (to <= at) return;
    final d = routeS * (to - at);
    if (d > 0) {
      scenes.add(
        RecapScene(
          kind: RecapSceneKind.route,
          start: t,
          duration: d,
          routeFrom: at,
          routeTo: to,
        ),
      );
      t += d;
    }
    at = to;
  }

  for (final m in picked) {
    fly(progressAt(route, m.at));
    scenes.add(
      RecapScene(
        kind: RecapSceneKind.moment,
        start: t,
        duration: _momentS,
        routeFrom: at,
        routeTo: at,
        moment: m,
      ),
    );
    t += _momentS;
  }
  fly(1);
  scenes.add(
    RecapScene(
      kind: RecapSceneKind.end,
      start: t,
      duration: total - t,
      routeFrom: 1,
      routeTo: 1,
    ),
  );
  return scenes;
}
