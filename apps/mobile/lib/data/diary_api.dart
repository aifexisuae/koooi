import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'device_location.dart';

/// One catch as the server returns it (`list_my_catches`).
class RemoteCatch {
  const RemoteCatch({
    required this.id,
    required this.clientUuid,
    required this.caughtAt,
    required this.version,
    required this.deleted,
    required this.updatedAt,
    this.speciesSlug,
    this.speciesName,
    this.weightG,
    this.lengthMm,
    this.bait,
    this.story,
    this.released = false,
    this.spotId,
    this.waterType,
    this.lat,
    this.lng,
    this.tripId,
  });

  factory RemoteCatch.fromJson(Map<String, dynamic> j) => RemoteCatch(
    id: j['id'] as String,
    clientUuid: j['client_uuid'] as String,
    caughtAt: DateTime.parse(j['caught_at'] as String),
    version: j['version'] as int,
    deleted: j['deleted'] as bool? ?? false,
    updatedAt: DateTime.parse(j['updated_at'] as String),
    speciesSlug: j['species_slug'] as String?,
    speciesName: j['species_name'] as String?,
    weightG: j['weight_g'] as int?,
    lengthMm: j['length_mm'] as int?,
    bait: j['bait'] as String?,
    story: j['story'] as String?,
    released: j['released'] as bool? ?? false,
    spotId: j['spot_id'] as String?,
    waterType: j['water_type'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    tripId: j['trip_id'] as String?,
  );

  final String id;
  final String clientUuid;
  final DateTime caughtAt;
  final int version;
  final bool deleted;
  final DateTime updatedAt;
  final String? speciesSlug;
  final String? speciesName;
  final int? weightG;
  final int? lengthMm;
  final String? bait;
  final String? story;
  final bool released;
  final String? spotId;
  final String? waterType;
  final double? lat;
  final double? lng;
  final String? tripId;
}

class RemoteSpot {
  const RemoteSpot({
    required this.id,
    required this.label,
    required this.lat,
    required this.lng,
    required this.deleted,
    required this.updatedAt,
    this.waterType,
  });

  factory RemoteSpot.fromJson(Map<String, dynamic> j) => RemoteSpot(
    id: j['id'] as String,
    label: j['label'] as String,
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    deleted: j['deleted'] as bool? ?? false,
    updatedAt: DateTime.parse(j['updated_at'] as String),
    waterType: j['water_type'] as String?,
  );

  final String id;
  final String label;
  final double lat;
  final double lng;
  final bool deleted;
  final DateTime updatedAt;
  final String? waterType;
}

class RemoteSpecies {
  const RemoteSpecies({
    required this.slug,
    required this.commonName,
    required this.scientificName,
    required this.habitat,
    this.malayalamName,
  });

  factory RemoteSpecies.fromJson(Map<String, dynamic> j) => RemoteSpecies(
    slug: j['slug'] as String,
    commonName: j['common_name'] as String,
    scientificName: j['scientific_name'] as String,
    habitat: j['habitat'] as String,
    malayalamName: j['malayalam_name'] as String?,
  );

  final String slug;
  final String commonName;
  final String scientificName;
  final String habitat;
  final String? malayalamName;
}

/// What the catch to send looks like. Units match the server (grams, mm).
class CatchUpload {
  const CatchUpload({
    required this.clientUuid,
    required this.caughtAt,
    this.speciesSlug,
    this.weightG,
    this.lengthMm,
    this.bait,
    this.story,
    this.released = false,
    this.spotId,
    this.waterType,
    this.area,
    this.tripId,
    this.baseVersion,
  });

  final String clientUuid;
  final DateTime caughtAt;
  final String? speciesSlug;
  final int? weightG;
  final int? lengthMm;
  final String? bait;
  final String? story;
  final bool released;
  final String? spotId;
  final String? waterType;

  /// Rough area of a catch without a saved spot, already rounded to 0.1
  /// degree. The server works out the district from it.
  final DevicePosition? area;
  final String? tripId;
  final int? baseVersion;
}

/// A recorded trip as the server stores it: times only, never the route.
class TripUpload {
  const TripUpload({
    required this.clientUuid,
    required this.startedAt,
    this.endedAt,
    this.zeroCatch = false,
  });

  final String clientUuid;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool zeroCatch;
}

/// Tackle, water and weather details of a catch. Owner-only on the server;
/// synced only while the diary.catch_details flag is on.
class CatchDetails {
  const CatchDetails({
    this.hookSize,
    this.technique,
    this.depthM,
    this.waterTempC,
    this.tideState,
    this.weatherCode,
    this.airTempC,
    this.windKmh,
    this.windDirDeg,
    this.waveM,
  });

