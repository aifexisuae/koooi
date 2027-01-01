import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/recap_ground.dart';
import '../../data/trip_recap.dart';
import '../../design/tokens.g.dart';

/// Draws the trip video, one frame at a time: a 3D flight over the sea and
/// coast that follows the route, with the trip's photos and numbers on top.
/// The same painter draws the preview on screen and the frames of the file.

/// Every frame is laid out at this size and scaled to where it is shown.
const recapSize = Size(720, 1280);

/// Words and numbers shown in the video, already in the angler's language.
typedef RecapTexts = ({
  String title,
  String date,
  String timeLabel,
  String distanceLabel,
  String catchesLabel,
  String catches,
  String madeWith,
  String attribution,
  String Function(Duration elapsed) clock,
  String Function(double metres) distance,
});

/// Everything the video needs, ready to draw.
class RecapStory {
  RecapStory({
    required this.route,
    required this.scenes,
    required this.lengthS,
    required this.duration,
    required this.distanceM,
    required this.texts,
    this.ground = const [],
    this.photos = const {},
    RecapGeometry? geometry,
  }) : geo = geometry ?? RecapGeometry(route, scenes);

  final List<RoutePoint> route;
  final List<RecapScene> scenes;
  final int lengthS;
  final Duration duration;
  final double distanceM;
  final RecapTexts texts;
  final List<GroundLayer> ground;
  final Map<String, ui.Image> photos;
  final RecapGeometry geo;
}

/// The route in flat metres, evenly resampled, and the smooth path the
/// camera looks at.
class RecapGeometry {
  RecapGeometry(List<RoutePoint> route, List<RecapScene> scenes)
    : frame = _frameOf(route) {
    final pts = [for (final p in route) frame.at(p.lat, p.lng)];
    final cum = <double>[0];
    for (var i = 1; i < pts.length; i++) {
      cum.add(cum.last + (pts[i] - pts[i - 1]).distance);
    }
    length = cum.last;
    var j = 0;
    for (var i = 0; i <= _n; i++) {
      final d = length * i / _n;
      while (j < pts.length - 2 && cum[j + 1] < d) {
        j++;
      }
      final span = pts.length < 2 ? 0.0 : cum[j + 1] - cum[j];
      final f = span == 0 ? 0.0 : ((d - cum[j]) / span).clamp(0.0, 1.0);
      path.add(
        pts.length < 2 ? pts.first : Offset.lerp(pts[j], pts[j + 1], f)!,
      );
    }
    for (final p in path) {
      half = math.max(half, math.max(p.dx.abs(), p.dy.abs()));
    }
    // Averaged twice: the camera glides, whatever the boat does.
    _look = _smooth(_smooth(path));

    var flyS = 0.0;
    for (final s in scenes) {
      if (s.kind == RecapSceneKind.route) flyS += s.duration;
    }
    // Close enough to feel fast, never so close that a long trip races past.
    final extent = half * 2;
    final pace = flyS == 0 ? 0.0 : length / flyS * 1.2;
    // Satellite detail is about 10 m; any closer and it only gets blurry.
    flyDistance = math.max(
      math.max(extent * 0.28, pace).clamp(500.0, extent + 500),
      3000,
    );
    wideDistance = math.max(extent * 2.2 + 600, flyDistance);
    final far = path.reduce(
      (a, b) => (a - path.first).distance > (b - path.first).distance ? a : b,
    );
    final d = far - path.first;
    startHeading = d == Offset.zero ? 0 : math.atan2(d.dx, d.dy);
  }

  static const _n = 1500;

  static GroundFrame _frameOf(List<RoutePoint> route) {
    var s = 90.0, n = -90.0, w = 180.0, e = -180.0;
    for (final p in route) {
      s = math.min(s, p.lat);
      n = math.max(n, p.lat);
      w = math.min(w, p.lng);
      e = math.max(e, p.lng);
    }
    return GroundFrame((s + n) / 2, (w + e) / 2);
  }

