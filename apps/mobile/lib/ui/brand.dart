import 'dart:math' as math;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../app/palette.dart';
import '../design/tokens.g.dart';

/// Shared building blocks for the Koooi look (polish pass, 8 Dec 2026):
/// gradient hero header with a wave, white cards with icon tiles, grouped
/// lists and illustrated empty states. Everything uses directional
/// padding so Arabic mirrors; colours come from the active palette so the
/// four colour themes keep working.

/// Hero gradient: the theme's blue into its aqua.
LinearGradient heroGradient(KoooiPalette p) => LinearGradient(
  begin: AlignmentDirectional.topStart,
  end: AlignmentDirectional.bottomEnd,
  colors: [p.blue700, Color.lerp(p.blue700, p.blue500, 0.45)!, p.aqua700],
  stops: const [0, 0.55, 1],
);

/// Soft card shadow used where a Card widget does not fit.
const softShadow = [
  BoxShadow(color: Color(0x0F0F1B33), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x140F1B33), blurRadius: 24, offset: Offset(0, 8)),
];

/// Koooi wordmark: yellow hook tile and the name.
class KoooiLogo extends StatelessWidget {
  const KoooiLogo({super.key, this.size = 30, this.color = Colors.white});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: context.palette.accent,
          borderRadius: BorderRadius.circular(size / 3),
        ),
        child: Icon(
          Icons.phishing_rounded,
          size: size * 0.66,
          color: KoooiTokens.colorNeutral900,
        ),
      ),
      SizedBox(width: size / 3.5),
      Text(
        'Koooi',
        // The brand name is the same in every language.
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: color,
          fontSize: size * 0.68,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    ],
  );
}

/// Round, translucent icon button for use on the hero gradient.
class HeroIconButton extends StatelessWidget {
  const HeroIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onPressed,
        radius: 26,
        child: SizedBox(
          width: KoooiTokens.touchTargetMin,
          height: KoooiTokens.touchTargetMin,
          child: Center(
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Back button for the hero header; the arrow flips in Arabic.
class HeroBackButton extends StatelessWidget {
  const HeroBackButton({super.key});

  @override
  Widget build(BuildContext context) => HeroIconButton(
    icon: Icons.arrow_back_rounded,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}

/// Gentle wave along the bottom of the hero.
class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.14);
    final h = size.height;
    final w = size.width;
    final path = Path()..moveTo(0, h * 0.55);
    const waves = 4;
    for (var i = 0; i < waves; i++) {
      final x0 = w * i / waves;
      final x1 = w * (i + 0.5) / waves;
      final x2 = w * (i + 1) / waves;
      path
        ..quadraticBezierTo((x0 + x1) / 2, 0, x1, h * 0.55)
        ..quadraticBezierTo((x1 + x2) / 2, h * 1.1, x2, h * 0.55);
    }
    path
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gradient header with a top bar ([leading], [title], [actions]) and
/// optional [child] content below it. Leaves [overlap] pixels at the bottom
/// for the first card to sit over.
class KoooiHero extends StatelessWidget {
  const KoooiHero({
    super.key,
    this.leading,
    this.title,
    this.actions = const [],
    this.child,
    this.overlap = 44,
  });
  final Widget? leading;
  final Widget? title;
  final List<Widget> actions;
  final Widget? child;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: BoxDecoration(gradient: heroGradient(context.palette)),
      child: Stack(
        children: [
          const PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            height: 40,
            child: CustomPaint(painter: _WavePainter()),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: top + KoooiTokens.space1,
              start: KoooiTokens.space3,
              end: KoooiTokens.space3,
              bottom: overlap + KoooiTokens.space4,
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 56,
                      child: Row(
                        children: [
                          ?leading,
                          if (leading != null && title != null)
                            const SizedBox(width: KoooiTokens.space2),
                          if (title != null)
                            Expanded(
                              child: DefaultTextStyle.merge(
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                child: title!,
                              ),
                            )
                          else
                            const Spacer(),
                          ...actions,
                        ],
                      ),
                    ),
                    if (child != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: KoooiTokens.space2,
                        ),
                        child: child!,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen with a [hero] header whose content cards overlap its bottom
/// edge. [children] are laid out in a scrolling column.
class KoooiHeroScaffold extends StatelessWidget {
  const KoooiHeroScaffold({
    super.key,
    required this.hero,
    required this.children,
    this.overlap = 44,
    this.floatingActionButton,
    this.bottomPadding = KoooiTokens.space8,
    this.onRefresh,
  });
  final Widget hero;

  /// Pull down to refresh, when set.
  final Future<void> Function()? onRefresh;
  final List<Widget> children;
  final double overlap;
  final Widget? floatingActionButton;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // White status bar icons on the blue header; a blue strip stays behind
    // them when the content scrolls up, so they stay readable.
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          if (onRefresh == null)
            _scroll()
          else
            RefreshIndicator(onRefresh: onRefresh!, child: _scroll()),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            height: MediaQuery.paddingOf(context).top,
            child: ColoredBox(
              key: const Key('statusBarScrim'),
              color: context.palette.blue700,
            ),
          ),
        ],
      ),
    ),
  );

