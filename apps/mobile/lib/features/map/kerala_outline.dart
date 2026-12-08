import 'package:material_ui/material_ui.dart';

import '../../design/tokens.g.dart';

/// Rough outline of Kerala for the prototype map only (not survey data).
/// Phase 3 replaces this with real map tiles (doc 06).
const keralaOutline = <(double, double)>[
  (12.80, 74.86),
  (12.45, 74.98),
  (12.10, 75.15),
  (11.85, 75.35),
  (11.50, 75.62),
  (11.25, 75.77),
  (10.95, 75.88),
  (10.60, 76.00),
  (10.30, 76.13),
  (10.00, 76.22),
  (9.70, 76.29),
  (9.40, 76.36),
  (9.10, 76.44),
  (8.85, 76.58),
  (8.60, 76.80),
  (8.35, 77.00),
  (8.18, 77.18),
  (8.45, 77.28),
  (8.80, 77.20),
  (9.30, 77.25),
  (9.65, 77.20),
  (10.00, 77.25),
  (10.30, 77.20),
  (10.60, 76.85),
  (10.80, 76.80),
  (11.20, 76.80),
  (11.50, 76.40),
  (11.75, 76.05),
  (12.00, 75.90),
  (12.30, 75.60),
  (12.80, 75.20),
];

/// Bounds of the prototype map (lat south..north, lng west..east).
const mapSouth = 8.0, mapNorth = 13.0, mapWest = 74.6, mapEast = 77.6;

/// Projects lat/lng to a point in a box of [size] (equirectangular).
Offset project(double lat, double lng, Size size) => Offset(
  (lng - mapWest) / (mapEast - mapWest) * size.width,
  (mapNorth - lat) / (mapNorth - mapSouth) * size.height,
);

/// Width / height of the map so that degrees look roughly square at 10° N.
const mapAspect = (mapEast - mapWest) * 0.985 / (mapNorth - mapSouth);

class KeralaPainter extends CustomPainter {
  const KeralaPainter({required this.water, required this.coast});

  final Color water;
  final Color coast;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = water);
    final land = Path();
    for (var i = 0; i < keralaOutline.length; i++) {
      final (lat, lng) = keralaOutline[i];
      final p = project(lat, lng, size);
      i == 0 ? land.moveTo(p.dx, p.dy) : land.lineTo(p.dx, p.dy);
    }
    land.close();
    canvas.drawPath(land, Paint()..color = KoooiTokens.colorLeaf100);
    canvas.drawPath(
      land,
      Paint()
        ..color = coast
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    // Vembanad and Ashtamudi backwaters, roughly.
    final lakes = Paint()..color = water;
    for (final (lat, lng, w, h) in const [
      (9.62, 76.38, 0.07, 0.45),
      (8.97, 76.58, 0.08, 0.10),
    ]) {
      final c = project(lat, lng, size);
      final r = project(lat - h / 2, lng + w / 2, size) - c;
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r.dx * 2, height: r.dy * 2),
        lakes,
      );
    }
  }

  @override
  bool shouldRepaint(covariant KeralaPainter oldDelegate) =>
      oldDelegate.water != water || oldDelegate.coast != coast;
}