  static List<Offset> _smooth(List<Offset> p) {
    const window = 30;
    final sums = <Offset>[Offset.zero];
    for (final o in p) {
      sums.add(sums.last + o);
    }
    return [
      for (var i = 0; i < p.length; i++)
        () {
          // The same reach on both sides, so the ends stay put.
          final r = math.min(window, math.min(i, p.length - 1 - i));
          return (sums[i + r + 1] - sums[i - r]) / (2 * r + 1);
        }(),
    ];
  }

  final GroundFrame frame;
  final List<Offset> path = [];
  late final List<Offset> _look;
  late final double length;

  /// Half the width of the square that holds the route, in metres.
  double half = 0;
  late final double flyDistance;
  late final double wideDistance;
  late final double startHeading;

  static Offset _on(List<Offset> p, double f) {
    final x = f.clamp(0.0, 1.0) * (p.length - 1);
    final i = math.min(x.floor(), p.length - 2);
    return Offset.lerp(p[i], p[i + 1], x - i)!;
  }

  Offset boat(double f) => _on(path, f);
  Offset look(double f) => _on(_look, f);

  /// Direction of travel at [f], in radians clockwise from north.
  double course(double f) {
    final d = boat(math.min(1, f + 0.004)) - boat(math.max(0, f - 0.004));
    return d == Offset.zero ? startHeading : math.atan2(d.dx, d.dy);
  }
}

/// A camera above the sea looking at a point on it.
class RecapCamera {
  RecapCamera({
    required Offset target,
    required this.distance,
    required double heading,
    required double pitch,
  }) : _sinP = math.sin(pitch),
       _cosP = math.cos(pitch),
       _fwd = Offset(math.sin(heading), math.cos(heading)),
       _right = Offset(math.cos(heading), -math.sin(heading)) {
    height = distance * _sinP;
    _ground = target - _fwd * (distance * _cosP);
    horizon = _cy - focal * _sinP / _cosP;
  }

  static const focal = 950.0;
  static const _cx = 360.0;
  static const _cy = 700.0;

  final double distance;
  final double _sinP;
  final double _cosP;
  final Offset _fwd;
  final Offset _right;
  late final double height;
  late final Offset _ground;

  /// Screen height of the horizon.
  late final double horizon;

  /// Where a ground point (raised by [up] metres) is on screen; null when
  /// it is behind the camera. [scale] is pixels per metre there.
  ({Offset at, double scale})? project(Offset p, [double up = 0]) {
    final d = p - _ground;
    final along = d.dx * _fwd.dx + d.dy * _fwd.dy;
    final side = d.dx * _right.dx + d.dy * _right.dy;
    final drop = height - up;
    final depth = along * _cosP + drop * _sinP;
    if (depth < distance * 0.05) return null;
    final down = drop * _cosP - along * _sinP;
    final s = focal / depth;
    return (at: Offset(_cx + side * s, _cy + down * s), scale: s);
  }

  /// The ground point seen at a screen position below the horizon.
  Offset ground(Offset screen) {
    final x = (screen.dx - _cx) / focal, y = (screen.dy - _cy) / focal;
    final t = height / math.max(1e-6, _sinP + y * _cosP);
    return _ground + _fwd * (t * (_cosP - y * _sinP)) + _right * (t * x);
  }
}