  // One column, so the cards paint above the hero they overlap.
  Widget _scroll() => SingleChildScrollView(
    physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hero,
        Transform.translate(
          offset: Offset(0, -overlap),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: KoooiTokens.space4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(height: KoooiTokens.space3),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: math.max(0, bottomPadding - overlap)),
      ],
    ),
  );
}

/// Rounded square holding an icon on a light tint.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.size = 40,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: color, size: size * 0.56),
  );
}

/// Tints for icon tiles, so screens pick a role rather than raw colours.
enum TileTone { blue, aqua, sun, leaf, coral, slate }

extension TileToneColors on TileTone {
  (Color fg, Color bg) colors(BuildContext context) {
    final p = context.palette;
    return switch (this) {
      TileTone.blue => (p.blue700, p.blue100),
      TileTone.aqua => (p.aqua700, p.aqua100),
      TileTone.sun => (KoooiTokens.warning, KoooiTokens.colorSun100),
      TileTone.leaf => (KoooiTokens.success, KoooiTokens.colorLeaf100),
      TileTone.coral => (KoooiTokens.danger, KoooiTokens.colorCoral100),
      TileTone.slate => (KoooiTokens.textMuted, KoooiTokens.colorNeutral100),
    };
  }
}

/// Icon tile in one of the [TileTone] tints.
class ToneTile extends StatelessWidget {
  const ToneTile(this.icon, this.tone, {super.key, this.size = 40});
  final IconData icon;
  final TileTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = tone.colors(context);
    return IconTile(icon: icon, color: fg, background: bg, size: size);
  }
}

/// Card with an icon tile, a title and an optional trailing widget above
/// its [child].
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.child,
    this.trailing,
  });
  final IconData icon;
  final TileTone tone;
  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneTile(icon, tone, size: 36),
              const SizedBox(width: KoooiTokens.space3),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          child,
        ],
      ),
    ),
  );
}

/// Small heading above a group of rows.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: KoooiTokens.space2,
      top: KoooiTokens.space2,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: KoooiTokens.textMuted, letterSpacing: 0.4),
    ),
  );
}

/// Rows inside one white rounded card, separated by hairlines.
class GroupedList extends StatelessWidget {
  const GroupedList({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              indent: 68,
              color: KoooiTokens.colorNeutral100,
            ),
          children[i],
        ],
      ],
    ),
  );
}

/// One row of a [GroupedList]: tile, title, optional subtitle and a
/// chevron (flipped in Arabic) when it opens something.
class GroupedTile extends StatelessWidget {
  const GroupedTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });
  final IconData icon;
  final TileTone tone;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: KoooiTokens.space4,
            vertical: KoooiTokens.space3,
          ),
          child: Row(
            children: [
              ToneTile(icon, tone, size: 36),
              const SizedBox(width: KoooiTokens.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.titleSmall?.copyWith(
                        color: destructive ? KoooiTokens.danger : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.bodySmall?.copyWith(
                          color: KoooiTokens.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null && !destructive)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: KoooiTokens.border,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Illustrated empty state: picture, title, one line and an action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.picture = const EmptyPicture(),
    this.bodyColor,
    this.compact = false,
  });
  final String title;
  final String? body;
  final Widget? action;
  final Widget picture;

  /// Body text colour; defaults to the muted brand grey (light screens).
  final Color? bodyColor;

  /// Less vertical padding, for denser screens.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: compact ? KoooiTokens.space5 : KoooiTokens.space6,
          vertical: compact ? KoooiTokens.space5 : KoooiTokens.space8,
        ),
        child: Column(
          children: [
            picture,
            SizedBox(height: compact ? KoooiTokens.space3 : KoooiTokens.space4),
            Text(title, style: theme.titleLarge, textAlign: TextAlign.center),
            if (body != null) ...[
              const SizedBox(height: KoooiTokens.space2),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: theme.bodyMedium?.copyWith(
                  color: bodyColor ?? KoooiTokens.textMuted,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: KoooiTokens.space5),
              SizedBox(width: double.infinity, child: action),
            ],
          ],
        ),
      ),
    );
  }
}

/// Gradient background for plain app bars, so every screen header
/// matches the hero (use as `AppBar(flexibleSpace: const HeroGradient())`).
class HeroGradient extends StatelessWidget {
  const HeroGradient({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: heroGradient(context.palette)),
    ),
  );
}

/// Default empty-state picture: a diary page with a fish over water.
class EmptyPicture extends StatelessWidget {
  const EmptyPicture({super.key, this.size = 160});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size * 0.7,
      child: CustomPaint(painter: _EmptyPainter(context.palette)),
    ),
  );
}

