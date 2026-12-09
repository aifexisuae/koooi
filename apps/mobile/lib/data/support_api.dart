import 'package:supabase_flutter/supabase_flutter.dart';

/// One of my support tickets (FR-19).
class Ticket {
  const Ticket({
    required this.id,
    required this.category,
    required this.subject,
    required this.state,
    required this.updatedAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
    id: j['id'] as String,
    category: j['category'] as String? ?? 'other',
    subject: j['subject'] as String? ?? '',
    state: j['state'] as String? ?? 'open',
    updatedAt: DateTime.parse(j['updated_at'] as String),
  );

  final String id;
  final String category;
  final String subject;

  /// open, answered or closed.
  final String state;
  final DateTime updatedAt;
}

/// A message in a ticket thread. Staff names are never sent.
class TicketMessage {
  const TicketMessage({
    required this.id,
    required this.fromStaff,
    required this.body,
    required this.createdAt,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> j) => TicketMessage(
    id: j['id'] as String,
    fromStaff: j['from_staff'] == true,
    body: j['body'] as String? ?? '',
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final bool fromStaff;
  final String body;
  final DateTime createdAt;
}

/// Why the server refused a ticket action.
enum SupportProblem { tooMany, notFound, invalid, other }

class SupportException implements Exception {
  const SupportException(this.problem);
  final SupportProblem problem;
}

/// Categories the backend accepts, in display order.
const supportCategories = [
  'account',
  'app_problem',
  'safety',
  'privacy',
  'other',
];

abstract class SupportApi {
  Future<List<Ticket>> myTickets();
  Future<List<TicketMessage>> messages(String ticketId);
  Future<String> open(String category, String subject, String body);
  Future<void> reply(String ticketId, String body);
  Future<void> close(String ticketId);
}

class SupabaseSupportApi implements SupportApi {
  SupabaseSupportApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic r) => [
    for (final x in (r as List? ?? const []))
      Map<String, dynamic>.from(x as Map),
  ];

  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PostgrestException catch (e) {
      throw SupportException(switch (e.code) {
        '54000' => SupportProblem.tooMany,
        'P0002' => SupportProblem.notFound,
        '23514' || '22023' => SupportProblem.invalid,
        _ => SupportProblem.other,
      });
    }
  }

  @override
  Future<List<Ticket>> myTickets() => _call(
    () async =>
        _rows(await _client.rpc('my_tickets')).map(Ticket.fromJson).toList(),
  );

  @override
  Future<List<TicketMessage>> messages(String ticketId) => _call(
    () async => _rows(
      await _client.rpc(
        'my_ticket_messages',
        params: {'p_ticket_id': ticketId},
      ),
    ).map(TicketMessage.fromJson).toList(),
  );

  @override
  Future<String> open(String category, String subject, String body) => _call(
    () async => await _client.rpc(
      'open_ticket',
      params: {'p_category': category, 'p_subject': subject, 'p_body': body},
    ) as String,
  );

  @override
  Future<void> reply(String ticketId, String body) => _call(
    () => _client.rpc(
      'reply_ticket',
      params: {'p_ticket_id': ticketId, 'p_body': body},
    ),
  );

  @override
  Future<void> close(String ticketId) => _call(
    () => _client.rpc('close_ticket', params: {'p_ticket_id': ticketId}),
  );
}
