import 'package:supabase_flutter/supabase_flutter.dart';

/// One inbox entry (FR-17). Text is rendered from [kind] in the reader's
/// language; the server sends no other member's id or name. Reminders
/// (S13) carry their details in [payload] and, for events and advisories,
/// the club or advisory name in [subject].
class InboxItem {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.postId,
    this.ticketId,
    this.eventId,
    this.count = 1,
    this.payload = const {},
    this.subject,
    this.read = false,
  });

  factory InboxItem.fromJson(Map<String, dynamic> j) => InboxItem(
    id: j['id'] as String,
    kind: j['kind'] as String,
    postId: j['post_id'] as String?,
    ticketId: j['ticket_id'] as String?,
    eventId: j['event_id'] as String?,
    count: (j['count'] as num?)?.toInt() ?? 1,
    payload: j['payload'] is Map
        ? Map<String, dynamic>.from(j['payload'] as Map)
        : const {},
    subject: j['subject'] as String?,
    read: j['read'] == true,
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final String kind;
  final String? postId;
  final String? ticketId;
  final String? eventId;
  final int count;
  final Map<String, dynamic> payload;
  final String? subject;
  final bool read;
  final DateTime createdAt;
}

/// Something of the reader's that a moderator removed (FR-08). The server
/// decides whether it can still be appealed.
class Removal {
  const Removal({
    required this.id,
    required this.reason,
    this.excerpt = '',
    this.appealState,
    this.canAppeal = false,
  });

  factory Removal.fromJson(Map<String, dynamic> j) => Removal(
    id: j['action_id'] as String,
    reason: j['reason'] as String? ?? '',
    excerpt: j['excerpt'] as String? ?? '',
    appealState: j['appeal_state'] as String?,
    canAppeal: j['can_appeal'] == true,
  );

  final String id;
  final String reason;
  final String excerpt;

  /// open, upheld or overturned; null without an appeal.
  final String? appealState;
  final bool canAppeal;
}

/// Inbox, per-category switches and this device's push token. Categories:
/// social, moderation, and with push tides, gear, clubs, advisories.
abstract class NotificationsApi {
  Future<List<InboxItem>> inbox();
  Future<int> unreadCount();
  Future<void> markAllRead();
  Future<void> markRead(String id);
  Future<Map<String, bool>> prefs();
  Future<void> setPref(String category, bool enabled);
  Future<void> registerToken(String token, String platform);
  Future<void> unregisterToken(String token);
  Future<List<Removal>> removals();
  Future<void> appeal(String removalId, String body);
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
  Future<int> unreadCount() async =>
      ((await _client.rpc('unread_notifications')) as num?)?.toInt() ?? 0;

  @override
  Future<void> markAllRead() => _client.rpc('mark_notifications_read');

  @override
  Future<void> markRead(String id) => _client.rpc(
    'mark_notifications_read',
    params: {
      'p_ids': [id],
    },
  );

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

  @override
  Future<void> registerToken(String token, String platform) => _client.rpc(
    'register_device_token',
    params: {'p_token': token, 'p_platform': platform},
  );

  @override
  Future<void> unregisterToken(String token) =>
      _client.rpc('unregister_device_token', params: {'p_token': token});

  @override
  Future<List<Removal>> removals() async =>
      _rows(await _client.rpc('my_moderation_notices'))
          .map(Removal.fromJson)
          .toList();

  @override
  Future<void> appeal(String removalId, String body) => _client.rpc(
    'appeal_moderation',
    params: {'p_action_id': removalId, 'p_body': body},
  );
}
