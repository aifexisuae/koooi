import 'package:supabase_flutter/supabase_flutter.dart';

/// Normalised forecast from the get-conditions Edge Function. Fields added
/// later (daily forecast, tide curve, wind direction) are optional, so an
/// older cached payload still reads.
class LiveConditions {
  const LiveConditions({
    required this.attribution,
    this.tempC,
    this.windKmh,
    this.windSpread,
    this.waveSpread,
    this.windDirDeg,
    this.weatherCode,
    this.rainChancePct,
    this.sunrise,
    this.sunset,
    this.waveM,
    this.wavePeriodS,
    this.seaTempC,
    this.waveDirDeg,
    this.swellM,
    this.swellPeriodS,
    this.swellDirDeg,
    this.tides = const [],
    this.tideCurve = const [],
    this.days = const [],
    this.hours = const [],
    this.week = const [],
    this.sourceTime,
    this.fetchedAt,
    this.utcOffset,
  });

  factory LiveConditions.fromJson(Map<String, dynamic> j) {
    final current = (j['current'] as Map?)?.cast<String, dynamic>() ?? {};
    final daily = [
      for (final d in (j['daily'] as List?) ?? const [])
        if (d is Map) d.cast<String, dynamic>(),
    ];
    final today = daily.isEmpty ? const <String, dynamic>{} : daily.first;
    final marine = (j['marine'] as Map?)?.cast<String, dynamic>();
    // Provider times are local wall-clock times without an offset.
    String? hm(Object? v) =>
        v is String && v.length >= 16 ? v.substring(11, 16) : null;
    final utcOffset = switch (j['utc_offset_seconds']) {
      final num s => Duration(seconds: s.round()),
      _ => null,
    };
    return LiveConditions(
      attribution: j['attribution'] as String? ?? '',
      tempC: _n(current['temp_c']),
      windKmh: _n(current['wind_kmh']),
      windSpread: _spread(current['wind_low_kmh'], current['wind_high_kmh']),
      waveSpread: _spread(marine?['wave_low_m'], marine?['wave_high_m']),
      windDirDeg: _n(current['wind_dir_deg']),
      weatherCode: _n(current['weather_code'])?.round(),
      rainChancePct: _n(today['rain_chance_pct']),
      sunrise: hm(today['sunrise']),
      sunset: hm(today['sunset']),
      waveM: _n(marine?['wave_m']),
      wavePeriodS: _n(marine?['wave_period_s']),
      seaTempC: _n(marine?['sea_temp_c']),
      waveDirDeg: _n(marine?['wave_direction_deg']),
      swellM: _n(marine?['swell_wave_height_m']),
      swellPeriodS: _n(marine?['swell_wave_period_s']),
      swellDirDeg: _n(marine?['swell_wave_direction_deg']),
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
      tideCurve: [
        for (final t in (j['tide_curve'] as List?) ?? const [])
          if (t is Map &&
              DateTime.tryParse('${t['time']}') != null &&
              t['height_m'] is num)
            (
              at: DateTime.parse('${t['time']}'),
              heightM: (t['height_m'] as num).toDouble(),
            ),
      ],
      days: [
        for (final d in daily)
          if (DateTime.tryParse('${d['date']}') != null)
            DayForecast(
              date: DateTime.parse('${d['date']}'),
              tempMaxC: _n(d['temp_max_c']),
              tempMinC: _n(d['temp_min_c']),
              rainChancePct: _n(d['rain_chance_pct']),
              windMaxKmh: _n(d['wind_max_kmh']),
              windSpread: _spread(
                d['wind_max_low_kmh'],
                d['wind_max_high_kmh'],
              ),
              waveSpread: _spread(
                d['wave_height_max_low_m'],
                d['wave_height_max_high_m'],
              ),
              windDirDeg: _n(d['wind_dir_deg']),
              weatherCode: _n(d['weather_code'])?.round(),
              waveMaxM: _n(d['wave_height_max_m']),
              wavePeriodMaxS: _n(d['wave_period_max_s']),
              waveDirDeg: _n(d['wave_direction_deg']),
              sunrise: hm(d['sunrise']),
              sunset: hm(d['sunset']),
              swellMaxM: _n(d['swell_wave_height_max_m']),
              swellPeriodMaxS: _n(d['swell_wave_period_max_s']),
              swellDirDeg: _n(d['swell_wave_direction_deg']),
            ),
      ],
      hours: [
        for (final h in (j['hourly'] as List?) ?? const [])
          if (h is Map && DateTime.tryParse('${h['time']}') != null)
            HourForecast(
              at: DateTime.parse('${h['time']}'),
              tempC: _n(h['temp_c']),
              windKmh: _n(h['wind_kmh']),
              windSpread: _spread(h['wind_low_kmh'], h['wind_high_kmh']),
              waveSpread: _spread(h['wave_low_m'], h['wave_high_m']),
              windDirDeg: _n(h['wind_dir_deg']),
              rainChancePct: _n(h['rain_chance_pct']),
              weatherCode: _n(h['weather_code'])?.round(),
              waveM: _n(h['wave_height_m']),
              swellM: _n(h['swell_wave_height_m']),
              swellPeriodS: _n(h['swell_wave_period_s']),
              swellDirDeg: _n(h['swell_wave_direction_deg']),
            ),
      ],
      week: [
        for (final w in (j['week'] as List?) ?? const [])
          if (w is Map && DateTime.tryParse('${w['date']}') != null)
            WeekDayScore.fromJson(w.cast<String, dynamic>()),
      ],
      sourceTime: _onClock(DateTime.tryParse('${j['fetched_at']}'), utcOffset),
      utcOffset: utcOffset,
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

  /// The tide at [t] from the modelled turns: high or low within 45
  /// minutes of a turn, else rising (heading to a high) or falling. Null
  /// outside the modelled period.
  String? tideStateAt(DateTime t) {
    if (tides.isEmpty) return null;
    for (final tide in tides) {
      if (tide.at.difference(t).inMinutes.abs() <= 45) {
        return tide.high ? 'high' : 'low';
      }
    }
    final next = tides.where((x) => x.at.isAfter(t)).firstOrNull;
    final prev = tides.where((x) => !x.at.isAfter(t)).lastOrNull;
    if (next == null || prev == null) return null;
    return next.high ? 'rising' : 'falling';
  }

  final String attribution;
  final double? tempC;
  final double? windKmh;

  /// Lowest and highest of several forecasts for wind and waves now; null on
  /// older payloads.
  final Spread? windSpread;
  final Spread? waveSpread;

  /// The highest waves any forecast gives for now.
  double? get waveHighM => waveSpread?.high ?? waveM;

  /// Whether the forecasts differ, so ranges are shown.
  bool get hasSpread =>
      windSpread != null ||
      waveSpread != null ||
      days.any((d) => d.windSpread != null || d.waveSpread != null);

  /// Where the wind blows from, degrees clockwise from north.
  final double? windDirDeg;

  /// WMO weather code (0 clear … 95+ thunderstorm).
  final int? weatherCode;
  final double? rainChancePct;
  final String? sunrise;
  final String? sunset;
  final double? waveM;
  final double? wavePeriodS;
  final double? seaTempC;

  /// Where the combined sea comes from, degrees clockwise from north.
  final double? waveDirDeg;

  /// Swell now: height, period and where it comes from.
  final double? swellM;
  final double? swellPeriodS;
  final double? swellDirDeg;
  final List<Tide> tides;

  /// Hourly modelled sea level (wall-clock times), for the tide chart.
  final List<({DateTime at, double heightM})> tideCurve;

  /// Today and the next days (up to 16), in order.
  final List<DayForecast> days;

  /// Every forecast hour from midnight today (wall-clock times), in order.
  final List<HourForecast> hours;

  /// "Best days this week" (S14-01): scored on the server, in date order.
  /// Empty on payloads cached before the score existed.
  final List<WeekDayScore> week;

  /// Hours from the one that holds [now] onwards.
  List<HourForecast> hoursFrom(DateTime now) {
    final start = DateTime(now.year, now.month, now.day, now.hour);
    return [
      for (final h in hours)
        if (!h.at.isBefore(start)) h,
    ];
  }

  /// When the provider's data was fetched (shared cache), if known, on the
  /// place's clock.
  final DateTime? sourceTime;

  /// When the app received this forecast (for "updated … ago").
  final DateTime? fetchedAt;

  /// The place's own time zone, which every wall-clock time here is in.
  /// Null on payloads cached before the server sent it.
  final Duration? utcOffset;

  LiveConditions stamped(DateTime at) => LiveConditions(
    attribution: attribution,
    tempC: tempC,
    windKmh: windKmh,
    windSpread: windSpread,
    waveSpread: waveSpread,
    windDirDeg: windDirDeg,
    weatherCode: weatherCode,
    rainChancePct: rainChancePct,
    sunrise: sunrise,
    sunset: sunset,
    waveM: waveM,
    wavePeriodS: wavePeriodS,
    seaTempC: seaTempC,
    waveDirDeg: waveDirDeg,
    swellM: swellM,
    swellPeriodS: swellPeriodS,
    swellDirDeg: swellDirDeg,
    tides: tides,
    tideCurve: tideCurve,
    days: days,
    hours: hours,
    week: week,
    sourceTime: sourceTime,
    fetchedAt: at,
    utcOffset: utcOffset,
  );
}

/// An instant as wall-clock time at [offset] from UTC, like every other time
/// in the forecast; on the phone's clock when the offset isn't known.
DateTime? _onClock(DateTime? t, Duration? offset) {
  if (t == null || offset == null) return t?.toLocal();
  final w = t.toUtc().add(offset);
  return DateTime(w.year, w.month, w.day, w.hour, w.minute, w.second);
}

/// The lowest and highest of several forecasts for the same thing. Null when
/// only one forecast answered or all gave the same value.
typedef Spread = ({double low, double high});

Spread? _spread(Object? low, Object? high) =>
    low is num && high is num && low < high
    ? (low: low.toDouble(), high: high.toDouble())
    : null;

double? _n(Object? v) => v is num ? v.toDouble() : null;

/// One day of "Best days this week": a 0-100 score, its label and why.
class WeekDayScore {
  const WeekDayScore({
    required this.date,
    required this.score,
    required this.label,
    this.reasons = const [],
  });

  factory WeekDayScore.fromJson(Map<String, dynamic> j) => WeekDayScore(
    date: DateTime.parse('${j['date']}'),
    score: (j['score'] as num?)?.round() ?? 0,
    label: j['label'] as String? ?? 'poor',
    reasons: [
      for (final r in (j['reasons'] as List?) ?? const [])
        if (r is Map) WeekReason.fromJson(r.cast<String, dynamic>()),
    ],
  );

  final DateTime date;
  final int score;

  /// excellent, good, fair or poor.
  final String label;
  final List<WeekReason> reasons;
}

/// Why a day scored as it did. [kind] is swell, wind, tide or moon; the
/// app words it in the reader's language.
class WeekReason {
  const WeekReason({
    required this.kind,
    required this.rating,
    this.value,
    this.turns = const [],
    this.phase,
    this.daysOff = 0,
  });

  factory WeekReason.fromJson(Map<String, dynamic> j) => WeekReason(
    kind: j['kind'] as String? ?? '',
    rating: j['rating'] as String? ?? 'fair',
    value: _n(j['height_m']) ?? _n(j['kmh']),
    turns: [
      for (final t in (j['turns'] as List?) ?? const [])
        if (t is Map && DateTime.tryParse('${t['time']}') != null)
          (
            at: DateTime.parse('${t['time']}'),
            high: t['kind'] == 'high',
            window: '${t['window']}',
          ),
    ],
    phase: j['phase'] as String?,
    daysOff: (j['days_off'] as num?)?.round() ?? 0,
  );

  final String kind;
  final String rating;

  /// Swell height in metres or wind speed in km/h.
  final double? value;

  /// Tide turns in the dawn or dusk window (wall-clock times).
  final List<({DateTime at, bool high, String window})> turns;

  /// Nearest main moon phase, or null between phases.
  final String? phase;
  final int daysOff;
}

/// One day of the forecast.
class DayForecast {
  const DayForecast({
    required this.date,
    this.tempMaxC,
    this.tempMinC,
    this.rainChancePct,
    this.windMaxKmh,
    this.windSpread,
    this.waveSpread,
    this.windDirDeg,
    this.weatherCode,
    this.waveMaxM,
    this.wavePeriodMaxS,
    this.waveDirDeg,
    this.swellMaxM,
    this.swellPeriodMaxS,
    this.swellDirDeg,
    this.sunrise,
    this.sunset,
  });
  final DateTime date;
  final double? tempMaxC;
  final double? tempMinC;
  final double? rainChancePct;
  final double? windMaxKmh;

  /// Lowest and highest of the forecasts' daily maximums.
  final Spread? windSpread;
  final Spread? waveSpread;
  double? get windHighKmh => windSpread?.high ?? windMaxKmh;
  double? get waveHighM => waveSpread?.high ?? waveMaxM;
  final double? windDirDeg;
  final int? weatherCode;

  /// Highest combined sea and swell of the day; null inland and past the
  /// end of the wave model.
  final double? waveMaxM;

  /// Longest wave period of the day and where the sea mostly comes from.
  final double? wavePeriodMaxS;
  final double? waveDirDeg;
  final double? swellMaxM;
  final double? swellPeriodMaxS;

  /// Where the day's swell mostly comes from, degrees from north.
  final double? swellDirDeg;

  /// Local sunrise and sunset ("HH:mm"), when the provider gave them.
  final String? sunrise;
  final String? sunset;
}

/// One hour of the forecast. Marine readings are null inland and past the
/// end of the wave model.
class HourForecast {
  const HourForecast({
    required this.at,
    this.tempC,
    this.windKmh,
    this.windSpread,
    this.waveSpread,
    this.windDirDeg,
    this.rainChancePct,
    this.weatherCode,
    this.waveM,
    this.swellM,
    this.swellPeriodS,
    this.swellDirDeg,
  });
  final DateTime at;
  final double? tempC;
  final double? windKmh;

  /// Lowest and highest of several forecasts for the hour.
  final Spread? windSpread;
  final Spread? waveSpread;
  double? get windHighKmh => windSpread?.high ?? windKmh;
  double? get waveHighM => waveSpread?.high ?? waveM;
  final double? windDirDeg;
  final double? rainChancePct;
  final int? weatherCode;
  final double? waveM;
  final double? swellM;
  final double? swellPeriodS;
  final double? swellDirDeg;
}

/// A public place curated by the Koooi team (FR-02).
class PublicPlace {
  const PublicPlace({
    required this.id,
    required this.slug,
    required this.name,
    required this.waterType,
    required this.accessStatus,
    required this.lat,
    required this.lng,
    this.accessNote,
    this.districtName,
  });

  factory PublicPlace.fromJson(Map<String, dynamic> j) => PublicPlace(
    id: j['id'] as String,
    slug: j['slug'] as String,
    name: j['name'] as String? ?? '',
    waterType: j['water_type'] as String? ?? 'backwater',
    accessStatus: j['access_status'] as String? ?? 'open',
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    accessNote: j['access_note'] as String?,
    districtName: j['district_name'] as String?,
  );

  final String id;
  final String slug;
  final String name;
  final String waterType;
  final String accessStatus;
  final double lat;
  final double lng;
  final String? accessNote;
  final String? districtName;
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
    this.regionCode = '',
    this.body,
  });

