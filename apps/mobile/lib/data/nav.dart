import 'dart:math' as math;

/// One live position from the phone's GPS while the map is open, with the
/// movement the GPS reports. Used on the device only; never sent anywhere
/// unless the angler shares it themselves.
class NavFix {
  const NavFix({
    required this.lat,
    required this.lng,
    required this.at,
    this.accuracyM,
    this.speedMs,
    this.courseDeg,
    this.altitudeM,
  });

  final double lat;
  final double lng;
  final DateTime at;

  /// Horizontal accuracy in metres, if known.
  final double? accuracyM;

  /// Speed over ground in metres per second, if known.
  final double? speedMs;

  /// Course over ground, degrees clockwise from true north, if known. GPS
  /// only knows this while moving.
  final double? courseDeg;
  final double? altitudeM;

  double? get speedKnots => speedMs == null ? null : speedMs! * msToKnots;
}

/// Metres per second to knots.
const msToKnots = 1.943844;

/// Metres in one nautical mile.
const metresPerNm = 1852.0;

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// Great-circle distance in metres.
double distanceM(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371008.8;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

/// Initial bearing from the first point to the second, degrees clockwise
/// from true north (0 to 360).
double bearingDeg(double lat1, double lng1, double lat2, double lng2) {
  final p1 = _rad(lat1);
  final p2 = _rad(lat2);
  final dl = _rad(lng2 - lng1);
  final y = math.sin(dl) * math.cos(p2);
  final x =
      math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
  return (_deg(math.atan2(y, x)) + 360) % 360;
}

/// Compass point for a bearing (N, NNE, NE, … in English; used inside
/// numbers so it stays the same in every language, as on charts).
String compassPoint(double deg) {
  const points = [
    'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', //
    'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW',
  ];
  return points[((deg % 360) / 22.5).round() % 16];
}

/// Latitude or longitude as degrees and decimal minutes, the way marine
/// radios and chart plotters read them: `25° 04.512′ N`.
String formatDm(double value, {required bool isLat}) {
  final hemi = isLat ? (value >= 0 ? 'N' : 'S') : (value >= 0 ? 'E' : 'W');
  final abs = value.abs();
  var deg = abs.floor();
  var min = (abs - deg) * 60;
  // 59.9996 rounds to 60.000: carry into the degree.
  if (double.parse(min.toStringAsFixed(3)) >= 60) {
    deg += 1;
    min = 0;
  }
  final degText = isLat
      ? deg.toString().padLeft(2, '0')
      : deg.toString().padLeft(3, '0');
  final minText = min.toStringAsFixed(3).padLeft(6, '0');
  return '$degText° $minText′ $hemi';
}

/// Both coordinates as decimal degrees, the form map links and apps take.
String formatDecimal(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

/// A link that opens the position in any phone's maps app or browser.
Uri mapLink(double lat, double lng) => Uri.parse(
  'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}',
);

/// One recorded point, for GPX export.
typedef TrackPointData = ({
  DateTime at,
  double lat,
  double lng,
  double? speedMs,
});

/// A GPX 1.1 document for one track, readable by chart plotters, Navionics,
/// Google Earth and most fishing apps.
String buildGpx({
  required String name,
  required List<TrackPointData> points,
  List<({String name, double lat, double lng})> waypoints = const [],
}) {
  String esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
  final b = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<gpx version="1.1" creator="Koooi" '
      'xmlns="http://www.topografix.com/GPX/1/1">',
    );
  for (final w in waypoints) {
    b.writeln(
      '  <wpt lat="${w.lat.toStringAsFixed(7)}" '
      'lon="${w.lng.toStringAsFixed(7)}"><name>${esc(w.name)}</name></wpt>',
    );
  }
  b
    ..writeln('  <trk><name>${esc(name)}</name><trkseg>')
    ..writeAll([
      for (final p in points)
        '    <trkpt lat="${p.lat.toStringAsFixed(7)}" '
            'lon="${p.lng.toStringAsFixed(7)}">'
            '<time>${p.at.toUtc().toIso8601String()}</time></trkpt>\n',
    ])
    ..writeln('  </trkseg></trk>')
    ..writeln('</gpx>');
  return b.toString();
}

/// Total length of a path in metres.
double pathLengthM(List<({double lat, double lng})> pts) {
  var total = 0.0;
  for (var i = 1; i < pts.length; i++) {
    total += distanceM(pts[i - 1].lat, pts[i - 1].lng, pts[i].lat, pts[i].lng);
  }
  return total;
}

/// An emergency number to call from a phone.
class EmergencyNumber {
  const EmergencyNumber(this.number, this.labelKey);
  final String number;

  /// Which label to show: police, coastGuard, emergency, nationalGuard.
  final String labelKey;
}

/// Emergency numbers by country (ISO code), with a rough box to pick the
/// country from the phone's position. Region-scoped data; add countries
/// here. Sources: u.ae "In case of a marine accident"; Indian Coast Guard
/// maritime SAR leaflet (1554); India's 112 emergency service.
class EmergencyRegion {
  const EmergencyRegion({
    required this.country,
    required this.south,
    required this.west,
    required this.north,
    required this.east,
    required this.numbers,
  });
  final String country;
  final double south;
  final double west;
  final double north;
  final double east;
  final List<EmergencyNumber> numbers;

  bool contains(double lat, double lng) =>
      lat >= south && lat <= north && lng >= west && lng <= east;
}

const emergencyRegions = [
  EmergencyRegion(
    country: 'AE',
    south: 22.5,
    west: 51.6,
    north: 26.9,
    east: 56.9,
    numbers: [
      EmergencyNumber('999', 'police'),
      EmergencyNumber('996', 'nationalGuard'),
    ],
  ),
  EmergencyRegion(
    country: 'IN',
    south: 6.0,
    west: 66.0,
    north: 36.0,
    east: 98.0,
    numbers: [
      EmergencyNumber('1554', 'coastGuard'),
      EmergencyNumber('112', 'emergency'),
    ],
  ),
];

/// ISO code of the country at a position, from the same rough boxes; null
/// outside them.
String? countryAt(double lat, double lng) {
  for (final r in emergencyRegions) {
    if (r.contains(lat, lng)) return r.country;
  }
  return null;
}

/// Numbers for where the phone is; the GSM emergency number 112 elsewhere.
List<EmergencyNumber> emergencyNumbersAt(double? lat, double? lng) {
  if (lat != null && lng != null) {
    for (final r in emergencyRegions) {
      if (r.contains(lat, lng)) return r.numbers;
    }
  }
  return const [EmergencyNumber('112', 'emergency')];
}
