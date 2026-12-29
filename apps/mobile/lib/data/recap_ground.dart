import 'dart:convert';
import 'dart:io';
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

/// The ground for one video, and the credit its sources ask for.
class RecapGround {
  const RecapGround(this.layers, this.attribution);
  final List<GroundLayer> layers;
  final String attribution;
}

/// Loads the tiles a video needs and draws them into [GroundLayer]s.
abstract class RecapGroundLoader {
  /// Widest layer first. Throws when the map can't be reached.
  Future<RecapGround> load(GroundFrame frame, double routeHalf);
}

/// Satellite pictures of the whole world without clouds: Sentinel-2
/// cloudless 2016 by EOX. The 2016 edition is CC BY 4.0, so it may be used in
/// videos people share as long as the credit is shown. Later editions are not
/// for commercial use: don't switch without a licence.
const _satelliteUrl =
    'https://tiles.maps.eox.at/wmts/1.0.0/s2cloudless_3857/default/g';
const satelliteAttribution =
    'EOxCloudless https://cloudless.eox.at by EOX IT Services GmbH '
    '(Contains modified Copernicus Sentinel data 2016), CC BY 4.0';

/// Satellite pictures with the coastline from the app's own map
/// (OpenFreeMap); just the drawn map when the pictures can't be loaded.
class SatelliteGroundLoader implements RecapGroundLoader {
  SatelliteGroundLoader(this.store, this.client, {this.cacheFolder});
  final OfflineTileStore store;
  final http.Client client;

  /// Keeps satellite tiles on the phone, to go easy on the free server.
  final Future<Directory> Function()? cacheFolder;

  @override
  Future<RecapGround> load(GroundFrame frame, double routeHalf) async {
    final template = await store.tileTemplate(client);
    if (template == null) throw Exception('map not reachable');
    final cache = await cacheFolder?.call();
    // Wide enough for the horizon, then sharper around the route.
    final sizes = [
      (half: math.max(routeHalf * 12, 90000.0), px: 2048),
      (half: math.max(routeHalf * 4, 20000.0), px: 2048),
      (half: routeHalf * 1.2 + 2500, px: 3072),
    ];
    final layers = <GroundLayer>[];
    var satellite = true;
    try {
      for (final (i, s) in sizes.indexed) {
        final shapes = await _shapes(frame, s.half, template);
        final pictures = satellite
            ? await _pictures(frame, s.half, cache)
            : null;
        if (pictures == null) satellite = false;
        layers.add(
          await drawGround(
            frame,
            s.half,
            shapes.zoom,
            shapes.tiles,
            px: s.px,
            satellite: pictures,
            // The sharper layer inside this one, drawn on top of it.
            innerHalf: i + 1 < sizes.length ? sizes[i + 1].half : null,
          ),
        );
        for (final i in pictures?.tiles.values ?? const <ui.Image>[]) {
          i.dispose();
        }
      }
    } on Object {
      for (final l in layers) {
        l.dispose();
      }
      rethrow;
    }
    return RecapGround(
      layers,
      satellite
          ? '$satelliteAttribution · $openFreeMapAttribution'
          : openFreeMapAttribution,
    );
  }

  /// The tiles covering the square at the sharpest zoom that needs at most
  /// [most] of them.
  static ({int zoom, List<(int, int)> keys}) _cover(
    GroundFrame frame,
    double half,
    int most,
  ) {
    final a = frame.square(half);
    ({int zoom, List<(int, int)> keys})? best;
    for (var z = 4; z <= 13; z++) {
      final keys = [
        for (final k in tilesInArea(
          south: a.south,
          west: a.west,
          north: a.north,
          east: a.east,
          minZoom: z,
          maxZoom: z,
        ))
          (k.x, k.y),
      ];
      if (best != null && keys.length > most) break;
      best = (zoom: z, keys: keys);
    }
    return best!;
  }

  /// Runs [job] for every key, a few at a time.
  static Future<void> _each(
    List<(int, int)> keys,
    int parallel,
    Future<void> Function((int, int)) job,
  ) async {
    var next = 0;
    Future<void> worker() async {
      while (next < keys.length) {
        await job(keys[next++]);
      }
    }

    await Future.wait([for (var i = 0; i < parallel; i++) worker()]);
  }

  Future<({int zoom, Map<(int, int), TileShapes> tiles})> _shapes(
    GroundFrame frame,
    double half,
    String template,
  ) async {
    final area = _cover(frame, half, 48);
    final tiles = <(int, int), TileShapes>{};
    // OpenFreeMap asks for at most 4 requests at a time.
    await _each(area.keys, 4, (k) async {
      final res = await client
          .get(
            Uri.parse(
              template
                  .replaceAll('{z}', '${area.zoom}')
                  .replaceAll('{x}', '${k.$1}')
                  .replaceAll('{y}', '${k.$2}'),
            ),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        tiles[k] = readTileShapes(res.bodyBytes);
      } else if (res.statusCode != 204 && res.statusCode != 404) {
        throw http.ClientException('map tile ${res.statusCode}');
      }
    });
    return (zoom: area.zoom, tiles: tiles);
  }