class _EmptyPainter extends CustomPainter {
  _EmptyPainter(this.p);
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 200;
    final c = Offset(100 * u, 70 * u);
    final r = 62 * u;
    canvas.drawCircle(c, r, Paint()..color = p.blue50);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final water = Path()..moveTo(30 * u, 92 * u);
    for (var x = 30.0; x < 206; x += 44) {
      water
        ..quadraticBezierTo((x + 11) * u, 80 * u, (x + 22) * u, 92 * u)
        ..quadraticBezierTo((x + 33) * u, 104 * u, (x + 44) * u, 92 * u);
    }
    water
      ..lineTo(206 * u, 140 * u)
      ..lineTo(30 * u, 140 * u)
      ..close();
    canvas.drawPath(water, Paint()..color = p.aqua100);
    canvas.restore();
    final page = RRect.fromRectAndRadius(
      Rect.fromLTWH(70 * u, 34 * u, 62 * u, 74 * u),
      Radius.circular(10 * u),
    );
    canvas.drawRRect(page, Paint()..color = Colors.white);
    canvas.drawRRect(
      page,
      Paint()
        ..color = KoooiTokens.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * u,
    );
    final line = Paint()..color = p.blue100;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(80 * u, 48 * u, 40 * u, 5 * u),
        Radius.circular(2.5 * u),
      ),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(80 * u, 60 * u, 30 * u, 5 * u),
        Radius.circular(2.5 * u),
      ),
      line,
    );
    paintFish(canvas, Offset(84 * u, 74 * u), 15 * u, p.accent, p.blue900);
  }

  @override
  bool shouldRepaint(covariant _EmptyPainter old) => old.p != p;
}

/// Simple flat fish facing left, [r] is the body half-length.
void paintFish(Canvas canvas, Offset at, double r, Color body, Color eye) {
  final paint = Paint()..color = body;
  final centre = at + Offset(r, r * 0.6);
  canvas.drawOval(
    Rect.fromCenter(center: centre, width: r * 2, height: r * 1.1),
    paint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(centre.dx + r * 0.9, centre.dy)
      ..lineTo(centre.dx + r * 1.6, centre.dy - r * 0.48)
      ..lineTo(centre.dx + r * 1.6, centre.dy + r * 0.48)
      ..close(),
    paint,
  );
  canvas.drawCircle(
    centre + Offset(-r * 0.5, -r * 0.12),
    r * 0.12,
    Paint()..color = eye,
  );
}

/// Welcome scene: sun, boat, line and fish over layered waves.
class WelcomeScene extends StatelessWidget {
  const WelcomeScene({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 340 / 230,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KoooiTokens.radiusX2xl),
        child: CustomPaint(painter: _WelcomePainter(context.palette)),
      ),
    ),
  );
}

class _WelcomePainter extends CustomPainter {
  _WelcomePainter(this.p);
  final KoooiPalette p;

  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 340;
    canvas.drawRect(
      Offset.zero & s,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    final sun = Offset(250 * u, 66 * u);
    canvas.drawCircle(
      sun,
      54 * u,
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );
    canvas.drawCircle(sun, 36 * u, Paint()..color = p.accent);
    Path wave(double y, double amp) {
      final path = Path()..moveTo(0, y * u);
      for (var x = 0.0; x < 360; x += 90) {
        path
          ..quadraticBezierTo((x + 22) * u, (y - amp) * u, (x + 45) * u, y * u)
          ..quadraticBezierTo((x + 67) * u, (y + amp) * u, (x + 90) * u, y * u);
      }
      return path
        ..lineTo(360 * u, s.height)
        ..lineTo(0, s.height)
        ..close();
    }

    canvas.drawPath(
      wave(146, 14),
      Paint()..color = p.aqua500.withValues(alpha: 0.35),
    );
    // Boat with a sail.
    final white = Paint()..color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(58 * u, 144 * u)
        ..lineTo(148 * u, 144 * u)
        ..lineTo(138 * u, 158 * u)
        ..lineTo(70 * u, 158 * u)
        ..close(),
      white,
    );
    canvas.drawRect(Rect.fromLTWH(102 * u, 106 * u, 3 * u, 38 * u), white);
    canvas.drawPath(
      Path()
        ..moveTo(105 * u, 106 * u)
        ..lineTo(105 * u, 136 * u)
        ..lineTo(130 * u, 136 * u)
        ..close(),
      Paint()..color = KoooiTokens.colorSun200,
    );
    canvas.drawPath(
      wave(170, 14),
      Paint()..color = p.blue500.withValues(alpha: 0.6),
    );
    // Fishing line from the boat to a fish under the water.
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u;
    canvas.drawPath(
      Path()
        ..moveTo(138 * u, 146 * u)
        ..quadraticBezierTo(198 * u, 60 * u, 268 * u, 118 * u),
      linePaint,
    );
    for (var y = 120.0; y < 196; y += 8) {
      canvas.drawLine(
        Offset(268 * u, y * u),
        Offset(268 * u, (y + 4) * u),
        linePaint..strokeWidth = 1.5 * u,
      );
    }
    paintFish(canvas, Offset(236 * u, 196 * u), 26 * u, p.accent, p.blue900);
    paintFish(
      canvas,
      Offset(40 * u, 208 * u),
      14 * u,
      p.aqua100.withValues(alpha: 0.8),
      p.blue700,
    );
  }

  @override
  bool shouldRepaint(covariant _WelcomePainter old) => old.p != p;
}
