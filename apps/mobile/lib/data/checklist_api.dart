import 'package:supabase_flutter/supabase_flutter.dart';

/// One line of a trip checklist (S14-02), with its label in every app
/// language. [checked] is the default on a template, the state in a session.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.labels,
    this.checked = false,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
    id: '${j['id']}',
    labels: {
      for (final lang in const ['en', 'ml', 'hi', 'ar'])
        if (j['label_$lang'] is String) lang: j['label_$lang'] as String,
    },
    checked: (j['checked'] ?? j['default_checked']) == true,
  );

  final String id;
  final Map<String, String> labels;
  final bool checked;

  /// The label in [lang], else English, else any.
  String label(String lang) =>
      labels[lang] ?? labels['en'] ?? labels.values.firstOrNull ?? id;

  ChecklistItem withChecked(bool value) =>
      ChecklistItem(id: id, labels: labels, checked: value);
}

List<ChecklistItem> _items(Object? v) => [
  for (final i in (v as List?) ?? const [])
    if (i is Map) ChecklistItem.fromJson(i.cast<String, dynamic>()),
];

/// A checklist to start from: a system default or the angler's own.
class ChecklistTemplate {
  const ChecklistTemplate({
    required this.id,
    required this.names,
    required this.fishingType,
    required this.items,
  });

  factory ChecklistTemplate.fromJson(Map<String, dynamic> j) =>
      ChecklistTemplate(
        id: j['id'] as String,
        names: {
          'en': j['name'] as String? ?? '',
          for (final lang in const ['ml', 'hi', 'ar'])
            if (j['name_$lang'] is String) lang: j['name_$lang'] as String,
        },
        fishingType: j['fishing_type'] as String? ?? 'any',
        items: _items(j['items']),
      );

  final String id;
  final Map<String, String> names;

  /// boat, shore, kayak, backwater, offshore or any.
  final String fishingType;
  final List<ChecklistItem> items;

  String name(String lang) => names[lang] ?? names['en'] ?? '';
}

/// A checklist the angler filled in for one trip.
class ChecklistSession {
  const ChecklistSession({
    required this.id,
    required this.templateName,
    required this.items,
    required this.createdAt,
    this.tripNote,
    this.completedAt,
  });

  factory ChecklistSession.fromJson(Map<String, dynamic> j) => ChecklistSession(
    id: j['id'] as String,
    templateName: j['template_name'] as String? ?? '',
    tripNote: j['trip_note'] as String?,
    items: _items(j['items']),
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    completedAt: DateTime.tryParse('${j['completed_at']}')?.toLocal(),
  );

  final String id;

  /// The template's English name when the checklist started.
  final String templateName;
  final String? tripNote;
  final List<ChecklistItem> items;
  final DateTime createdAt;

  /// When the angler tapped "Head out"; null while still packing.
  final DateTime? completedAt;

  int get done => items.where((i) => i.checked).length;

  ChecklistSession copyWith({
    List<ChecklistItem>? items,
    DateTime? completedAt,
  }) => ChecklistSession(
    id: id,
    templateName: templateName,
    tripNote: tripNote,
    items: items ?? this.items,
    createdAt: createdAt,
    completedAt: completedAt ?? this.completedAt,
  );
}

/// Trip checklists. Only signed-in anglers; the database keeps each
/// checklist private to its owner.
abstract class ChecklistApi {
  Future<List<ChecklistTemplate>> templates();
  Future<List<ChecklistSession>> recent();
  Future<ChecklistSession?> session(String id);

  /// Starts a checklist from [templateId]; returns its id.
  Future<String> start(String templateId, {String? tripNote});

  /// Ticks or unticks an item; returns the items as saved.
  Future<List<ChecklistItem>> setItem(
    String sessionId,
    String itemId,
    bool checked,
  );

  /// "Head out": returns when the checklist was completed.
  Future<DateTime> complete(String sessionId);
  Future<void> delete(String sessionId);
}

class SupabaseChecklistApi implements ChecklistApi {
  SupabaseChecklistApi(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ChecklistTemplate>> templates() async {
    final rows = await _client
        .from('checklist_templates')
        .select()
        .order('sort_order')
        .order('name');
    return [for (final r in rows) ChecklistTemplate.fromJson(r)];
  }

  @override
  Future<List<ChecklistSession>> recent() async {
    final rows = await _client
        .from('checklist_sessions')
        .select()
        .order('created_at', ascending: false)
        .limit(30);
    return [for (final r in rows) ChecklistSession.fromJson(r)];
  }

  @override
  Future<ChecklistSession?> session(String id) async {
    final row = await _client
        .from('checklist_sessions')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : ChecklistSession.fromJson(row);
  }

  @override
  Future<String> start(String templateId, {String? tripNote}) async =>
      await _client.rpc(
        'start_checklist',
        params: {'p_template_id': templateId, 'p_trip_note': tripNote},
      ) as String;

  @override
  Future<List<ChecklistItem>> setItem(
    String sessionId,
    String itemId,
    bool checked,
  ) async => _items(
    await _client.rpc(
      'set_checklist_item',
      params: {
        'p_session_id': sessionId,
        'p_item_id': itemId,
        'p_checked': checked,
      },
    ),
  );

  @override
  Future<DateTime> complete(String sessionId) async => DateTime.parse(
    await _client.rpc('complete_checklist', params: {'p_session_id': sessionId})
        as String,
  ).toLocal();

  @override
  Future<void> delete(String sessionId) =>
      _client.rpc('delete_checklist', params: {'p_session_id': sessionId});
}
