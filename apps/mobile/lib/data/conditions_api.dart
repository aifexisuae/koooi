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
    );
  }

  final String attribution;
  final double? tempC;
  final double? windKmh;
  final double? rainChancePct;
  final String? sunrise;
  final String? sunset;
  final double? waveM;
  final double? seaTempC;
}

/// Flags and conditions from the backend. Flags decide; clients only read.
abstract class ConditionsApi {
  Future<Set<String>> enabledFlags();
  Future<LiveConditions?> conditions(double lat, double lng);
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
