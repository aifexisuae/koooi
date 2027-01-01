import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// An angler's home town, anywhere in the world (FR-01, FR-23). The position
/// is only good to about 11 km, never where the phone exactly is.
class HomePlace {
  const HomePlace({
    required this.name,
    required this.countryCode,
    required this.lat,
    required this.lng,
  });

  /// Town and country, such as "Lisbon, Portugal".
  final String name;
  final String countryCode;
  final double lat;
  final double lng;
}

/// A position rounded to 0.1 degree, as the server keeps it.
double aboutTown(double degrees) => (degrees * 10).round() / 10;

/// One search match: the place to save, and its area to tell towns with the
/// same name apart.
typedef FoundTown = ({HomePlace place, String town, String detail});

/// Finds towns by name.
abstract class TownSearch {
  Future<List<FoundTown>> search(String text, String language);
}

/// The search-places Edge Function.
class SupabaseTownSearch implements TownSearch {
  const SupabaseTownSearch(this._client);
  final SupabaseClient _client;

  @override
  Future<List<FoundTown>> search(String text, String language) async {
    final res = await _client.functions.invoke(
      'search-places',
      body: {'query': text, 'language': language},
    );
    final data = res.data;
    final places = data is Map<String, dynamic> ? data['places'] : null;
    return [
      for (final p
          in (places as List? ?? const []).cast<Map<String, dynamic>>())
        townFromJson(p),
    ];
  }
}

FoundTown townFromJson(Map<String, dynamic> j) {
  final town = j['name'] as String;
  final country = j['country'] as String;
  return (
    place: HomePlace(
      name: {town, country}.join(', '),
      countryCode: j['country_code'] as String,
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
    ),
    town: town,
    detail: {
      if (j['area'] case final String a when a.isNotEmpty && a != town) a,
      country,
    }.join(', '),
  );
}

/// Overridden in main() when the app has Supabase settings.
final townSearchProvider = Provider<TownSearch?>((ref) => null);
