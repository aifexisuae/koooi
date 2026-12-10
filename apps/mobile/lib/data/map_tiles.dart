import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// OpenFreeMap: free OpenStreetMap vector tiles, no key, with place names
/// in many languages. Their terms allow offline downloads the angler
/// starts, up to [OfflineTileStore.maxTilesPerDownload] tiles and 50 MB,
/// with at most 4 requests at a time and an app User-Agent.
const openFreeMapHost = 'tiles.openfreemap.org';
const openFreeMapStyle = 'https://$openFreeMapHost/styles/liberty';
const openFreeMapTileJson = 'https://$openFreeMapHost/planet';
const mapUserAgent = 'Koooi/1.0 (com.aifexis.koooi; fishing app)';
const openFreeMapAttribution =
    '© OpenFreeMap © OpenMapTiles · Data © OpenStreetMap contributors';

/// Rewrites a MapLibre style so every place-name label shows the name in
/// [lang], then English, then a Latin spelling, then the local name.
/// Without this, OpenStreetMap labels show the local name (Arabic in the
/// UAE, Malayalam in Kerala) whatever the app language. Pure: returns a
/// new map and leaves [style] alone.
Map<String, Object?> localizeMapLabels(
  Map<String, Object?> style,
  String lang,
) {
  final layers = style['layers'];
  if (layers is! List) return style;
  final names = <Object?>[
    'coalesce',
    ['get', 'name:$lang'],
    if (lang != 'en') ['get', 'name:en'],
    ['get', 'name_en'],
    ['get', 'name:latin'],
    ['get', 'name'],
  ];
  return {
    ...style,
    'layers': [
      for (final l in layers)
        if (l is Map &&
            l['type'] == 'symbol' &&
            l['layout'] is Map &&
            _mentionsName((l['layout'] as Map)['text-field']))
          {
            ...l.cast<String, Object?>(),
            'layout': {
              ...(l['layout'] as Map).cast<String, Object?>(),
              'text-field': names,
            },
          }
        else
          l,
    ],
  };
}

bool _mentionsName(Object? field) =>
    field != null && jsonEncode(field).contains('"name');