double _ease(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

class RecapPainter {
  RecapPainter(this.story);
  final RecapStory story;

  static const _sky = Color(0xFF7CC4F2);
  static const _haze = Color(0xFFDDF1FA);
  static const _seaFar = Color(0xFF2C86C4);
  static const _seaNear = Color(0xFF083A6B);

  /// The ripples are the same in every video.
  static ui.Image? _waves;

  RecapScene _sceneAt(double t) => story.scenes.lastWhere(
    (s) => s.start <= t,
    orElse: () => story.scenes.first,
  );

  /// How far along the route the boat is at [t] seconds.
  double progress(double t) {
    final s = _sceneAt(t);
    if (s.duration <= 0) return s.routeTo;
    // Slows into each photo and away from it.
    final x = (t - s.start) / s.duration;
    final eased = x * 0.5 + _ease(x) * 0.5;
    return s.routeFrom + (s.routeTo - s.routeFrom) * eased;
  }

  RecapCamera camera(double t) {
    final g = story.geo;
    final f = progress(t);
    final end = story.scenes.last;
    // 1 when flying, 0 for the wide view at the start and the end.
    final close =
        _ease((t - 0.6) / 3) *
        (1 - _ease((t - end.start) / (end.duration * 0.6)));
    double mix(double wide, double near) =>
        wide * math.pow(near / wide, close).toDouble();
    final distance = mix(g.wideDistance, g.flyDistance);
    // Keep the boat in the picture when the route doubles back.
    final boat = g.boat(f);
    var look = g.look(f);
    final off = look - boat;
    final reach = distance * 0.22;
    if (off.distance > reach) look = boat + off * (reach / off.distance);
    final heading = g.startHeading - 0.45 + 1.1 * t / story.lengthS;
    // The wide view sits a little high, clear of the numbers below it.
    final wide = Offset(math.sin(heading), math.cos(heading)) * (-0.3 * g.half);
    return RecapCamera(
      target: Offset.lerp(wide, look, close)!,
      distance: distance,
      heading: heading,
      pitch: ui.lerpDouble(0.98, 0.56, close)!,
    );
  }

  void paint(Canvas canvas, Size size, double seconds) {
    final t = seconds.clamp(0.0, story.lengthS.toDouble());
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / recapSize.width, size.height / recapSize.height);
    final cam = camera(t);
    final f = progress(t);
    _paintWorld(canvas, cam, t);
    _paintRoute(canvas, cam, f);
    _paintPins(canvas, cam, t);
    _paintBoat(canvas, cam, f, t);
    _paintMoment(canvas, cam, t);
    _paintOverlay(canvas, t, f);
    canvas.restore();
  }

  // The world ---------------------------------------------------------------

  void _paintWorld(Canvas canvas, RecapCamera cam, double t) {
    final all = Offset.zero & recapSize;
    final hz = cam.horizon;
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, hz - 420),
          Offset(0, hz),
          const [_sky, _haze],
        ),
    );
    final top = math.max(0.0, hz);
    canvas.drawRect(
      Rect.fromLTRB(0, top, all.right, all.bottom),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, hz),
          Offset(0, math.max(hz + 700, all.bottom)),
          const [_seaFar, _seaNear],
        ),
    );
    // Two sizes of ripples, so the sea moves past even far from land.
    final waves = _waves ??= _drawWaves();
    final size = story.geo.flyDistance * 0.55;
    _mesh(canvas, cam, waves, size, Offset(t * size * 0.012, 0), 0.32, true);
    _mesh(
      canvas,
      cam,
      waves,
      size * 0.31,
      Offset(0, t * size * 0.008),
      0.22,
      true,
    );
    for (final g in story.ground) {
      _mesh(
        canvas,
        cam,
        g.image,
        g.half * 2,
        Offset(-g.half, g.half),
        1,
        false,
      );
    }
    // Haze towards the horizon.
    canvas.drawRect(
      Rect.fromLTRB(0, math.max(0, hz - 2), all.right, all.bottom),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, hz),
          Offset(0, hz + 330),
          [_haze, _haze.withValues(alpha: 0.35), _haze.withValues(alpha: 0)],
          const [0, 0.3, 1],
        ),
    );
  }

  /// Lays [image] flat on the sea. Its square is [side] metres with the top
  /// left corner at [corner]; ripples repeat and fade with distance.
  void _mesh(
    Canvas canvas,
    RecapCamera cam,
    ui.Image image,
    double side,
    Offset corner,
    double alpha,
    bool repeat,
  ) {
    const cols = 12, rows = 56;
    final y0 = math.max(-2.0, cam.horizon + 1.5);
    final pos = <Offset>[], tex = <Offset>[], colors = <Color>[];
    final px = image.width / side;
    for (var r = 0; r <= rows; r++) {
      final v = r / rows;
      // Rows sit closer together near the horizon.
      final y = y0 + (recapSize.height - y0) * v * v;
      for (var c = 0; c <= cols; c++) {
        final p = Offset(recapSize.width * c / cols, y);
        final g = cam.ground(p);
        pos.add(p);
        tex.add(Offset((g.dx - corner.dx) * px, (corner.dy - g.dy) * px));
        final fade = repeat ? alpha * _ease(v * 1.5) : alpha;
        colors.add(Color.fromRGBO(255, 255, 255, fade));
      }
    }
    final idx = <int>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final a = r * (cols + 1) + c, b = a + cols + 1;
        idx.addAll([a, a + 1, b, a + 1, b + 1, b]);
      }
    }
    final mode = repeat ? TileMode.repeated : TileMode.decal;
    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      pos,
      textureCoordinates: tex,
      colors: colors,
      indices: idx,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..shader = ui.ImageShader(
          image,
          mode,
          mode,
          Matrix4.identity().storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    vertices.dispose();
  }

  /// A seamless square of soft wave crests.
  static ui.Image _drawWaves() {
    const s = 512.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final rnd = math.Random(7);
    for (var i = 0; i < 260; i++) {
      final x = rnd.nextDouble() * s, y = rnd.nextDouble() * s;
      final w = 14 + rnd.nextDouble() * 46;
      final light = rnd.nextDouble() < 0.6;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.5 + rnd.nextDouble() * 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6)
        ..color = (light ? Colors.white : const Color(0xFF02274D)).withValues(
          alpha: 0.25 + rnd.nextDouble() * 0.5,
        );
      // Drawn on every side it touches, so the square repeats cleanly.
      for (final dx in const [-s, 0.0, s]) {
        for (final dy in const [-s, 0.0, s]) {
          c.drawPath(
            Path()
              ..moveTo(x + dx - w / 2, y + dy)
              ..quadraticBezierTo(
                x + dx,
                y + dy - w * 0.22,
                x + dx + w / 2,
                y + dy,
              ),
            paint,
          );
        }
      }
    }
    final pic = rec.endRecording();
    final img = pic.toImageSync(s.toInt(), s.toInt());
    pic.dispose();
    return img;
  }

  // The route ---------------------------------------------------------------

  void _paintRoute(Canvas canvas, RecapCamera cam, double f) {
    final g = story.geo;
    final last = (f * (g.path.length - 1)).floor();
    final line = Path();
    var open = false;
    void add(Offset p) {
      final s = cam.project(p)?.at;
      if (s == null) {
        open = false;
      } else if (open) {
        line.lineTo(s.dx, s.dy);
      } else {
        line.moveTo(s.dx, s.dy);
        open = true;
      }
    }

    for (var i = 0; i <= last; i++) {
      add(g.path[i]);
    }
    add(g.boat(f));
    Paint stroke(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = c;
    canvas.drawPath(
      line,
      stroke(KoooiTokens.colorSun400.withValues(alpha: 0.55), 20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(line, stroke(KoooiTokens.colorWhite, 11));
    canvas.drawPath(line, stroke(KoooiTokens.colorSun400, 7));
  }

  void _paintBoat(Canvas canvas, RecapCamera cam, double f, double t) {
    final g = story.geo;
    final here = g.boat(f);
    final p = cam.project(here);
    if (p == null) return;
    // Always the same size on screen: a marker, not a scale model.
    final m = 58 / p.scale;
    final a = g.course(f);
    final fwd = Offset(math.sin(a), math.cos(a));
    final right = Offset(math.cos(a), -math.sin(a));
    Offset? at(double along, double side, double up) =>
        cam.project(here + fwd * (along * m) + right * (side * m), up * m)?.at;

    final ring = (t * 0.9) % 1;
    canvas.drawOval(
      Rect.fromCenter(
        center: p.at,
        width: 70 + 90 * ring,
        height: (70 + 90 * ring) * 0.55,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = KoooiTokens.colorWhite.withValues(alpha: 0.6 * (1 - ring)),
    );

    void face(List<Offset?> pts, Color c) {
      if (pts.contains(null)) return;
      canvas.drawPath(
        Path()..addPolygon([for (final o in pts) o!], true),
        Paint()..color = c,
      );
    }

    const w = 0.34;
    final bow = at(1.05, 0, 0.42), bowLow = at(0.8, 0, 0);
    final deck = [
      bow,
      at(0.45, w, 0.36),
      at(-0.8, w, 0.32),
      at(-0.8, -w, 0.32),
      at(0.45, -w, 0.36),
    ];
    final low = [
      bowLow,
      at(0.4, w * 0.8, 0),
      at(-0.75, w * 0.8, 0),
      at(-0.75, -w * 0.8, 0),
      at(0.4, -w * 0.8, 0),
    ];
    for (var i = 0; i < 5; i++) {
      final j = (i + 1) % 5;
      face([
        deck[i],
        deck[j],
        low[j],
        low[i],
      ], i == 2 ? KoooiTokens.colorCoral700 : KoooiTokens.colorCoral500);
    }
    face(deck, KoooiTokens.colorWhite);
    // The cabin: its sides, then the roof.
    final base = [
      at(0.25, 0.2, 0.36),
      at(-0.3, 0.2, 0.36),
      at(-0.3, -0.2, 0.36),
      at(0.25, -0.2, 0.36),
    ];
    final roof = [
      at(0.2, 0.2, 0.8),
      at(-0.3, 0.2, 0.8),
      at(-0.3, -0.2, 0.8),
      at(0.2, -0.2, 0.8),
    ];
    for (var i = 0; i < 4; i++) {
      final j = (i + 1) % 4;
      face([base[i], base[j], roof[j], roof[i]], KoooiTokens.colorBlue700);
    }
    face(roof, KoooiTokens.colorBlue100);
  }

  /// Photo pins stand up from the sea once the boat has passed them.
  void _paintPins(Canvas canvas, RecapCamera cam, double t) {
    final pins = <({Offset at, double scale, RecapMoment m, double grow})>[];
    for (final s in story.scenes) {
      final m = s.moment;
      if (m == null || t < s.start) continue;
      final p = cam.project(story.geo.boat(s.routeFrom));
      if (p == null) continue;
      pins.add((
        at: p.at,
        scale: p.scale,
        m: m,
        grow: _ease((t - s.start) / 0.5),
      ));
    }
    pins.sort((a, b) => a.scale.compareTo(b.scale));
    for (final p in pins) {
      final top = p.at - Offset(0, 96 * p.grow);
      canvas.drawLine(
        p.at,
        top,
        Paint()
          ..strokeWidth = 5
          ..color = KoooiTokens.colorWhite,
      );
      final r = 38 * p.grow;
      canvas.drawCircle(
        top,
        r + 5,
        Paint()
          ..color = p.m.kind == RecapMomentKind.catchLogged
              ? KoooiTokens.colorCoral500
              : KoooiTokens.colorWhite,
      );
      final img = story.photos[p.m.photoPath];
      if (img != null) {
        _photo(
          canvas,
          img,
          RRect.fromRectAndRadius(
            Rect.fromCircle(center: top, radius: r),
            Radius.circular(r),
          ),
          1,
        );
      } else {
        canvas.drawCircle(top, r * 0.45, Paint()..color = Colors.white);
      }
    }
  }

  void _photo(Canvas canvas, ui.Image img, RRect box, double zoom) {
    final out = box.outerRect;
    if (out.isEmpty) return;
    final scale =
        math.max(out.width / img.width, out.height / img.height) * zoom;
    final src = Rect.fromCenter(
      center: Offset(img.width / 2, img.height / 2),
      width: out.width / scale,
      height: out.height / scale,
    );
    canvas.save();
    canvas.clipRRect(box);
    canvas.drawImageRect(
      img,
      src,
      out,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  /// A photo or catch opens from its pin, drifts closer, and goes back.
  void _paintMoment(Canvas canvas, RecapCamera cam, double t) {
    final s = _sceneAt(t);
    final m = s.moment;
    if (m == null) return;
    final x = t - s.start;
    final open = _ease(x / 0.55) * (1 - _ease((x - s.duration + 0.4) / 0.4));
    if (open <= 0) return;
    final pin = cam.project(story.geo.boat(s.routeFrom))?.at;
    const full = Rect.fromLTWH(70, 230, 580, 725);
    final img = story.photos[m.photoPath];
    final at = m.caption;
    if (img != null) {
      canvas.drawRect(
        Offset.zero & recapSize,
        Paint()..color = Color.fromRGBO(3, 24, 48, 0.45 * open),
      );
      final from = Rect.fromCircle(
        center: (pin ?? full.center) - const Offset(0, 96),
        radius: 38,
      );
      final r = Rect.lerp(from, full, open)!;
      final frame = RRect.fromRectAndRadius(
        r.inflate(10 * open),
        Radius.circular(ui.lerpDouble(43, 40, open)!),
      );
      canvas.drawRRect(frame, Paint()..color = KoooiTokens.colorWhite);
      _photo(
        canvas,
        img,
        RRect.fromRectAndRadius(r, const Radius.circular(32)),
        1.02 + 0.12 * x / s.duration,
      );
    }
    if (at != null && at.isNotEmpty) {
      _text(
        canvas,
        at,
        Offset(360, img != null ? full.bottom + 58 : 420),
        size: 36,
        weight: FontWeight.w800,
        alpha: open,
        pill: true,
      );
    }
  }

  // Words -------------------------------------------------------------------

  void _paintOverlay(Canvas canvas, double t, double f) {
    final x = story.texts;
    final end = story.scenes.last;
    final titleOut = 1 - _ease((t - 1.9) / 0.6);
    final endIn = _ease((t - end.start - 0.9) / 0.7);

    // Shade behind the words at the bottom.
    canvas.drawRect(
      const Rect.fromLTRB(0, 960, 720, 1280),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 960),
          const Offset(0, 1280),
          const [Color(0x00031830), Color(0x99031830), Color(0xD9031830)],
          const [0, 0.4, 1],
        ),
    );

    if (titleOut > 0) {
      final a = titleOut * _ease(t / 0.5);
      _text(
        canvas,
        x.title,
        const Offset(360, 300),
        size: 62,
        weight: FontWeight.w800,
        alpha: a,
      );
      _text(canvas, x.date, const Offset(360, 376), size: 34, alpha: a);
    }

    // The running numbers, until the end card takes over.
    final run = _ease((t - 2) / 0.6) * (1 - endIn);
    if (run > 0) {
      final elapsed = Duration(
        seconds: (story.duration.inSeconds * _timeAt(f)).round(),
      );
      _stat(canvas, 200, 1110, x.timeLabel, x.clock(elapsed), run);
      _stat(
        canvas,
        520,
        1110,
        x.distanceLabel,
        x.distance(story.distanceM * f),
        run,
      );
    }

    if (endIn > 0) {
      canvas.drawRect(
        Offset.zero & recapSize,
        Paint()..color = Color.fromRGBO(3, 24, 48, 0.38 * endIn),
      );
      _text(
        canvas,
        x.title,
        const Offset(360, 290),
        size: 54,
        weight: FontWeight.w800,
        alpha: endIn,
      );
      _text(canvas, x.date, const Offset(360, 356), size: 30, alpha: endIn);
      _stat(canvas, 140, 1000, x.timeLabel, x.clock(story.duration), endIn);
      _stat(
        canvas,
        360,
        1000,
        x.distanceLabel,
        x.distance(story.distanceM),
        endIn,
      );
      _stat(canvas, 580, 1000, x.catchesLabel, x.catches, endIn);
      _text(
        canvas,
        x.madeWith,
        const Offset(360, 1150),
        size: 36,
        weight: FontWeight.w800,
        alpha: endIn,
        color: KoooiTokens.colorSun400,
      );
    } else {
      _text(
        canvas,
        'Koooi',
        const Offset(360, 72),
        size: 34,
        weight: FontWeight.w800,
        alpha: 0.95,
      );
    }
    // The map licence asks for this on every frame.
    _text(
      canvas,
      x.attribution,
      const Offset(360, 1234),
      size: 14,
      maxLines: 3,
      alpha: 0.85,
    );
  }

  /// Share of the trip's time gone when the boat is at [f] of the route.
  double _timeAt(double f) {
    final r = story.route;
    if (r.length < 2) return f;
    final all = r.last.at.difference(r.first.at).inMilliseconds;
    if (all <= 0) return f;
    // Even steps along the route: look the time up by distance.
    final cum = _cum ??= () {
      final out = <double>[0];
      for (var i = 1; i < r.length; i++) {
        out.add(
          out.last +
              (story.geo.frame.at(r[i].lat, r[i].lng) -
                      story.geo.frame.at(r[i - 1].lat, r[i - 1].lng))
                  .distance,
        );
      }
      return out;
    }();
    final d = cum.last * f;
    var lo = 0, hi = cum.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (cum[mid] < d) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return r[lo].at.difference(r.first.at).inMilliseconds / all;
  }

  List<double>? _cum;

  void _stat(
    Canvas canvas,
    double x,
    double y,
    String label,
    String value,
    double alpha,
  ) {
    _text(
      canvas,
      value,
      Offset(x, y),
      size: 48,
      weight: FontWeight.w800,
      alpha: alpha,
      ltr: true,
      maxW: 260,
    );
    _text(
      canvas,
      label,
      Offset(x, y + 48),
      size: 24,
      alpha: alpha * 0.9,
      maxW: 230,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset center, {
    required double size,
    FontWeight weight = FontWeight.w600,
    double alpha = 1,
    Color color = Colors.white,
    bool ltr = false,
    bool pill = false,
    double maxW = 640,
    int maxLines = 2,
  }) {
    if (alpha <= 0.01) return;
    // Arabic reads right to left; everything here is centred.
    final rtl = !ltr && RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: latinFont,
          fontFamilyFallback: scriptFallbacks,
          fontSize: size,
          fontWeight: weight,
          color: color.withValues(alpha: alpha),
          fontFeatures: const [FontFeature.tabularFigures()],
          shadows: pill
              ? null
              : [
                  Shadow(
                    color: Color.fromRGBO(3, 24, 48, 0.7 * alpha),
                    blurRadius: 14,
                  ),
                  Shadow(
                    color: Color.fromRGBO(3, 24, 48, 0.45 * alpha),
                    blurRadius: 3,
                  ),
                ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxW);
    final r = Rect.fromCenter(center: center, width: p.width, height: p.height);
    if (pill) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          r.inflate(14).inflateX(14),
          const Radius.circular(40),
        ),
        Paint()..color = Color.fromRGBO(3, 24, 48, 0.8 * alpha),
      );
    }
    p.paint(canvas, r.topLeft);
    p.dispose();
  }
}

extension on Rect {
  Rect inflateX(double d) => Rect.fromLTRB(left - d, top, right + d, bottom);
}
