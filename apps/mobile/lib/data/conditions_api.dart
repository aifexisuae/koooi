import 'package:supabase_flutter/supabase_flutter.dart';

/// Normalised forecast from the get-conditions Edge Function.
class LiveConditions {
  const LiveConditions({
    required this.attribution,
    this.tempC,
    this.windKmh,
    this.rainChancePct,
    this.sunrise,
    this.sunset,
    this.waveM,
    this.seaTempC,
    this.tides = const [],
    this.fetchedAt,
  });

  factory LiveConditions.fromJson(Map<String, dynamic> j) {
    final current = (j['current'] as Map?)?.cast<String, dynamic>() ?? {};
    final daily = (j['daily'] as List?) ?? const [];
    final today = daily.isEmpty
        ? const <String, dynamic>{}
        : (daily.first as Map).cast<String, dynamic>();
    final marine = (j['marine'] as Map?)?.cast<String, dynamic>();
    double? n(Object? v) => v is num ? v.toDouble() : null;
    // Provider times are local wall-clock times without an offset.
    String? hm(Object? v) =>
        v is String && v.length >= 16 ? v.substring(11, 16) : null;
    return LiveConditions(
      attribution: j['attribution'] as String? ?? '',
      tempC: n(current['temp_c']),
      windKmh: n(current['wind_kmh']),
      rainChancePct: n(today['rain_chance_pct']),
      sunrise: hm(today['sunrise']),
      sunset: hm(today['sunset']),
      waveM: n(marine?['wave_m']),
      seaTempC: n(marine?['sea_temp_c']),
      tides: [
        for (final t in (j['tides'] as List?) ?? const [])
          if (t is Map &&
              DateTime.tryParse('${t['time']}') != null &&
              t['height_m'] is num)
            Tide(
              at: DateTime.parse('${t['time']}'),
              high: t['kind'] == 'high',
              heightM: (t['height_m'] as num).toDouble(),
            ),
      ],
    );
  }

  /// First high and low water at or after [now] (wall-clock times).
  ({Tide? high, Tide? low}) nextTides(DateTime now) {
    Tide? pick(bool high) {
      for (final t in tides) {
        if (t.high == high && !t.at.isBefore(now)) return t;
      }
      return null;
    }

    return (high: pick(true), low: pick(false));
  }

  final String attribution;
  final double? tempC;
  final double? windKmh;
  final double? rainChancePct;
  final String? sunrise;
  final String? sunset;
  final double? waveM;
  final double? seaTempC;
  final List<Tide> tides;

  /// When the app received this forecast (for "updated … ago").
  final DateTime? fetchedAt;

  LiveConditions stamped(DateTime at) => LiveConditions(
    attribution: attribution,
    tempC: tempC,
    windKmh: windKmh,
    rainChancePct: rainChancePct,
    sunrise: sunrise,
    sunset: sunset,
    waveM: waveM,
    seaTempC: seaTempC,
    tides: tides,
    fetchedAt: at,
  );
}

/// The district a position is in, in the app language.
class LocatedDistrict {
  const LocatedDistrict({required this.code, required this.name});
  final String code;
  final String name;
}

/// Modelled high or low water. Not an official tide table.
class Tide {
  const Tide({required this.at, required this.high, required this.heightM});
  final DateTime at;
  final bool high;
  final double heightM;
}

/// A live safety notice posted by a curator for a district or state.
class Advisory {
  const Advisory({
    required this.id,
    required this.severity,
    required this.title,
    required this.regionName,
    this.body,
  });

  factory Advisory.fromJson(Map<String, dynamic> j) => Advisory(
    id: j['id'] as String,
    severity: j['severity'] as String? ?? 'info',
    title: j['title'] as String? ?? '',
    regionName: j['region_name'] as String? ?? '',
    body: j['body'] as String?,
  );

  final String id;
  final String severity;
  final String title;
  final String regionName;
  final String? body;
}

/// Flags and conditions from the backend. Flags decide; clients only read.
abstract class ConditionsApi {
  Future<Set<String>> enabledFlags();
  Future<LiveConditions?> conditions(double lat, double lng);
  Future<List<Advisory>> advisories(String locale);

  /// District for a position; null outside known districts. The position
  /// is used for this lookup only and not stored.
  Future<LocatedDistrict?> locateDistrict(
    double lat,
    double lng,
    String locale,
  );
  Future<void> saveSpot({
    required String clientUuid,
    required String label,
    required double lat,
    required double lng,
  });
}

class SupabaseConditionsApi implements ConditionsApi {
  SupabaseConditionsApi(this._client);
  final SupabaseClient _client;

  @override
  Future<Set<String>> enabledFlags() async {
    final rows = (await _client.rpc('get_flags') as List)
        .cast<Map<String, dynamic>>();
    return {
      for (final r in rows)
        if (r['enabled'] == true) r['key'] as String,
    };
  }

  @override
  Future<LiveConditions?> conditions(double lat, double lng) async {
    final res = await _client.functions.invoke(
      'get-conditions',
      body: {'lat': lat, 'lng': lng},
    );
    final data = res.data;
    return data is Map<String, dynamic> && data['current'] != null
        ? LiveConditions.fromJson(data)
        : null;
  }

  @override
  Future<List<Advisory>> advisories(String locale) async {
    final rows = (await _client.rpc(
      'get_advisories',
      params: {'p_locale': locale},
    ) as List).cast<Map<String, dynamic>>();
    return [for (final r in rows) Advisory.fromJson(r)];
  }

  @override
  Future<LocatedDistrict?> locateDistrict(
    double lat,
    double lng,
    String locale,
  ) async {
    final rows = (await _client.rpc(
      'locate_district',
      params: {'p_lat': lat, 'p_lng': lng, 'p_locale': locale},
    ) as List).cast<Map<String, dynamic>>();
    if (rows.isEmpty) return null;
    return LocatedDistrict(
      code: rows.first['code'] as String,
      name: rows.first['name'] as String,
    );
  }

  @override
  Future<void> saveSpot({
    required String clientUuid,
    required String label,
    required double lat,
    required double lng,
  }) => _client.rpc(
    'save_private_spot',
    params: {
      'p_client_uuid': clientUuid,
      'p_label': label,
      'p_lat': lat,
      'p_lng': lng,
    },
  );
}
