import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;

import '../design/tokens.g.dart';
import 'map_tiles.dart';

/// The land and coast under the trip video, drawn from the same open map
/// tiles as the app's map (OpenFreeMap, OpenStreetMap data). Only shapes are
/// drawn, never place names.

/// Local flat coordinates in metres around a centre: x east, y north.
class GroundFrame {
  GroundFrame(this.lat, this.lng)
    : _mPerWorld = 40075016.686 * math.cos(lat * math.pi / 180),
      _cx = worldX(lng),
      _cy = worldY(lat);

  final double lat;
  final double lng;
  final double _mPerWorld;
  final double _cx;
  final double _cy;

  /// Web Mercator position, 0 to 1 across the world.
  static double worldX(double lng) => (lng + 180) / 360;
  static double worldY(double lat) {
    final r = lat.clamp(-85.0511, 85.0511) * math.pi / 180;
    return (1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2;
  }

  ui.Offset at(double lat, double lng) => fromWorld(worldX(lng), worldY(lat));

  ui.Offset fromWorld(double wx, double wy) =>
      ui.Offset((wx - _cx) * _mPerWorld, (_cy - wy) * _mPerWorld);

  /// The corner latitudes and longitudes of a square [half] metres each way.
  ({double south, double west, double north, double east}) square(double half) {
    final d = half / _mPerWorld;
    double lat(double wy) {
      final n = math.pi * (1 - 2 * wy);
      return math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi;
    }

    return (
      south: lat(_cy + d),
      west: (_cx - d) * 360 - 180,
      north: lat(_cy - d),
      east: (_cx + d) * 360 - 180,
    );
  }
}

/// One drawn square of ground, [half] metres each way from the centre. The
/// sea is transparent.
class GroundLayer {
  GroundLayer(this.image, this.half);
  final ui.Image image;
  final double half;
  void dispose() => image.dispose();
}

enum MapShape { water, green, sand, road }

/// Shapes of one tile, in tile units (0 to 1 across the tile).
typedef TileShapes = Map<MapShape, ui.Path>;

/// Loads the tiles a video needs and draws them into [GroundLayer]s.
abstract class RecapGroundLoader {
  /// Far then near layers. Throws when the map can't be reached.
  Future<List<GroundLayer>> load(GroundFrame frame, double routeHalf);
}

class OpenFreeMapGroundLoader implements RecapGroundLoader {
  OpenFreeMapGroundLoader(this.store, this.client);
  final OfflineTileStore store;
  final http.Client client;

  /// Enough for a sharp coast without a long download.
  static const maxTilesPerLayer = 48;
  static const _px = 2560;

  @override
  Future<List<GroundLayer>> load(GroundFrame frame, double routeHalf) async {
    final template = await store.tileTemplate(client);
    if (template == null) throw Exception('map not reachable');
    // Far enough out that the coast on the horizon is there too.
    final far = await _layer(frame, math.max(routeHalf * 6, 60000), template);
    final near = await _layer(frame, routeHalf * 1.5 + 1000, template);
    return [far, near];
  }

