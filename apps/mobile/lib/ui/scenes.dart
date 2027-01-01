import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/palette.dart';
import '../design/tokens.g.dart';

/// "Living water" headers and tide pictures (design direction picked by the
/// owner, 31 Dec 2026). Pictures are decoration: every fact is also text.

/// Header with a painted [scene] behind a title bar and optional [child].
class SceneHeader extends StatelessWidget {
  const SceneHeader({
    super.key,
    required this.title,
    required this.scene,
    required this.sceneHeight,
    this.leading,
    this.actions = const [],
    this.child,
  });
  final String title;
  final CustomPainter scene;

  /// Room left for the picture under the words.
  final double sceneHeight;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: Colors.white),
      ),
      child: IconTheme.merge(
        data: const IconThemeData(color: Colors.white),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: ClipRect(
            child: CustomPaint(
              painter: scene,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  top: MediaQuery.paddingOf(context).top + KoooiTokens.space1,
                  start: KoooiTokens.space2,
                  end: KoooiTokens.space2,
                  bottom: sceneHeight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Row(
                        children: [
                          leading ?? const SizedBox(width: KoooiTokens.space2),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  title,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                            ),
                          ),
                          ...actions,
                        ],
                      ),
                    ),
                    if (child != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: KoooiTokens.space2,
                        ),
                        child: child,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sea with small boats and the sun, for Community.
class SeaScenePainter extends CustomPainter {
  const SeaScenePainter(this.p);
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = p.blue700)
      ..drawCircle(Offset(w * 0.8, h - 62), 22, Paint()..color = p.accent);
    _wave(canvas, size, h - 46, Color.lerp(p.blue700, p.blue500, 0.55)!);
    drawBoat(canvas, p, Offset(w * 0.16, h - 46), 1);
    drawBoat(canvas, p, Offset(w * 0.46, h - 40), 0.7);
    drawBoat(canvas, p, Offset(w * 0.64, h - 36), 0.55);
    _wave(canvas, size, h - 22, p.aqua700, shift: 0.5);
  }

  void _wave(
    Canvas canvas,
    Size size,
    double y,
    Color colour, {
    double shift = 0,
  }) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 6; x += 6) {
      path.lineTo(x, y + math.sin((x / 100 + shift) * 2 * math.pi) * 6);
    }
    canvas.drawPath(
      path
        ..lineTo(size.width, size.height)
        ..close(),
      Paint()..color = colour,
    );
  }

  @override
  bool shouldRepaint(SeaScenePainter old) => old.p.id != p.id;
}

/// A small boat 52 wide, its waterline at [at]; also the "now" marker on the
/// tide picture.
void drawBoat(Canvas canvas, KoooiPalette p, Offset at, double s) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s)
    ..drawPath(
      Path()..addPolygon(const [
        Offset(16, -13),
        Offset(16, -24),
        Offset(32, -24),
        Offset(39, -13),
      ], true),
      Paint()..color = p.blue100,
    )
    ..drawPath(
      Path()..addPolygon(const [
        Offset(0, -13),
        Offset(52, -13),
        Offset(43, 3),
        Offset(10, 3),
      ], true),
      Paint()..color = Colors.white,
    )
    ..drawPath(
      Path()..addPolygon(const [
        Offset(0, -13),
        Offset(52, -13),
        Offset(49, -8),
        Offset(3, -8),
      ], true),
      Paint()..color = KoooiTokens.colorCoral500,
    )
    ..restore();
}

