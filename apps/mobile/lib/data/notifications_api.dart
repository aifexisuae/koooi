import 'package:supabase_flutter/supabase_flutter.dart';

/// One inbox entry (FR-17). Text is rendered from [kind] in the reader's
/// language; the server sends no other member's id or name.
class InboxItem {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.postId,
    this.ticketId,
    this.count = 1,
    this.read = false,
  });

  factory InboxItem.fromJson(Map<String, dynamic> j) => InboxItem(
    id: j['id'] as String,
    kind: j['kind'] as String,
    postId: j['post_id'] as String?,
    ticketId: j['ticket_id'] as String?,
    count: (j['count'] as num?)?.toInt() ?? 1,
    read: j['read'] == true,
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final String kind;
  final String? postId;
  final String? ticketId;
  final int count;
  final bool read;
  final DateTime createdAt;
}

/// Inbox and per-category switches. Categories: social, moderation.
abstract class NotificationsApi {
  Future<List<InboxItem>> inbox();
  Future<void> markAllRead();
  Future<Map<String, bool>> prefs();
  Future<void> setPref(String category, bool enabled);
}

class SupabaseNotificationsApi implements NotificationsApi {
  SupabaseNotificationsApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic r) => [
    for (final x in (r as List? ?? const []))
      Map<String, dynamic>.from(x as Map),
  ];

  @override
  Future<List<InboxItem>> inbox() async =>
      _rows(await _client.rpc('my_notifications', params: {'p_limit': 50}))
          .map(InboxItem.fromJson)
          .toList();

  @override
  Future<void> markAllRead() => _client.rpc('mark_notifications_read');

  @override
  Future<Map<String, bool>> prefs() async => {
    for (final r in _rows(await _client.rpc('my_notification_prefs')))
      r['category'] as String: r['enabled'] == true,
  };

  @override
  Future<void> setPref(String category, bool enabled) => _client.rpc(
    'set_notification_pref',
    params: {'p_category': category, 'p_enabled': enabled},
  );
}