  Future<GroundLayer> _layer(
    GroundFrame frame,
    double half,
    String template,
  ) async {
    final a = frame.square(half);
    var zoom = 4;
    for (var z = 4; z <= 13; z++) {
      final n = countTiles(
        south: a.south,
        west: a.west,
        north: a.north,
        east: a.east,
        minZoom: z,
        maxZoom: z,
      );
      if (n > maxTilesPerLayer) break;
      zoom = z;
    }
    final keys = tilesInArea(
      south: a.south,
      west: a.west,
      north: a.north,
      east: a.east,
      minZoom: zoom,
      maxZoom: zoom,
    ).toList();
    final tiles = <(int, int), TileShapes>{};
    var next = 0;
    // OpenFreeMap asks for at most 4 requests at a time.
    Future<void> worker() async {
      while (next < keys.length) {
        final k = keys[next++];
        final res = await client
            .get(
              Uri.parse(
                template
                    .replaceAll('{z}', '${k.z}')
                    .replaceAll('{x}', '${k.x}')
                    .replaceAll('{y}', '${k.y}'),
              ),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          tiles[(k.x, k.y)] = readTileShapes(res.bodyBytes);
        } else if (res.statusCode != 204 && res.statusCode != 404) {
          throw http.ClientException('map tile ${res.statusCode}');
        }
      }
    }

    await Future.wait([for (var i = 0; i < 4; i++) worker()]);
    return drawGround(frame, half, zoom, tiles, px: _px);
  }
}

/// Land seen from above: sand, green areas and main roads, with a pale
/// shallow-water edge along the coast.
Future<GroundLayer> drawGround(
  GroundFrame frame,
  double half,
  int zoom,
  Map<(int, int), TileShapes> tiles, {
  int px = 2560,
}) async {
  final size = px.toDouble();
  final scale = size / (2 * half);
  final n = 1 << zoom;
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  final bounds = ui.Rect.fromLTWH(0, 0, size, size);
  c.saveLayer(bounds, ui.Paint());
  for (final MapEntry(key: (x, y), value: shapes) in tiles.entries) {
    final tl = frame.fromWorld(x / n, y / n);
    final br = frame.fromWorld((x + 1) / n, (y + 1) / n);
    // Whole pixels, so there are no hairline gaps between tiles.
    final r = ui.Rect.fromLTRB(
      ((tl.dx + half) * scale).roundToDouble(),
      ((half - tl.dy) * scale).roundToDouble(),
      ((br.dx + half) * scale).roundToDouble(),
      ((half - br.dy) * scale).roundToDouble(),
    );
    if (!r.overlaps(bounds) || r.isEmpty) continue;
    c.save();
    c.clipRect(r, doAntiAlias: false);
    c.drawRect(r, ui.Paint()..color = const ui.Color(0xFFE6D8B5));
    c.translate(r.left, r.top);
    c.scale(r.width, r.height);
    void fill(MapShape s, ui.Paint p) {
      final path = shapes[s];
      if (path != null) c.drawPath(path, p);
    }

    fill(MapShape.sand, ui.Paint()..color = const ui.Color(0xFFF1E3BE));
    fill(MapShape.green, ui.Paint()..color = const ui.Color(0xFF9DBE86));
    fill(
      MapShape.road,
      ui.Paint()
        ..color = const ui.Color(0xFFFFFFFF)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2.2 / r.width,
    );
    fill(MapShape.water, ui.Paint()..blendMode = ui.BlendMode.clear);
    c.restore();
  }
  c.restore();
  final pic = rec.endRecording();
  final land = await pic.toImage(px, px);
  pic.dispose();

  final rec2 = ui.PictureRecorder();
  final c2 = ui.Canvas(rec2);
  // Shallow water glows along the coast, wider first.
  for (final (blur, alpha) in const [(26.0, 0.55), (8.0, 0.75)]) {
    c2.drawImage(
      land,
      ui.Offset.zero,
      ui.Paint()
        ..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur)
        ..colorFilter = ui.ColorFilter.mode(
          KoooiTokens.colorAqua500.withValues(alpha: alpha),
          ui.BlendMode.srcIn,
        ),
    );
  }
  c2.drawImage(land, ui.Offset.zero, ui.Paint());
  final pic2 = rec2.endRecording();
  final img = await pic2.toImage(px, px);
  pic2.dispose();
  land.dispose();
  return GroundLayer(img, half);
}

/// Reads the shapes the video draws out of a Mapbox Vector Tile (the open
/// format OpenFreeMap serves).
TileShapes readTileShapes(Uint8List bytes) {
  final out = <MapShape, ui.Path>{};
  final tile = _Pb(bytes);
  while (tile.next()) {
    if (tile.field == 3) {
      _readLayer(tile.bytes(), out);
    } else {
      tile.skip();
    }
  }
  return out;
}