  factory CatchDetails.fromJson(Map<String, dynamic> j) => CatchDetails(
    hookSize: j['hook_size'] as String?,
    technique: j['technique'] as String?,
    depthM: (j['depth_m'] as num?)?.toDouble(),
    waterTempC: (j['water_temp_c'] as num?)?.toDouble(),
    tideState: j['tide_state'] as String?,
    weatherCode: (j['weather_code'] as num?)?.toInt(),
    airTempC: (j['air_temp_c'] as num?)?.toDouble(),
    windKmh: (j['wind_kmh'] as num?)?.toDouble(),
    windDirDeg: (j['wind_dir_deg'] as num?)?.toDouble(),
    waveM: (j['wave_m'] as num?)?.toDouble(),
  );

  final String? hookSize;
  final String? technique;
  final double? depthM;
  final double? waterTempC;
  final String? tideState;
  final int? weatherCode;
  final double? airTempC;
  final double? windKmh;
  final double? windDirDeg;
  final double? waveM;

  Map<String, dynamic> toParams() => {
    'p_hook_size': hookSize,
    'p_technique': technique,
    'p_depth_m': depthM,
    'p_water_temp_c': waterTempC,
    'p_tide_state': tideState,
    'p_weather_code': weatherCode,
    'p_air_temp_c': airTempC,
    'p_wind_kmh': windKmh,
    'p_wind_dir_deg': windDirDeg?.round(),
    'p_wave_m': waveM,
  };
}

/// Details of one of my catches, as the server holds them.
typedef RemoteCatchDetails = ({
  String clientUuid,
  CatchDetails details,
  int version,
});

/// Catch details sync is switched off on the server (diary.catch_details).
class DetailsOff implements Exception {
  const DetailsOff();
}

/// The server refused an edit because the row changed elsewhere.
class SyncConflict implements Exception {
  const SyncConflict();
}

/// One fish of a collection (`my_collection`): what the angler caught of it.
class CollectionFish {
  const CollectionFish({
    required this.slug,
    required this.name,
    required this.scientificName,
    required this.habitat,
    this.malayalamName,
    this.releaseAdvised = false,
    this.count = 0,
    this.firstAt,
    this.lastAt,
    this.bestG,
    this.bestMm,
  });

  factory CollectionFish.fromJson(Map<String, dynamic> j) => CollectionFish(
    slug: j['slug'] as String,
    name: j['name'] as String,
    scientificName: j['scientific_name'] as String,
    habitat: j['habitat'] as String,
    malayalamName: j['malayalam_name'] as String?,
    releaseAdvised: j['release_advised'] as bool? ?? false,
    count: j['count'] as int,
    firstAt: _time(j['first_at']),
    lastAt: _time(j['last_at']),
    bestG: j['best_g'] as int?,
    bestMm: j['best_mm'] as int?,
  );

  static DateTime? _time(Object? v) =>
      v == null ? null : DateTime.parse(v as String);

  final String slug;
  final String name;
  final String scientificName;
  final String habitat;
  final String? malayalamName;
  final bool releaseAdvised;

  /// Catches of this fish in the chosen region; 0 is not caught yet.
  final int count;
  final DateTime? firstAt;
  final DateTime? lastAt;
  final int? bestG;
  final int? bestMm;
}

/// My Fish Collection for one region, or everywhere.
class FishCollection {
  const FishCollection({
    required this.total,
    required this.caught,
    required this.withoutPlace,
    required this.regions,
    required this.species,
  });

  factory FishCollection.fromJson(Map<String, dynamic> j) => FishCollection(
    total: j['total'] as int,
    caught: j['caught'] as int,
    withoutPlace: j['without_place'] as int,
    regions: [
      for (final r in (j['regions'] as List).cast<Map<String, dynamic>>())
        (code: r['code'] as String, name: r['name'] as String),
    ],
    species: [
      for (final s in (j['species'] as List).cast<Map<String, dynamic>>())
        CollectionFish.fromJson(s),
    ],
  );

  final int total;
  final int caught;

  /// Identified catches with no district, which count in no region.
  final int withoutPlace;

  /// Regions that have a fish list.
  final List<({String code, String name})> regions;
  final List<CollectionFish> species;
}

/// One record (`my_records`): the size and the catch that holds it.
class CatchRecord {
  const CatchRecord({
    required this.catchId,
    required this.value,
    required this.caughtAt,
  });

  static CatchRecord? fromJson(Object? json) => switch (json) {
    final Map<String, dynamic> j => CatchRecord(
      catchId: j['catch_id'] as String,
      value: j['value'] as int,
      caughtAt: DateTime.parse(j['caught_at'] as String),
    ),
    _ => null,
  };

  final String catchId;

  /// Millimetres or grams.
  final int value;
  final DateTime caughtAt;
}

/// The longest and the heaviest of one fish; either can be missing.
class FishRecords {
  const FishRecords({
    required this.slug,
    required this.name,
    this.longest,
    this.heaviest,
  });

