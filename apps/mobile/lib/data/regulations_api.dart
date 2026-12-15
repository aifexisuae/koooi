import 'package:supabase_flutter/supabase_flutter.dart';

/// A fishing rule (S14-03), in the reader's language with English fallback.
/// The server decides [inForce], [isNew] and [highlight].
class Regulation {
  const Regulation({
    required this.id,
    required this.regionCode,
    required this.regionName,
    required this.category,
    required this.title,
    required this.body,
    required this.effectiveFrom,
    this.effectiveUntil,
    this.speciesSlug,
    this.speciesName,
    this.indicative = true,
    this.inForce = false,
    this.isNew = false,
    this.acknowledged = false,
    this.highlight = false,
  });

  factory Regulation.fromJson(Map<String, dynamic> j) => Regulation(
    id: j['id'] as String,
    regionCode: j['region_code'] as String? ?? '',
    regionName: j['region_name'] as String? ?? '',
    category: j['category'] as String? ?? 'general',
    title: j['title'] as String? ?? '',
    body: j['body'] as String? ?? '',
    effectiveFrom: DateTime.parse(j['effective_from'] as String),
    effectiveUntil: DateTime.tryParse('${j['effective_until']}'),
    speciesSlug: j['species_slug'] as String?,
    speciesName: j['species_name'] as String?,
    indicative: j['indicative'] != false,
    inForce: j['in_force'] == true,
    isNew: j['is_new'] == true,
    acknowledged: j['acknowledged'] == true,
    highlight: j['highlight'] == true,
  );

  final String id;
  final String regionCode;
  final String regionName;

  /// season, bag_limit, size_limit, gear_restriction, licence or general.
  final String category;
  final String title;

  /// Markdown: paragraphs, **bold**, _italic_ and "- " lists.
  final String body;
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;
  final String? speciesSlug;
  final String? speciesName;

  /// Not yet checked against the official source.
  final bool indicative;
  final bool inForce;
  final bool isNew;
  final bool acknowledged;

  /// New or a season in force, and not yet marked as seen: Today's banner.
  final bool highlight;

  Regulation seen() => Regulation(
    id: id,
    regionCode: regionCode,
    regionName: regionName,
    category: category,
    title: title,
    body: body,
    effectiveFrom: effectiveFrom,
    effectiveUntil: effectiveUntil,
    speciesSlug: speciesSlug,
    speciesName: speciesName,
    indicative: indicative,
    inForce: inForce,
    isNew: isNew,
    acknowledged: true,
  );
}

const regulationCategories = [
  'season',
  'size_limit',
  'bag_limit',
  'gear_restriction',
  'licence',
  'general',
];

abstract class RegulationsApi {
  /// Rules for [regionCode] and the regions above it (all when null).
  /// Empty while the regulations.public flag is off.
  Future<List<Regulation>> list(String locale, {String? regionCode});

  /// "Got it" (signed in only).
  Future<void> acknowledge(String id);
}

class SupabaseRegulationsApi implements RegulationsApi {
  SupabaseRegulationsApi(this._client);
  final SupabaseClient _client;

  @override
  Future<List<Regulation>> list(String locale, {String? regionCode}) async {
    final rows = (await _client.rpc(
      'list_regulations',
      params: {'p_locale': locale, 'p_region_code': regionCode},
    ) as List).cast<Map<String, dynamic>>();
    return [for (final r in rows) Regulation.fromJson(r)];
  }

  @override
  Future<void> acknowledge(String id) =>
      _client.rpc('acknowledge_regulation', params: {'p_regulation_id': id});
}