void _readLayer(Uint8List bytes, TileShapes out) {
  var name = '';
  var extent = 4096;
  final keys = <String>[];
  final values = <String?>[];
  final features = <Uint8List>[];
  final pb = _Pb(bytes);
  while (pb.next()) {
    switch (pb.field) {
      case 1:
        name = utf8.decode(pb.bytes());
      case 2:
        features.add(pb.bytes());
      case 3:
        keys.add(utf8.decode(pb.bytes()));
      case 4:
        final v = _Pb(pb.bytes());
        String? text;
        while (v.next()) {
          if (v.field == 1) {
            text = utf8.decode(v.bytes());
          } else {
            v.skip();
          }
        }
        values.add(text);
      case 5:
        extent = pb.varint();
      default:
        pb.skip();
    }
  }
  if (name != 'water' && name != 'landcover' && name != 'transportation') {
    return;
  }
  for (final f in features) {
    var type = 0;
    List<int> tags = const [], geometry = const [];
    final p = _Pb(f);
    while (p.next()) {
      switch (p.field) {
        case 2:
          tags = p.packed();
        case 3:
          type = p.varint();
        case 4:
          geometry = p.packed();
        default:
          p.skip();
      }
    }
    String? tag(String key) {
      for (var i = 0; i + 1 < tags.length; i += 2) {
        if (keys[tags[i]] == key) return values[tags[i + 1]];
      }
      return null;
    }

    final kind = tag('class');
    final shape = switch (name) {
      'water' => type == 3 ? MapShape.water : null,
      'landcover' when type == 3 => switch (kind) {
        'wood' || 'grass' || 'farmland' || 'wetland' => MapShape.green,
        'sand' => MapShape.sand,
        _ => null,
      },
      'transportation' when type == 2 => switch (kind) {
        'motorway' || 'trunk' || 'primary' => MapShape.road,
        _ => null,
      },
      _ => null,
    };
    if (shape == null) continue;
    _addGeometry(
      out.putIfAbsent(shape, ui.Path.new),
      geometry,
      extent.toDouble(),
    );
  }
}

void _addGeometry(ui.Path path, List<int> g, double extent) {
  var x = 0, y = 0, i = 0;
  int zigzag(int v) => (v >> 1) ^ -(v & 1);
  while (i < g.length) {
    final command = g[i] & 7;
    final count = g[i] >> 3;
    i++;
    if (command == 7) {
      path.close();
      continue;
    }
    for (var k = 0; k < count && i + 1 < g.length; k++) {
      x += zigzag(g[i++]);
      y += zigzag(g[i++]);
      if (command == 1) {
        path.moveTo(x / extent, y / extent);
      } else {
        path.lineTo(x / extent, y / extent);
      }
    }
  }
}

/// Just enough protobuf to read a vector tile.
class _Pb {
  _Pb(this._b);
  final Uint8List _b;
  var _i = 0;
  var field = 0;
  var _wire = 0;

  bool next() {
    if (_i >= _b.length) return false;
    final tag = varint();
    field = tag >> 3;
    _wire = tag & 7;
    return true;
  }

  int varint() {
    var v = 0, shift = 0;
    while (true) {
      final b = _b[_i++];
      v |= (b & 0x7f) << shift;
      if (b < 0x80) return v;
      shift += 7;
    }
  }

  Uint8List bytes() {
    final n = varint();
    return Uint8List.sublistView(_b, _i, _i += n);
  }

  List<int> packed() {
    final p = _Pb(bytes());
    final out = <int>[];
    while (p._i < p._b.length) {
      out.add(p.varint());
    }
    return out;
  }

  void skip() {
    switch (_wire) {
      case 0:
        varint();
      case 1:
        _i += 8;
      case 2:
        final n = varint();
        _i += n;
      case 5:
        _i += 4;
      default:
        throw const FormatException('bad map tile');
    }
  }
}
