import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/support_api.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// In-memory support desk. Ownership, limits and staff answers are tested
/// in supabase/tests/022_support.
class FakeSupportApi implements SupportApi {
  final tickets = <Ticket>[];
  final threads = <String, List<TicketMessage>>{};
  SupportProblem? refuse;

  @override
  Future<List<Ticket>> myTickets() async => List.of(tickets);

  @override
  Future<List<TicketMessage>> messages(String ticketId) async =>
      threads[ticketId] ?? const [];

  @override
  Future<String> open(String category, String subject, String body) async {
    if (refuse != null) throw SupportException(refuse!);
    final id = 't${tickets.length + 1}';
    tickets.add(
      Ticket(
        id: id,
        category: category,
        subject: subject,
        state: 'open',
        updatedAt: DateTime(2026, 12, 9),
      ),
    );
    threads[id] = [
      TicketMessage(
        id: '$id-1',
        fromStaff: false,
        body: body,
        createdAt: DateTime(2026, 12, 9),
      ),
    ];
    return id;
  }

  @override
  Future<void> reply(String ticketId, String body) async {
    threads[ticketId]!.add(
      TicketMessage(
        id: '$ticketId-${threads[ticketId]!.length + 1}',
        fromStaff: false,
        body: body,
        createdAt: DateTime(2026, 12, 9, 1),
      ),
    );
  }

  @override
  Future<void> close(String ticketId) async {
    final i = tickets.indexWhere((t) => t.id == ticketId);
    final t = tickets[i];
    tickets[i] = Ticket(
      id: t.id,
      category: t.category,
      subject: t.subject,
      state: 'closed',
      updatedAt: t.updatedAt,
    );
  }
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeSupportApi> open(WidgetTester tester, {String? route}) async {
    final api = FakeSupportApi();
    await pumpKoooi(
      tester,
      route: route ?? '/support',
      overrides: [supportApiProvider.overrideWithValue(api)],
    );
    await settle(tester);
    return api;
  }

  Future<void> ask(WidgetTester tester, String subject, String body) async {
    await tester.enterText(find.byKey(const Key('supportSubject')), subject);
    await tester.enterText(find.byKey(const Key('supportBody')), body);
    await tester.ensureVisible(find.byKey(const Key('supportSend')));
    await tester.tap(find.byKey(const Key('supportSend')));
    await settle(tester);
  }

  testWidgets('ask a question, reply and close it', (tester) async {
    final api = await open(tester);
    expect(find.text("You haven't asked anything yet."), findsOneWidget);

    await ask(tester, 'Map does not load', 'The map stays grey near Kochi.');
    expect(api.tickets.single.subject, 'Map does not load');
    expect(api.tickets.single.category, 'app_problem');
    // Sending opens the thread.
    expect(find.byKey(const Key('ticket')), findsOneWidget);
    expect(find.text('The map stays grey near Kochi.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('ticketReply')),
      'It works on Wi-Fi.',
    );
    await tester.ensureVisible(find.byKey(const Key('ticketSend')));
    await tester.tap(find.byKey(const Key('ticketSend')));
    await settle(tester);
    expect(api.threads['t1']!.last.body, 'It works on Wi-Fi.');

    await tester.ensureVisible(find.byKey(const Key('ticketClose')));
    await tester.tap(find.byKey(const Key('ticketClose')));
    await settle(tester);
    expect(api.tickets.single.state, 'closed');
    expect(find.byKey(const Key('ticketClose')), findsNothing);
    expect(find.textContaining('Closed'), findsOneWidget);
  });

  testWidgets('empty or refused questions explain why', (tester) async {
    final api = await open(tester);
    await ask(tester, 'Hi', '');
    expect(
      find.text('Please fill in the subject and message.'),
      findsOneWidget,
    );
    expect(api.tickets, isEmpty);

    api.refuse = SupportProblem.tooMany;
    await ask(tester, 'Another question', 'Is there a size limit?');
    expect(
      find.text(
        "You've opened several tickets today. Please add to an existing one.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('a ticket that is not mine shows not available', (tester) async {
    await open(tester, route: '/support/nope');
    expect(find.text("This ticket isn't available."), findsOneWidget);
  });
}