  static List<FishRecords> listFromJson(Map<String, dynamic> json) => [
    for (final j in (json['records'] as List).cast<Map<String, dynamic>>())
      FishRecords(
        slug: j['slug'] as String,
        name: j['name'] as String,
        longest: CatchRecord.fromJson(j['longest']),
        heaviest: CatchRecord.fromJson(j['heaviest']),
      ),
  ];

  final String slug;
  final String name;
  final CatchRecord? longest;
  final CatchRecord? heaviest;
}

/// Calls to the diary RPCs. The database owns every rule (ownership,
/// locality, validation); this only moves data.
abstract class DiaryApi {
  Future<List<RemoteSpecies>> listSpecies(String locale);
  Future<({String id, int version})> saveCatch(CatchUpload upload);
  Future<void> deleteCatch(String id);

  /// Saves a trip's times; the same [TripUpload.clientUuid] updates the same
  /// trip. Returns its server id.
  Future<String> saveTrip(TripUpload trip);
  Future<void> deleteTrip(String id);
  Future<List<RemoteCatch>> listMyCatches(String locale, DateTime? since);
  Future<List<RemoteSpot>> listMySpots(DateTime? since);

  /// My Fish Collection as the server works it out ([FishCollection]), for a
  /// region code or everywhere. Raw, so the phone can keep it for offline.
  Future<Map<String, dynamic>> myCollection(String locale, String? region);

  /// Personal records as the server picks them ([FishRecords.listFromJson]).
  Future<Map<String, dynamic>> myRecords(String locale);

  /// Replaces the details of a synced catch; returns its new version.
  /// Throws [DetailsOff] while the server flag is off.
  Future<int> saveCatchDetails(String id, int version, CatchDetails details);

  /// Details of my catches changed since a time. Throws [DetailsOff].
  Future<List<RemoteCatchDetails>> listMyCatchDetails(DateTime? since);

  /// Public link token for one of my synced catches (FR-07).
  Future<String> shareCatch(String id);
  Future<void> unshareCatch(String id);

  /// Sends a fish missing from the catalogue to the curators.
  Future<void> suggestSpecies(String name, String locale);

  /// Posts one of my synced catches to the community feed (public fields
  /// only), then asks the server to add re-encoded photos. Returns the post id.
  Future<String> publishCatch(String id, String locale);

  /// Uploads a catch photo to my private folder: the server reserves the
  /// path (idempotent per [clientUuid]), then confirms the object exists.
  Future<void> uploadCatchPhoto({
    required String catchId,
    required String clientUuid,
    required List<int> bytes,
    required String mimeType,
    required String checksum,
  });
}

/// The server did not find the uploaded photo.
class PhotoNotStored implements Exception {
  const PhotoNotStored();
}

/// Community posts are switched off on the server (flag community.posts).
class CommunityOff implements Exception {
  const CommunityOff();
}

/// The catch has no place, so the server cannot pick its district.
class DistrictNeeded implements Exception {
  const DistrictNeeded();
}

/// Sharing is switched off on the server (flag share.public_links).
class SharingOff implements Exception {
  const SharingOff();
}

class SupabaseDiaryApi implements DiaryApi {
  SupabaseDiaryApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic data) =>
      (data as List).cast<Map<String, dynamic>>();

  @override
  Future<List<RemoteSpecies>> listSpecies(String locale) async =>
      _rows(await _client.rpc('list_species', params: {'p_locale': locale}))
          .map(RemoteSpecies.fromJson)
          .toList();

  @override
  Future<({String id, int version})> saveCatch(CatchUpload u) async {
    try {
      final rows = _rows(
        await _client.rpc(
          'save_catch',
          params: {
            'p_client_uuid': u.clientUuid,
            'p_caught_at': u.caughtAt.toUtc().toIso8601String(),
            'p_species_slug': u.speciesSlug,
            'p_weight_g': u.weightG,
            'p_length_mm': u.lengthMm,
            'p_bait': u.bait,
            'p_story': u.story,
            'p_released': u.released,
            'p_spot_id': u.spotId,
            'p_water_type': u.waterType,
            'p_lat': u.area?.lat,
            'p_lng': u.area?.lng,
            'p_trip_id': u.tripId,
            'p_base_version': u.baseVersion,
          },
        ),
      );
      final row = rows.single;
      return (id: row['id'] as String, version: row['version'] as int);
    } on PostgrestException catch (e) {
      if (e.code == '40001') throw const SyncConflict();
      rethrow;
    }
  }

  @override
  Future<int> saveCatchDetails(
    String id,
    int version,
    CatchDetails details,
  ) async {
    try {
      return await _client.rpc(
        'save_catch_details',
        params: {
          'p_catch_id': id,
          'p_base_version': version,
          ...details.toParams(),
        },
      ) as int;
    } on PostgrestException catch (e) {
      if (e.code == '40001') throw const SyncConflict();
      if (e.code == '55000') throw const DetailsOff();
      rethrow;
    }
  }

