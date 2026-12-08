import 'package:supabase_flutter/supabase_flutter.dart';

/// A public club event in the reader's language (falls back to English or
/// Malayalam when the club hasn't translated it).
class LiveEvent {
  const LiveEvent({
    required this.id,
    required this.clubSlug,
    required this.clubName,
    required this.districtName,
    required this.title,
    required this.textLocale,
    required this.startsAt,
    required this.endsAt,
    required this.submitUntil,
    required this.scoring,
    required this.maxEntries,
    required this.membersOnly,
    required this.state,
    required this.registrations,
    required this.registered,
    this.rules,
    this.speciesNames = const [],
    this.waterTypes = const [],
    this.sponsorName,
  });

  factory LiveEvent.fromJson(Map<String, dynamic> j) => LiveEvent(
    id: j['id'] as String,
    clubSlug: j['club_slug'] as String,
    clubName: j['club_name'] as String? ?? '',
    districtName: j['district_name'] as String? ?? '',
    title: j['title'] as String? ?? '',
    textLocale: j['text_locale'] as String? ?? 'en',
    rules: j['rules'] as String?,
    startsAt: DateTime.parse(j['starts_at'] as String),
    endsAt: DateTime.parse(j['ends_at'] as String),
    submitUntil: DateTime.parse(j['submit_until'] as String),
    speciesNames: [
      for (final s in (j['species_names'] as List?) ?? const []) '$s',
    ],
    waterTypes: [for (final w in (j['water_types'] as List?) ?? const []) '$w'],
    scoring: j['scoring'] as String? ?? 'heaviest',
    maxEntries: (j['max_entries'] as num?)?.toInt() ?? 1,
    membersOnly: j['members_only'] as bool? ?? false,
    sponsorName: j['sponsor_name'] as String?,
    state: j['state'] as String? ?? 'published',
    registrations: (j['registrations'] as num?)?.toInt() ?? 0,
    registered: j['registered'] as bool? ?? false,
  );

  final String id;
  final String clubSlug;
  final String clubName;
  final String districtName;
  final String title;
  final String textLocale;
  final String? rules;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime submitUntil;
  final List<String> speciesNames;
  final List<String> waterTypes;
  final String scoring;
  final int maxEntries;
  final bool membersOnly;
  final String? sponsorName;
  final String state;
  final int registrations;
  final bool registered;
}

/// One of my entries; organisers' reasons come back with rejections.
class MyEntry {
  const MyEntry({
    required this.id,
    required this.catchId,
    required this.reviewState,
    this.speciesName,
    this.weightG,
    this.lengthMm,
    this.reviewReason,
  });

  factory MyEntry.fromJson(Map<String, dynamic> j) => MyEntry(
    id: j['id'] as String,
    catchId: j['catch_id'] as String,
    reviewState: j['review_state'] as String? ?? 'pending',
    speciesName: j['species_name'] as String?,
    weightG: (j['weight_g'] as num?)?.toInt(),
    lengthMm: (j['length_mm'] as num?)?.toInt(),
    reviewReason: j['review_reason'] as String?,
  );

  final String id;
  final String catchId;
  final String reviewState;
  final String? speciesName;
  final int? weightG;
  final int? lengthMm;
  final String? reviewReason;
}

class ResultRow {
  const ResultRow({
    required this.rank,
    required this.score,
    required this.catches,
    required this.isMe,
    this.displayName,
  });

  factory ResultRow.fromJson(Map<String, dynamic> j) => ResultRow(
    rank: (j['rank'] as num).toInt(),
    displayName: j['display_name'] as String?,
    score: (j['score'] as num).toDouble(),
    catches: (j['catches'] as num?)?.toInt() ?? 0,
    isMe: j['is_me'] as bool? ?? false,
  );

  final int rank;
  final String? displayName;
  final double score;
  final int catches;
  final bool isMe;
}

enum EntryProblem {
  register,
  eligible,
  limit,
  already,
  closed,
  members,
  failed,
}

/// The server refused an entry or registration; [problem] says why.
class EntryException implements Exception {
  const EntryException(this.problem);
  final EntryProblem problem;

  static EntryException fromCode(String? code) => EntryException(switch (code) {
    '42501' => EntryProblem.register,
    '23514' => EntryProblem.eligible,
    '54000' => EntryProblem.limit,
    '23505' => EntryProblem.already,
    '55000' || 'P0002' => EntryProblem.closed,
    _ => EntryProblem.failed,
  });
}

/// Club events (FR-09). The database owns every rule (eligibility, flags,
/// deadlines, review); this only moves data.
abstract class EventsApi {
  Future<List<LiveEvent>> events(String locale);
  Future<LiveEvent?> event(String locale, String id);
  Future<void> register(String eventId);
  Future<void> joinClub(String slug);
  Future<void> submit(String eventId, String catchId);
  Future<void> withdraw(String entryId);
  Future<List<MyEntry>> myEntries(String eventId, String locale);
  Future<List<ResultRow>> results(String eventId);
}

class SupabaseEventsApi implements EventsApi {
  SupabaseEventsApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic data) =>
      (data as List).cast<Map<String, dynamic>>();

  @override
  Future<List<LiveEvent>> events(String locale) async =>
      _rows(await _client.rpc('list_events', params: {'p_locale': locale}))
          .map(LiveEvent.fromJson)
          .toList();

  @override
  Future<LiveEvent?> event(String locale, String id) async => _rows(
    await _client.rpc(
      'list_events',
      params: {'p_locale': locale, 'p_event_id': id},
    ),
  ).map(LiveEvent.fromJson).firstOrNull;

  Future<void> _call(String fn, Map<String, dynamic> params) async {
    try {
      await _client.rpc(fn, params: params);
    } on PostgrestException catch (e) {
      throw EntryException.fromCode(e.code);
    }
  }

  @override
  Future<void> register(String eventId) async {
    try {
      await _client.rpc('register_event', params: {'p_event': eventId});
    } on PostgrestException catch (e) {
      throw e.code == '42501'
          ? const EntryException(EntryProblem.members)
          : EntryException.fromCode(e.code);
    }
  }

  @override
  Future<void> joinClub(String slug) => _call('join_club', {'p_slug': slug});

  @override
  Future<void> submit(String eventId, String catchId) =>
      _call('submit_entry', {'p_event': eventId, 'p_catch': catchId});

  @override
  Future<void> withdraw(String entryId) =>
      _call('withdraw_entry', {'p_entry': entryId});

  @override
  Future<List<MyEntry>> myEntries(String eventId, String locale) async => _rows(
    await _client.rpc(
      'my_entries',
      params: {'p_event': eventId, 'p_locale': locale},
    ),
  ).map(MyEntry.fromJson).toList();

  @override
  Future<List<ResultRow>> results(String eventId) async =>
      _rows(await _client.rpc('event_results', params: {'p_event': eventId}))
          .map(ResultRow.fromJson)
          .toList();
}