/// The tiles for the area between [south]/[west] and [north]/[east] at
/// [minZoom]..[maxZoom], in slippy-map numbering.
Iterable<vt.TileKey> tilesInArea({
  required double south,
  required double west,
  required double north,
  required double east,
  required int minZoom,
  required int maxZoom,
}) sync* {
  for (var z = minZoom; z <= maxZoom; z++) {
    final n = 1 << z;
    int tx(double lng) => ((lng + 180) / 360 * n).floor().clamp(0, n - 1);
    int ty(double lat) {
      final r = lat.clamp(-85.0511, 85.0511) * math.pi / 180;
      final y = (1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2;
      return (y * n).floor().clamp(0, n - 1);
    }

    for (var x = tx(west); x <= tx(east); x++) {
      for (var y = ty(north); y <= ty(south); y++) {
        yield vt.TileKey(z, x, y);
      }
    }
  }
}

/// How many tiles [tilesInArea] would give.
int countTiles({
  required double south,
  required double west,
  required double north,
  required double east,
  required int minZoom,
  required int maxZoom,
}) {
  var total = 0;
  for (var z = minZoom; z <= maxZoom; z++) {
    total += tilesInArea(
      south: south,
      west: west,
      north: north,
      east: east,
      minZoom: z,
      maxZoom: z,
    ).length;
  }
  return total;
}

/// The highest zoom (up to [OfflineTileStore.maxZoom]) at which the area
/// still fits in one download, from [minZoom]; null if even [minZoom]
/// doesn't fit.
int? bestMaxZoom({
  required double south,
  required double west,
  required double north,
  required double east,
  required int minZoom,
}) {
  int? best;
  for (var z = minZoom; z <= OfflineTileStore.maxZoom; z++) {
    final n = countTiles(
      south: south,
      west: west,
      north: north,
      east: east,
      minZoom: minZoom,
      maxZoom: z,
    );
    if (n > OfflineTileStore.maxTilesPerDownload) break;
    best = z;
  }
  return best;
}

/// A downloaded area, listed so the angler can see and clear it.
class OfflineArea {
  const OfflineArea({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
    required this.maxZoom,
    required this.tiles,
    required this.savedAt,
  });

  factory OfflineArea.fromJson(Map<String, dynamic> j) => OfflineArea(
    south: (j['s'] as num).toDouble(),
    west: (j['w'] as num).toDouble(),
    north: (j['n'] as num).toDouble(),
    east: (j['e'] as num).toDouble(),
    maxZoom: j['z'] as int,
    tiles: j['t'] as int,
    savedAt: DateTime.parse(j['at'] as String),
  );

  final double south;
  final double west;
  final double north;
  final double east;
  final int maxZoom;
  final int tiles;
  final DateTime savedAt;

  Map<String, Object> toJson() => {
    's': south,
    'w': west,
    'n': north,
    'e': east,
    'z': maxZoom,
    't': tiles,
    'at': savedAt.toIso8601String(),
  };
}

/// Map tiles saved for use without a connection, in the app's support
/// folder (not purged by the OS). Kept by z/x/y, so they outlive the
/// provider's weekly data versions.
class OfflineTileStore {
  OfflineTileStore(this._root);

  /// OpenFreeMap's per-download limit.
  static const maxTilesPerDownload = 3000;

  /// Vector tiles stop at 14; the map overzooms them past that.
  static const maxZoom = 14;
  static const _parallel = 4;

  final Future<Directory> Function() _root;

  static Future<Directory> defaultRoot() async =>
      Directory('${(await getApplicationSupportDirectory()).path}/offline_map');

  Future<File> _file(int z, int x, int y) async =>
      File('${(await _root()).path}/$z/$x/$y.pbf');

  Future<List<int>?> read(int z, int x, int y) async {
    final f = await _file(z, x, y);
    return await f.exists() ? f.readAsBytes() : null;
  }

  Future<File> get _index async => File('${(await _root()).path}/areas.json');

  Future<List<OfflineArea>> areas() async {
    final f = await _index;
    if (!await f.exists()) return const [];
    try {
      return [
        for (final a in jsonDecode(await f.readAsString()) as List)
          OfflineArea.fromJson((a as Map).cast<String, dynamic>()),
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> deleteAll() async {
    final root = await _root();
    if (await root.exists()) await root.delete(recursive: true);
  }

  /// Downloads the area's tiles, [_parallel] at a time, skipping tiles
  /// already saved. Reports (done, total). Returns the tiles that failed.
  Future<int> download({
    required http.Client client,
    required double south,
    required double west,
    required double north,
    required double east,
    required int minZoom,
    required int maxZoom,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) async {
    final tiles = tilesInArea(
      south: south,
      west: west,
      north: north,
      east: east,
      minZoom: minZoom,
      maxZoom: maxZoom,
    ).toList();
    if (tiles.length > maxTilesPerDownload) {
      throw ArgumentError('Area too large: ${tiles.length} tiles');
    }
    final template = await _tileTemplate(client);
    var next = 0;
    var done = 0;
    var failed = 0;
    Future<void> worker() async {
      while (next < tiles.length && !(cancelled?.call() ?? false)) {
        final t = tiles[next++];
        final f = await _file(t.z, t.x, t.y);
        if (!await f.exists()) {
          try {
            final res = await client.get(
              Uri.parse(
                template
                    .replaceAll('{z}', '${t.z}')
                    .replaceAll('{x}', '${t.x}')
                    .replaceAll('{y}', '${t.y}'),
              ),
              headers: const {'User-Agent': mapUserAgent},
            );
            if (res.statusCode == 200) {
              await f.parent.create(recursive: true);
              await f.writeAsBytes(res.bodyBytes);
            } else if (res.statusCode != 204 && res.statusCode != 404) {
              failed++;
            }
          } on Exception {
            failed++;
          }
        }
        onProgress?.call(++done, tiles.length);
      }
    }

    await Future.wait([for (var i = 0; i < _parallel; i++) worker()]);
    if (!(cancelled?.call() ?? false)) {
      final list = [
        ...await areas(),
        OfflineArea(
          south: south,
          west: west,
          north: north,
          east: east,
          maxZoom: maxZoom,
          tiles: tiles.length,
          savedAt: DateTime.now(),
        ),
      ];
      final idx = await _index;
      await idx.parent.create(recursive: true);
      await idx.writeAsString(jsonEncode([for (final a in list) a.toJson()]));
    }
    return failed;
  }

  /// The provider's current tile URL template (it names a weekly data
  /// version), remembered on the phone for use offline.
  Future<String?> tileTemplate(http.Client client) async {
    final saved = File('${(await _root()).path}/template.txt');
    try {
      final res = await client
          .get(
            Uri.parse(openFreeMapTileJson),
            headers: const {'User-Agent': mapUserAgent},
          )
          .timeout(const Duration(seconds: 8));
      final tiles = (jsonDecode(res.body) as Map)['tiles'] as List;
      final template = tiles.first as String;
      await saved.parent.create(recursive: true);
      await saved.writeAsString(template);
      return template;
    } on Exception {
      return await saved.exists() ? saved.readAsString() : null;
    }
  }

  Future<String> _tileTemplate(http.Client client) async =>
      await tileTemplate(client) ??
      (throw const SocketException('No tile template'));
}

/// The HTTP client the vector map loads through: sends the app's
/// User-Agent, serves the style with labels in the app language
/// (`?lang=` on the style URL), and serves saved offline tiles before
/// asking the network.
class KoooiMapClient extends http.BaseClient {
  KoooiMapClient(this._store, [http.Client? inner])
    : _inner = inner ?? http.Client();

  final OfflineTileStore _store;
  final http.Client _inner;

  static final _tilePath = RegExp(r'^/planet/[^/]+/(\d+)/(\d+)/(\d+)\.pbf$');

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final url = request.url;
    if (url.host == openFreeMapHost) {
      final m = _tilePath.firstMatch(url.path);
      if (m != null) {
        final saved = await _store.read(
          int.parse(m[1]!),
          int.parse(m[2]!),
          int.parse(m[3]!),
        );
        if (saved != null) {
          return http.StreamedResponse(
            Stream.value(saved),
            200,
            contentLength: saved.length,
            request: request,
          );
        }
      }
      final lang = url.queryParameters['lang'];
      if (url.path.startsWith('/styles/') && lang != null) {
        final res = await _inner.get(
          url.replace(queryParameters: const {}),
          headers: const {'User-Agent': mapUserAgent},
        );
        if (res.statusCode != 200) {
          return http.StreamedResponse(
            Stream.value(res.bodyBytes),
            res.statusCode,
            request: request,
          );
        }
        final style = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)
            .cast<String, Object?>();
        final body = utf8.encode(jsonEncode(localizeMapLabels(style, lang)));
        return http.StreamedResponse(
          Stream.value(body),
          200,
          contentLength: body.length,
          headers: const {'content-type': 'application/json'},
          request: request,
        );
      }
    }
    request.headers['User-Agent'] = mapUserAgent;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// Loads the vector map style in a language. Tests and builds without a
/// network use [RasterMapStyleLoader], which keeps the plain tile layer.
abstract class MapStyleLoader {
  Future<vt.Style?> load(String lang);
}

class RasterMapStyleLoader implements MapStyleLoader {
  const RasterMapStyleLoader();
  @override
  Future<vt.Style?> load(String lang) async => null;
}

class OpenFreeMapStyleLoader implements MapStyleLoader {
  OpenFreeMapStyleLoader(this.store, this.client);
  final OfflineTileStore store;
  final http.Client client;

  @override
  Future<vt.Style?> load(String lang) => vt.StyleReader(
    uri: '$openFreeMapStyle?lang=$lang',
    httpClient: client,
    headers: const {'User-Agent': mapUserAgent},
    // Map tiles go through [client] too, so saved offline tiles are used.
    resolveProvider: (id) async {
      if (id != 'openmaptiles') return null;
      final template = await store.tileTemplate(client);
      return template == null
          ? null
          : vt.NetworkVectorTileProvider(
              urlTemplate: template,
              headers: const {'User-Agent': mapUserAgent},
              maximumZoom: OfflineTileStore.maxZoom,
              client: client,
            );
    },
  ).read();
}