  @override
  Future<List<RemoteCatchDetails>> listMyCatchDetails(DateTime? since) async {
    try {
      return [
        for (final r in _rows(
          await _client.rpc(
            'list_my_catch_details',
            params: {'p_since': since?.toUtc().toIso8601String()},
          ),
        ))
          (
            clientUuid: r['client_uuid'] as String,
            details: CatchDetails.fromJson(r),
            version: r['version'] as int,
          ),
      ];
    } on PostgrestException catch (e) {
      if (e.code == '55000') throw const DetailsOff();
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> myCollection(
    String locale,
    String? region,
  ) async => await _client.rpc(
    'my_collection',
    params: {'p_locale': locale, 'p_region_code': region},
  ) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> myRecords(String locale) async =>
      await _client.rpc('my_records', params: {'p_locale': locale})
          as Map<String, dynamic>;

  @override
  Future<void> deleteCatch(String id) =>
      _client.rpc('delete_catch', params: {'p_id': id});

  @override
  Future<String> saveTrip(TripUpload t) async =>
      _rows(
            await _client.rpc(
              'save_trip',
              params: {
                'p_client_uuid': t.clientUuid,
                'p_started_at': t.startedAt.toUtc().toIso8601String(),
                'p_ended_at': t.endedAt?.toUtc().toIso8601String(),
                'p_zero_catch': t.zeroCatch,
              },
            ),
          ).single['id']
          as String;

  @override
  Future<void> deleteTrip(String id) =>
      _client.rpc('delete_trip', params: {'p_id': id});

  @override
  Future<List<RemoteCatch>> listMyCatches(
    String locale,
    DateTime? since,
  ) async => _rows(
    await _client.rpc(
      'list_my_catches',
      params: {'p_locale': locale, 'p_since': since?.toUtc().toIso8601String()},
    ),
  ).map(RemoteCatch.fromJson).toList();

  @override
  Future<List<RemoteSpot>> listMySpots(DateTime? since) async => _rows(
    await _client.rpc(
      'list_my_spots',
      params: {'p_since': since?.toUtc().toIso8601String()},
    ),
  ).map(RemoteSpot.fromJson).toList();

  @override
  Future<String> shareCatch(String id) async {
    try {
      return await _client.rpc('share_catch', params: {'p_catch_id': id})
          as String;
    } on PostgrestException catch (e) {
      if (e.code == '55000') throw const SharingOff();
      rethrow;
    }
  }

  @override
  Future<void> unshareCatch(String id) =>
      _client.rpc('unshare_catch', params: {'p_catch_id': id});

  @override
  Future<void> suggestSpecies(String name, String locale) => _client.rpc(
    'suggest_species',
    params: {'p_name': name, 'p_locale': locale},
  );

  @override
  Future<String> publishCatch(String id, String locale) async {
    final String postId;
    try {
      postId = await _client.rpc(
        'publish_catch',
        params: {'p_catch_id': id, 'p_locale': locale},
      ) as String;
    } on PostgrestException catch (e) {
      if (e.code == '55000') throw const CommunityOff();
      if (e.code == '22023') throw const DistrictNeeded();
      rethrow;
    }
    // Photos are best effort: the post stands without them.
    try {
      await _client.functions.invoke(
        'publish-post-photo',
        body: {'post_id': postId},
      );
    } on Exception {
      // Ignored; the author can still see the post without photos.
    }
    return postId;
  }

  @override
  Future<void> uploadCatchPhoto({
    required String catchId,
    required String clientUuid,
    required List<int> bytes,
    required String mimeType,
    required String checksum,
  }) async {
    final slot = _rows(
      await _client.rpc(
        'register_catch_photo',
        params: {
          'p_catch_id': catchId,
          'p_client_uuid': clientUuid,
          'p_mime_type': mimeType,
          'p_byte_size': bytes.length,
          'p_checksum': checksum,
        },
      ),
    ).single;
    if (slot['upload_state'] == 'pending') {
      try {
        await _client.storage
            .from('catch-originals')
            .uploadBinary(
              slot['object_path'] as String,
              Uint8List.fromList(bytes),
              fileOptions: FileOptions(contentType: mimeType),
            );
      } on StorageException catch (e) {
        // A retry after a lost reply finds the object already there.
        if (e.statusCode != '409' && e.statusCode != '400') rethrow;
      }
      final state = await _client.rpc(
        'confirm_catch_photo',
        params: {'p_media_id': slot['id']},
      );
      if (state != 'uploaded' && state != 'processed') {
        throw const PhotoNotStored();
      }
    }
  }
}