  factory Advisory.fromJson(Map<String, dynamic> j) => Advisory(
    id: j['id'] as String,
    severity: j['severity'] as String? ?? 'info',
    title: j['title'] as String? ?? '',
    regionName: j['region_name'] as String? ?? '',
    regionCode: j['region_code'] as String? ?? '',
    body: j['body'] as String?,
  );

  final String id;
  final String severity;
  final String title;
  final String regionName;

  /// Starts with the country, e.g. IN-KL-EKM.
  final String regionCode;
  final String? body;
}

/// Flags and conditions from the backend. Flags decide; clients only read.
abstract class ConditionsApi {
  Future<Set<String>> enabledFlags();
  Future<LiveConditions?> conditions(double lat, double lng);

  /// Live notices for [regionCode] and the regions it is in; all without it.
  Future<List<Advisory>> advisories(String locale, {String? regionCode});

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
    required String waterType,
  });

  /// Soft-deletes one of the angler's own spots.
  Future<void> deleteSpot(String id);

  /// Published public places, names in [locale].
  Future<List<PublicPlace>> publicPlaces(String locale);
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
  Future<List<Advisory>> advisories(String locale, {String? regionCode}) async {
    final rows = (await _client.rpc(
      'get_advisories',
      params: {'p_locale': locale, 'p_region_code': ?regionCode},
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
    required String waterType,
  }) => _client.rpc(
    'save_private_spot',
    params: {
      'p_client_uuid': clientUuid,
      'p_label': label,
      'p_lat': lat,
      'p_lng': lng,
      'p_water_type': waterType,
    },
  );

  @override
  Future<void> deleteSpot(String id) =>
      _client.rpc('delete_private_spot', params: {'p_id': id});

  @override
  Future<List<PublicPlace>> publicPlaces(String locale) async {
    final rows = (await _client.rpc(
      'list_public_places',
      params: {'p_locale': locale},
    ) as List).cast<Map<String, dynamic>>();
    return [for (final r in rows) PublicPlace.fromJson(r)];
  }
}