/// Under water, for the diary: one fish per species caught, up to three.
class UnderwaterPainter extends CustomPainter {
  const UnderwaterPainter(this.p, {required this.fish});
  final KoooiPalette p;
  final int fish;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.aqua700, p.blue900],
        ).createShader(Offset.zero & size),
    );
    final ray = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (final x in const [0.05, 0.4, 0.78]) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(w * (x + 0.1), 0),
          Offset(w * (x + 0.22), 0),
          Offset(w * (x + 0.12), h),
          Offset(w * (x - 0.06), h),
        ], true),
        ray,
      );
    }
    final weed = Paint()
      ..color = p.aqua500.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    for (final (x, len) in [
      (0.05, 64.0),
      (0.09, 44.0),
      (0.91, 52.0),
      (0.95, 72.0),
    ]) {
      final path = Path()..moveTo(w * x, h);
      for (var y = 0.0; y <= len; y += 4) {
        path.lineTo(w * x + math.sin(y / 9) * 5, h - 8 - y);
      }
      canvas.drawPath(path, weed);
    }
    final sand = Path()
      ..moveTo(0, h - 14)
      ..quadraticBezierTo(w * 0.25, h - 34, w * 0.5, h - 16)
      ..quadraticBezierTo(w * 0.75, h - 2, w, h - 22)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      sand,
      Paint()..color = Color.lerp(p.blue900, Colors.black, 0.25)!,
    );
    final all = [
      (
        Offset(w * 0.14, h - 104),
        0.72,
        false,
        const Color(0xFF33597A),
        const Color(0xFFDCE7EE),
        true,
      ),
      (
        Offset(w * 0.60, h - 88),
        0.52,
        true,
        const Color(0xFF8A6248),
        const Color(0xFFF0E1CC),
        false,
      ),
      (
        Offset(w * 0.40, h - 52),
        0.42,
        false,
        const Color(0xFF7D8F62),
        const Color(0xFFF4F2DE),
        false,
      ),
    ];
    for (final f in all.take(fish.clamp(0, 3))) {
      _fish(canvas, f.$1, f.$2, f.$3, f.$4, f.$5, slim: f.$6);
    }
  }

  void _fish(
    Canvas canvas,
    Offset at,
    double s,
    bool flip,
    Color back,
    Color belly, {
    required bool slim,
  }) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(s);
    if (flip) {
      canvas
        ..translate(200, 0)
        ..scale(-1, 1);
    }
    final fin = Paint()..color = Color.lerp(back, Colors.black, 0.2)!;
    final Path body;
    if (slim) {
      body = Path()
        ..moveTo(8, 46)
        ..cubicTo(34, 26, 84, 24, 128, 34)
        ..cubicTo(146, 38, 160, 42, 170, 45)
        ..cubicTo(160, 49, 146, 54, 128, 58)
        ..cubicTo(84, 68, 34, 66, 8, 46);
      canvas
        ..drawPath(
          Path()
            ..moveTo(58, 30)
            ..cubicTo(66, 20, 78, 20, 92, 30)
            ..close(),
          fin,
        )
        ..drawPath(
          Path()
            ..moveTo(166, 45)
            ..lineTo(194, 16)
            ..cubicTo(184, 36, 184, 54, 194, 74)
            ..close(),
          fin,
        );
    } else {
      body = Path()
        ..moveTo(8, 48)
        ..cubicTo(22, 26, 58, 11, 96, 15)
        ..cubicTo(126, 18, 148, 32, 166, 39)
        ..lineTo(166, 55)
        ..cubicTo(148, 62, 126, 76, 96, 78)
        ..cubicTo(58, 80, 22, 70, 8, 48);
      canvas
        ..drawPath(
          Path()
            ..moveTo(58, 20)
            ..cubicTo(76, 3, 122, 6, 150, 34)
            ..close(),
          fin,
        )
        ..drawPath(
          Path()
            ..moveTo(158, 38)
            ..cubicTo(176, 26, 190, 26, 193, 32)
            ..quadraticBezierTo(188, 47, 193, 62)
            ..cubicTo(190, 67, 176, 68, 158, 56)
            ..close(),
          fin,
        );
    }
    const box = Rect.fromLTWH(0, 10, 200, 70);
    canvas
      ..drawPath(
        body,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [back, belly],
          ).createShader(box),
      )
      ..drawCircle(const Offset(32, 41), 5, Paint()..color = p.accent)
      ..drawCircle(
        const Offset(32, 41),
        2.8,
        Paint()..color = KoooiTokens.colorNeutral900,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(UnderwaterPainter old) =>
      old.p.id != p.id || old.fish != fish;
}

/// Small tide wave with a dot at the [state] the catch was logged with
/// (rising, falling, high or low), and its name underneath. It shows the
/// state only, not a measured height.
class TideGlyph extends StatelessWidget {
  const TideGlyph({super.key, required this.state, required this.label});
  final String state;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 76,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Directionality(
              // Time runs left to right, as on the tide chart.
              textDirection: TextDirection.ltr,
              child: CustomPaint(
                size: const Size(76, 36),
                painter: _GlyphPainter(state, p),
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: p.secondary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.state, this.p);
  final String state;
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double t) =>
        size.height * 0.45 + math.cos(t * 2 * math.pi) * size.height * 0.28;
    // One tide from low to low; the high is in the middle.
    final line = Path()..moveTo(0, y(0));
    for (var t = 0.0; t <= 1.0001; t += 0.04) {
      line.lineTo(size.width * t, y(t));
    }
    final water = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final t = switch (state) {
      'rising' => 0.25,
      'high' => 0.5,
      'falling' => 0.75,
      _ => 0.08,
    };
    final at = Offset(size.width * t, y(t));
    canvas
      ..drawPath(water, Paint()..color = p.aqua100)
      ..drawPath(
        line,
        Paint()
          ..color = p.secondary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(at, 6, Paint()..color = Colors.white)
      ..drawCircle(at, 4.5, Paint()..color = KoooiTokens.colorCoral500);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.state != state || old.p.id != p.id;
}
