import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/events_api.dart';
import 'package:koooi/data/local_db.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// In-memory server for club events. Eligibility, flags and review rules
/// are tested in supabase/tests/027_events.
class FakeEventsApi implements EventsApi {
  FakeEventsApi({this.state = 'published'});
  final String state;
  final now = DateTime.now();
  var registered = false;
  final submitted = <String>[];
  EntryProblem? refuse;

  LiveEvent get _event => LiveEvent(
    id: 'e1',
    clubSlug: 'vembanad-anglers',
    clubName: 'Vembanad Anglers',
    districtName: 'Kottayam',
    title: 'Monsoon Karimeen Cup',
    textLocale: 'en',
    rules: 'Photograph every fish on the board.',
    startsAt: now.subtract(const Duration(hours: 1)),
    endsAt: now.add(const Duration(hours: 1)),
    submitUntil: now.add(const Duration(hours: 13)),
    speciesNames: const ['Pearl spot'],
    scoring: 'heaviest',
    maxEntries: 3,
    membersOnly: false,
    sponsorName: 'Kochi Tackle House',
    state: state,
    registrations: registered ? 1 : 0,
    registered: registered,
  );

  @override
  Future<List<LiveEvent>> events(String locale) async => [_event];

  @override
  Future<LiveEvent?> event(String locale, String id) async =>
      id == 'e1' ? _event : null;

  @override
  Future<void> register(String eventId) async => registered = true;

  @override
  Future<void> joinClub(String slug) async {}

  @override
  Future<void> submit(String eventId, String catchId) async {
    if (refuse != null) throw EntryException(refuse!);
    submitted.add(catchId);
  }

  @override
  Future<void> withdraw(String entryId) async => submitted.clear();

  @override
  Future<List<MyEntry>> myEntries(String eventId, String locale) async => [
    for (final c in submitted)
      MyEntry(
        id: 'x-$c',
        catchId: c,
        reviewState: 'pending',
        speciesName: 'Pearl spot',
        weightG: 600,
      ),
  ];

  @override
  Future<List<ResultRow>> results(String eventId) async => const [
    ResultRow(rank: 1, score: 2500, catches: 1, isMe: false),
    ResultRow(
      rank: 2,
      displayName: 'Anu',
      score: 2000,
      catches: 1,
      isMe: false,
    ),
    ResultRow(rank: 3, score: 1800, catches: 2, isMe: true),
  ];
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeEventsApi> open(
    WidgetTester tester, {
    String? uid,
    String state = 'published',
  }) async {
    final api = FakeEventsApi(state: state);
    await pumpKoooi(
      tester,
      route: '/events/e1',
      overrides: [
        eventsApiProvider.overrideWithValue(api),
        liveEventsProvider.overrideWithValue(true),
        signedInUidProvider.overrideWithValue(uid),
      ],
      seed: (db) async {
        await db.addDraft(
          CatchDraftsCompanion.insert(
            speciesId: const Value('pearl-spot'),
            speciesName: const Value('Pearl spot'),
            caughtAt: DateTime.now().subtract(const Duration(minutes: 30)),
            weightKg: const Value(0.6),
            createdAt: DateTime.now(),
            ownerId: const Value('u1'),
            clientUuid: const Value('c-1'),
            serverId: const Value('srv-1'),
            syncState: const Value('synced'),
          ),
        );
      },
    );
    await settle(tester);
    return api;
  }

  testWidgets('register, enter a synced catch, see it waiting for review', (
    tester,
  ) async {
    final api = await open(tester, uid: 'u1');
    expect(find.text('Monsoon Karimeen Cup'), findsWidgets);
    expect(find.text('Sponsored by Kochi Tackle House'), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-register')));
    await settle(tester);
    expect(api.registered, isTrue);
    expect(find.text("You're registered."), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('entry-catch-srv-1')),
      200,
    );
    await tester.tap(find.byKey(const Key('entry-catch-srv-1')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('event-submit')));
    await tester.tap(find.byKey(const Key('event-submit')));
    await settle(tester);
    expect(api.submitted, ['srv-1']);
    await tester.scrollUntilVisible(find.text('Waiting for review'), 200);
    expect(find.text('Waiting for review'), findsOneWidget);
    // The entered catch is no longer offered.
    expect(find.byKey(const Key('entry-catch-srv-1')), findsNothing);
  });

  testWidgets('a refused entry explains why', (tester) async {
    final api = await open(tester, uid: 'u1');
    api.registered = true;
    api.refuse = EntryProblem.eligible;
    await tester.tap(find.byKey(const Key('event-register')));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('entry-catch-srv-1')),
      200,
    );
    await tester.tap(find.byKey(const Key('entry-catch-srv-1')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('event-submit')));
    await tester.tap(find.byKey(const Key('event-submit')));
    await settle(tester);
    expect(find.textContaining("doesn't meet the event rules"), findsOneWidget);
  });

  testWidgets('guests are asked to sign in', (tester) async {
    await open(tester);
    expect(find.text('Sign in to take part'), findsOneWidget);
  });

  testWidgets('results hide private names and mark me', (tester) async {
    await open(tester, uid: 'u1', state: 'results');
    await tester.scrollUntilVisible(find.byKey(const Key('result-3')), 200);
    expect(find.text('Angler'), findsOneWidget);
    expect(find.text('Anu'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('2500 g'), findsOneWidget);
  });
}