  /// Null when any picture is missing: a patchwork looks worse than the
  /// drawn map.
  Future<SatelliteTiles?> _pictures(
    GroundFrame frame,
    double half,
    Directory? cache,
  ) async {
    final area = _cover(frame, half, 170);
    final tiles = <(int, int), ui.Image>{};
    try {
      await _each(area.keys, 6, (k) async {
        final name = '${area.zoom}_${k.$1}_${k.$2}.jpg';
        final file = cache == null ? null : File('${cache.path}/$name');
        Uint8List bytes;
        if (file != null && file.existsSync()) {
          bytes = await file.readAsBytes();
        } else {
          final res = await client
              .get(Uri.parse('$_satelliteUrl/${area.zoom}/${k.$2}/${k.$1}.jpg'))
              .timeout(const Duration(seconds: 20));
          if (res.statusCode != 200) {
            throw http.ClientException('satellite tile ${res.statusCode}');
          }
          bytes = res.bodyBytes;
        }
        final codec = await ui.instantiateImageCodec(bytes);
        tiles[k] = (await codec.getNextFrame()).image;
        codec.dispose();
        // Only kept once it is known to be a picture.
        if (file != null && !file.existsSync()) await file.writeAsBytes(bytes);
      });
      return (zoom: area.zoom, tiles: tiles);
    } on Exception {
      for (final i in tiles.values) {
        i.dispose();
      }
      return null;
    }
  }
}

typedef SatelliteTiles = ({int zoom, Map<(int, int), ui.Image> tiles});

/// Ground seen from above. With [satellite], the real pictures: solid on
/// land, see-through where the sea is deep so the video's waves show. Without,
/// drawn land: sand, green areas and main roads, with a pale shallow-water
/// edge along the coast.
Future<GroundLayer> drawGround(
  GroundFrame frame,
  double half,
  int zoom,
  Map<(int, int), TileShapes> tiles, {
  int px = 2560,
  SatelliteTiles? satellite,
  double? innerHalf,
}) async {
  final size = px.toDouble();
  final scale = size / (2 * half);
  final n = 1 << zoom;
  // Whole pixels, so there are no hairline gaps between tiles.
  ui.Rect box(int x, int y, int n) {
    final tl = frame.fromWorld(x / n, y / n);
    final br = frame.fromWorld((x + 1) / n, (y + 1) / n);
    return ui.Rect.fromLTRB(
      ((tl.dx + half) * scale).roundToDouble(),
      ((half - tl.dy) * scale).roundToDouble(),
      ((br.dx + half) * scale).roundToDouble(),
      ((half - br.dy) * scale).roundToDouble(),
    );
  }

  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  final bounds = ui.Rect.fromLTWH(0, 0, size, size);
  c.saveLayer(bounds, ui.Paint());
  for (final MapEntry(key: (x, y), value: shapes) in tiles.entries) {
    final r = box(x, y, n);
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
  if (satellite != null) {
    final sn = 1 << satellite.zoom;
    void pictures() {
      for (final MapEntry(key: (x, y), value: i) in satellite.tiles.entries) {
        c2.drawImageRect(
          i,
          ui.Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
          box(x, y, sn),
          ui.Paint()
            ..filterQuality = ui.FilterQuality.medium
            // Bright desert is close to white in the pictures; bring it down
            // so white text and the route stay readable.
            ..colorFilter = const ui.ColorFilter.mode(
              ui.Color(0xFFE2DDD6),
              ui.BlendMode.modulate,
            ),
        );
      }
    }

    // Sea of the layers must not add up where they overlap, or their square
    // edges show: each fades out just where the wider one fades in.
    void square(ui.Canvas c, double half, ui.BlendMode mode) {
      final side = half * 2 * scale * 0.9;
      c.saveLayer(bounds, ui.Paint()..blendMode = mode);
      c.drawRect(
        ui.Rect.fromCenter(center: bounds.center, width: side, height: side),
        ui.Paint()
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            half * scale * 0.03,
          ),
      );
      c.restore();
    }

    // Deep water is near black in the pictures. Let it through as the video's
    // own blue sea with waves, and keep what is lighter: shallows, reefs and
    // sandbanks, a little brighter.
    c2.saveLayer(bounds, ui.Paint());
    c2.saveLayer(
      bounds,
      ui.Paint()
        ..colorFilter = const ui.ColorFilter.matrix([
          1.2, 0, 0, 0, 0, //
          0, 1.2, 0, 0, 0, //
          0, 0, 1.2, 0, 0, //
          0, 2.0, 1.0, 0, -165, //
        ]),
    );
    pictures();
    c2.restore();
    square(c2, half, ui.BlendMode.dstIn);
    if (innerHalf != null) square(c2, innerHalf, ui.BlendMode.dstOut);
    c2.restore();
    // The same pictures again, only where there is land. Land built after
    // the pictures were taken is still water in them: water is much bluer
    // than it is red, unlike ground, trees or shade, and becomes plain sand.
    c2.saveLayer(bounds, ui.Paint());
    c2.drawImage(
      land,
      ui.Offset.zero,
      ui.Paint()
        ..colorFilter = const ui.ColorFilter.mode(
          ui.Color(0xFFC9BA98),
          ui.BlendMode.srcIn,
        ),
    );
    c2.saveLayer(
      bounds,
      ui.Paint()
        ..blendMode = ui.BlendMode.srcATop
        ..colorFilter = const ui.ColorFilter.matrix([
          1, 0, 0, 0, 0, //
          0, 1, 0, 0, 0, //
          0, 0, 1, 0, 0, //
          21, -7.35, -13.65, 0, 507, //
        ]),
    );
    pictures();
    c2.restore();
    c2.restore();
  } else {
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
  }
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
