import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/groups_api.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:koooi/features/groups/group_ui.dart';
import 'package:koooi/features/groups/invite_sheet.dart';
import 'package:koooi/features/groups/join_group_screen.dart';
import 'package:koooi/features/groups/trip_zone.dart';
import 'package:material_ui/material_ui.dart';

import 'account_test.dart' show FakeAuth;
import 'test_app.dart';

/// In-memory groups. Who may do what, limits and codes are tested in
/// supabase/tests/052 to 054.
class FakeGroupsApi implements GroupsApi {
  FakeGroupsApi({
    this.admin = true,
    this.archived = false,
    List<GroupMember>? members,
    List<GroupTrip>? trips,
    this.groups = const [
      GroupSummary(id: 'g1', name: 'Dawn crew', state: 'active', members: 3),
    ],
  }) : members =
           members ??
           [
             GroupMember(
               id: 'me',
               name: 'Anas',
               kind: 'account',
               isAdmin: admin,
             ),
             const GroupMember(id: 'm2', name: 'Babu', kind: 'account'),
             const GroupMember(id: 'm3', name: 'Carl', kind: 'named'),
             const GroupMember(id: 'm4', kind: 'former', state: 'left'),
           ],
       trips = trips ?? [];

  List<GroupSummary> groups;
  final bool admin;
  bool archived;
  List<GroupMember> members;
  List<GroupTrip> trips;
  GroupProblem? refuse;
  InvitePreview found = const InvitePreview(
    groupId: 'g1',
    groupName: 'Dawn crew',
    members: 3,
    alreadyMember: false,
  );

  /// Every change, in order.
  final calls = <String>[];
  final keys = <String>[];
  GroupTripInput? sentTrip;

  Future<void> _change(String call) async {
    calls.add(call);
    if (refuse != null) throw GroupException(refuse!);
  }

  @override
  Future<List<GroupSummary>> myGroups() async => groups;

  @override
  Future<FishingGroup> group(String id) async => gone
      ? throw const GroupException(GroupProblem.notFound)
      : FishingGroup(
          id: id,
          name: 'Dawn crew',
          currency: 'AED',
          archived: archived,
          myMemberId: 'me',
          iAmAdmin: admin,
          members: List.of(members),
          trips: List.of(trips),
          splits: splits,
        );

  @override
  Future<String> create({
    required String clientKey,
    required String name,
    required String currency,
    required String myName,
    String? about,
  }) async {
    keys.add(clientKey);
    await _change('create $name $currency $myName');
    return 'g1';
  }

  @override
  Future<void> update(String id, String name, String currency, String? about) =>
      _change('update $name $currency');
  @override
  Future<void> setArchived(String id, bool a) async {
    await _change('archive $a');
    archived = a;
  }

  @override
  Future<void> leave(String id) => _change('leave $id');
  @override
  Future<void> report(String id, String reason) => _change('report $reason');
  @override
  Future<void> addNamed(String id, String name) async {
    await _change('add $name');
    members.add(GroupMember(id: 'n$name', name: name, kind: 'named'));
  }

  @override
  Future<void> rename(String id, String memberId, String name) =>
      _change('rename $memberId $name');
  @override
  Future<void> setAdmin(String id, String memberId, bool a) =>
      _change('admin $memberId $a');
  @override
  Future<void> remove(String id, String memberId) =>
      _change('remove $memberId');
  @override
  Future<void> block(String id, String memberId) => _change('block $memberId');

  @override
  Future<GroupInvite> invite(String id, {String? memberId}) async {
    await _change('invite $memberId');
    return GroupInvite(code: 'AEPN8X33T8', expiresAt: DateTime(2026, 12, 14));
  }

  @override
  Future<InvitePreview> preview(String code) async {
    await _change('preview $code');
    return found;
  }

  @override
  Future<String> join(String code, String myName) async {
    await _change('join $code $myName');
    return 'g1';
  }

  @override
  Future<void> createTrip(String id, String key, GroupTripInput trip) async {
    keys.add(key);
    sentTrip = trip;
    await _change('trip ${trip.name}');
  }

  @override
  Future<void> updateTrip(String id, int version, GroupTripInput trip) async {
    sentTrip = trip;
    await _change('change $id v$version');
  }

  @override
  Future<void> cancelTrip(String id, int version) =>
      _change('cancel $id v$version');

  GroupLedger book = const GroupLedger(currency: 'AED', decimals: 2);
  List<LedgerSummary> mine = const [];
  ExpenseInput? sentExpense;
  bool offline = false;

  Future<void> _expense(String call, [ExpenseInput? input]) async {
    if (offline) throw Exception('no connection');
    sentExpense = input ?? sentExpense;
    await _change(call);
  }

  @override
  Future<GroupLedger> ledger(String id, {String? tripId}) async => book;
  @override
  Future<List<LedgerSummary>> balances(String id) async => mine;
  @override
  Future<Map<String, int>> previewSplit(ExpenseInput input) async => {
    for (final id in input.splits.keys) id: input.amount ~/ input.splits.length,
  };
  @override
  Future<void> addExpense(
    String id,
    String? tripId,
    String clientKey,
    ExpenseInput input,
  ) async {
    keys.add(clientKey);
    await _expense('expense $tripId ${input.description}', input);
  }

  @override
  Future<void> updateExpense(String id, int version, ExpenseInput input) =>
      _expense('edit $id v$version', input);
  @override
  Future<void> deleteExpense(String id, int version) =>
      _expense('delete $id v$version');
  @override
  Future<void> flagExpense(String id, String reason) =>
      _expense('flag $id $reason');
  @override
  Future<void> settleFlag(String flagId, {String? note}) =>
      _expense('settle $flagId $note');

  @override
  Future<void> closeLedger(String id, String? tripId, int version) =>
      _change('close $tripId v$version');
  @override
  Future<void> reopenLedger(String id, String? tripId, String reason) =>
      _change('reopen $tripId $reason');
  @override
  Future<void> recordPayment(
    String itemId,
    String clientKey, {
    required int amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String? note,
  }) async {
    keys.add(clientKey);
    await _change('pay $itemId $amount ${method.name} $note');
  }

  @override
  Future<void> confirmPayment(String id) => _change('confirm $id');
  @override
  Future<void> disputePayment(String id, String reason) =>
      _change('dispute $id $reason');
  @override
  Future<void> cancelPayment(String id) => _change('cancel $id');
  @override
  Future<void> reversePayment(String id, String reason) =>
      _change('reverse $id $reason');

  List<LedgerEvent> events = const [];
  @override
  Future<List<LedgerEvent>> history(
    String id,
    String? tripId, {
    int? before,
  }) async => events;

  List<PastLedger> past = const [];
  @override
  Future<List<PastLedger>> pastLedgers() async => past;

  List<TripItem> items = const [];
  List<SavedSplit> splits = const [];
  @override
  Future<void> answerTrip(String id, TripAnswer a, {String? memberId}) =>
      _change('answer $memberId ${a.name}');
  @override
  Future<List<TripItem>> tripItems(String tripId) async => items;
  @override
  Future<void> saveTripItem(
    String tripId, {
    String? itemId,
    required String label,
    String? memberId,
    bool done = false,
  }) => _change('item $itemId $label $memberId $done');
  @override
  Future<void> deleteTripItem(String tripId, String itemId) =>
      _change('remove item $itemId');
  @override
  Future<void> saveSplit(
    String id,
    String name,
    SplitMethod method,
    Map<String, int> s,
  ) async {
    await _change('split $name ${method.name}');
    splits = [(id: 's1', name: name, method: method, splits: s)];
  }

  @override
  Future<void> deleteSplit(String id, String splitId) =>
      _change('remove split $splitId');

  /// The server no longer opens the group for me.
  bool gone = false;
}

const _user = AuthUser(id: 'u1', email: 'a@example.test');

List<Override> _signedIn(FakeGroupsApi api, {bool flag = true}) => [
  groupsApiProvider.overrideWithValue(api),
  signedInUidProvider.overrideWithValue('u1'),
  authRepositoryProvider.overrideWithValue(
    FakeAuth(
      user: _user,
      profile: const Profile(
        displayName: 'Anas',
        homeName: null,
        locale: 'en',
        onboarded: true,
      ),
    ),
  ),
  enabledFlagsProvider.overrideWith((ref) async => {if (flag) groupsFlag}),
];

final _trip = GroupTrip(
  id: 't1',
  name: 'Kingfish morning',
  // 05:30 on 12 December in India, the test phone's zone.
  startsAt: DateTime.utc(2026, 12, 12),
  timeZone: 'Asia/Kolkata',
  version: 3,
  organiserId: 'm2',
  memberIds: const ['me', 'm2'],
);

void main() {
  Future<void> show(
    WidgetTester tester,
    FakeGroupsApi api,
    String route, {
    String locale = 'en',
    List<Override> more = const [],
  }) => pumpKoooi(
    tester,
    locale: locale,
    route: route,
    overrides: [..._signedIn(api), ...more],
  );

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) {
      // Further down a lazy list.
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final on in [true, false]) {
    testWidgets('the way in ${on ? 'shows' : 'hides'} with the flag', (
      tester,
    ) async {
      await pumpKoooi(
        tester,
        route: '/account',
        overrides: _signedIn(FakeGroupsApi(), flag: on),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('signOut')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.byKey(const Key('openGroups')),
        on ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('guests are asked to sign in', (tester) async {
    await pumpKoooi(
      tester,
      route: '/groups',
      overrides: [
        groupsApiProvider.overrideWithValue(FakeGroupsApi()),
        prototypeModeProvider.overrideWithValue(false),
        authUserProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    expect(find.text('Sign in to use groups'), findsOneWidget);
    expect(find.text('Dawn crew'), findsNothing);
  });

  testWidgets('create: checks the name and retries with the same key', (
    tester,
  ) async {
    final api = FakeGroupsApi(groups: const []);
    await show(tester, api, '/groups');
    expect(find.text('No groups yet'), findsOneWidget);
    await tap(tester, 'groupCreate');
    await tap(tester, 'groupSave');
    expect(find.text('Use at least 2 characters.'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tester.enterText(find.byKey(const Key('groupName')), 'Dawn crew');
    api.refuse = GroupProblem.failed;
    await tap(tester, 'groupSave');
    expect(find.byKey(const Key('groupError')), findsOneWidget);
    api.refuse = null;
    await tap(tester, 'groupSave');
    expect(api.calls, hasLength(2));
    expect(api.calls.last, 'create Dawn crew INR Anas');
    expect(api.keys.toSet(), hasLength(1));
    expect(find.text('Anas (you)'), findsOneWidget);
  });

  testWidgets('a removed group has no name and can only be left', (
    tester,
  ) async {
    final api = FakeGroupsApi(
      groups: const [
        GroupSummary(id: 'g9', name: '', state: 'removed', members: 0),
      ],
    );
    await show(tester, api, '/groups');
    expect(find.text('Removed group'), findsOneWidget);
    await tester.tap(find.text('Leave group'));
    await tester.pumpAndSettle();
    expect(api.calls, ['leave g9']);
  });

  testWidgets('admin: people, friends by name, roles and removal', (
    tester,
  ) async {
    final api = FakeGroupsApi();
    await show(tester, api, '/groups/g1');
    expect(find.text('Former member'), findsOneWidget);
    expect(find.text('Added by name, no account'), findsOneWidget);

    await tap(tester, 'addNamed');
    api.refuse = GroupProblem.nameTaken;
    await tester.enterText(find.byKey(const Key('nameField')), 'Dev');
    await tap(tester, 'nameSave');
    expect(
      find.text('Someone in the group already has this name.'),
      findsOneWidget,
    );
    api.refuse = null;
    await tap(tester, 'nameSave');
    expect(find.text('Dev'), findsOneWidget);

    await tap(tester, 'memberMenu-m2');
    await tap(tester, 'member-admin');
    await tap(tester, 'memberMenu-m2');
    await tap(tester, 'member-remove');
    expect(find.text('Remove Babu?'), findsOneWidget);
    await tap(tester, 'confirmYes');
    await tap(tester, 'memberMenu-m2');
    await tap(tester, 'member-block');
    expect(api.calls.sublist(2), ['admin m2 true', 'remove m2', 'block m2']);
  });

  testWidgets('member: no admin actions', (tester) async {
    final api = FakeGroupsApi(admin: false, trips: [_trip]);
    await show(tester, api, '/groups/g1');
    await tap(tester, 'groupMenu');
    expect(find.byKey(const Key('group-edit')), findsNothing);
    expect(find.byKey(const Key('group-archive')), findsNothing);
    expect(find.byKey(const Key('group-leave')), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('memberMenu-m3')), findsNothing);
    await tap(tester, 'memberMenu-m2');
    expect(find.byKey(const Key('member-block')), findsOneWidget);
    expect(find.byKey(const Key('member-remove')), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    // Somebody else's trip opens for its organiser and admins only.
    await tap(tester, 'trip-t1');
    expect(find.text('Edit trip'), findsNothing);
  });

  testWidgets('archived: read only, and an admin can bring it back', (
    tester,
  ) async {
    final api = FakeGroupsApi(archived: true, trips: [_trip]);
    await show(tester, api, '/groups/g1');
    for (final k in ['planTrip', 'invite', 'addNamed', 'memberMenu-m3']) {
      expect(find.byKey(Key(k)), findsNothing, reason: k);
    }
    await tap(tester, 'groupMenu');
    await tap(tester, 'group-archive');
    expect(api.calls, ['archive false']);
    expect(find.byKey(const Key('planTrip')), findsOneWidget);
  });

  testWidgets('leaving asks first and goes back', (tester) async {
    final api = FakeGroupsApi();
    await show(tester, api, '/groups');
    await tap(tester, 'group-g1');
    await tap(tester, 'groupMenu');
    await tap(tester, 'group-leave');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    await tap(tester, 'groupMenu');
    await tap(tester, 'group-leave');
    await tap(tester, 'confirmYes');
    expect(api.calls, ['leave g1']);
    expect(find.byKey(const Key('groupCreate')), findsOneWidget);
  });

  testWidgets('invite: a code only after asking, then share', (tester) async {
    final api = FakeGroupsApi();
    String? shared;
    await show(
      tester,
      api,
      '/groups/g1',
      more: [shareInviteProvider.overrideWithValue((t) async => shared = t)],
    );
    await tap(tester, 'invite');
    expect(api.calls, isEmpty);
    await tap(tester, 'inviteMake');
    expect(api.calls, ['invite null']);
    expect(find.text('AEPN8 X33T8'), findsOneWidget);
    await tap(tester, 'inviteShare');
    expect(shared, contains('AEPN8X33T8'));
    expect(shared, isNot(contains('http')));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tap(tester, 'memberMenu-m3');
    await tap(tester, 'member-code');
    await tap(tester, 'inviteMake');
    expect(api.calls.last, 'invite m3');
  });

  testWidgets('join: bad code, then the place kept for me', (tester) async {
    final api = FakeGroupsApi()
      ..found = const InvitePreview(
        groupId: 'g1',
        groupName: 'Dawn crew',
        members: 3,
        alreadyMember: false,
        placeName: 'Carl',
      );
    await show(tester, api, '/groups/join');
    await tester.enterText(find.byKey(const Key('joinCode')), 'abc');
    await tap(tester, 'joinCheck');
    expect(api.calls, isEmpty);
    expect(
      find.text("This code doesn't work. Ask for a new one."),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('joinCode')), 'aepn8 x33t8');
    await tap(tester, 'joinCheck');
    expect(
      find.text('You are taking the place kept for Carl.'),
      findsOneWidget,
    );
    await tap(tester, 'joinNow');
    expect(api.calls, ['preview AEPN8X33T8', 'join AEPN8X33T8 Carl']);
    expect(find.byKey(const Key('planTrip')), findsOneWidget);
  });

  testWidgets('join: scan a code for a group I am already in', (tester) async {
    final api = FakeGroupsApi()
      ..found = const InvitePreview(
        groupId: 'g1',
        groupName: 'Dawn crew',
        members: 3,
        alreadyMember: true,
      );
    await show(
      tester,
      api,
      '/groups/join',
      more: [scanInviteProvider.overrideWithValue((_) async => 'AEPN8X33T8')],
    );
    await tap(tester, 'joinScan');
    expect(find.text('You are already in this group.'), findsOneWidget);
    expect(find.byKey(const Key('joinNow')), findsNothing);
    await tap(tester, 'joinOpen');
    expect(find.text('Anas (you)'), findsOneWidget);
  });

  testWidgets('plan a trip: tomorrow at six, everyone, in the phone zone', (
    tester,
  ) async {
    final api = FakeGroupsApi();
    await show(tester, api, '/groups/g1');
    await tap(tester, 'planTrip');
    await tester.enterText(find.byKey(const Key('tripName')), 'Kingfish');
    await tap(tester, 'who-m3');
    await tap(tester, 'tripSave');
    final t = api.sentTrip!;
    expect(t.startsAt, DateTime.utc(2026, 12, 8, 0, 30));
    expect(t.timeZone, 'Asia/Kolkata');
    expect(t.endsAt, isNull);
    expect(t.memberIds, ['me', 'm2']);
    expect(find.byKey(const Key('planTrip')), findsOneWidget);
  });

  testWidgets('pick the end of a trip; nobody coming is refused', (
    tester,
  ) async {
    final api = FakeGroupsApi(trips: [_trip]);
    await show(tester, api, '/groups/g1');
    expect(find.textContaining('5:30'), findsOneWidget);
    await tap(tester, 'trip-t1');
    await tap(tester, 'tripEnd');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tap(tester, 'who-me');
    await tap(tester, 'who-m2');
    await tap(tester, 'tripSave');
    expect(find.text('Choose at least one person.'), findsOneWidget);
    expect(api.calls, isEmpty);
    await tap(tester, 'who-m2');
    await tap(tester, 'tripSave');
    expect(api.calls, ['change t1 v3']);
    expect(api.sentTrip!.startsAt, _trip.startsAt);
    expect(api.sentTrip!.endsAt, DateTime.utc(2026, 12, 12, 6));
  });

  testWidgets('a trip changed by someone else is never overwritten', (
    tester,
  ) async {
    final api = FakeGroupsApi(trips: [_trip])..refuse = GroupProblem.changed;
    await show(tester, api, '/groups/g1');
    await tap(tester, 'trip-t1');
    api.trips = [
      GroupTrip(
        id: 't1',
        name: 'Tuna instead',
        startsAt: _trip.startsAt,
        timeZone: _trip.timeZone,
        version: 4,
        organiserId: 'm2',
        memberIds: _trip.memberIds,
      ),
    ];
    await tap(tester, 'tripSave');
    expect(find.text('Tuna instead'), findsOneWidget);
    expect(
      find.text(
        'Someone else just changed this trip. '
        'Here is the latest version.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('cancelling a trip asks first', (tester) async {
    final api = FakeGroupsApi(trips: [_trip]);
    await show(tester, api, '/groups/g1');
    await tap(tester, 'trip-t1');
    await tap(tester, 'tripCancel');
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    await tap(tester, 'tripCancel');
    await tap(tester, 'confirmYes');
    expect(api.calls, ['cancel t1 v3']);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('every screen fits a small phone in $locale', (tester) async {
      final api = FakeGroupsApi(trips: [_trip]);
      await show(tester, api, '/groups', locale: locale);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      await tap(tester, 'group-g1');
      await tap(tester, 'trip-t1');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tap(tester, 'invite');
      await tap(tester, 'inviteMake');
      expect(find.text('AEPN8 X33T8'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('only invite codes are accepted', () {
    expect(inviteCodeIn(' aepn8-x33t8 '), 'AEPN8X33T8');
    expect(inviteCodeIn('https://example.test/x'), isNull);
    expect(inviteCodeInQr('KOOOI-GROUP:AEPN8X33T8'), 'AEPN8X33T8');
    expect(inviteCodeInQr('AEPN8X33T8'), isNull);
  });

  test('trip zones go there and back', () {
    for (final d in const [
      Duration(hours: 4),
      Duration(hours: 5, minutes: 30),
      Duration(hours: 7),
      Duration(hours: -5),
      Duration.zero,
    ]) {
      final z = tripZoneFor(d);
      expect(tripZoneOffset(z), d, reason: z);
      final wall = DateTime(2026, 12, 8, 6);
      expect(tripLocal(tripInstant(wall, z), z), wall);
    }
    expect(tripZoneFor(const Duration(hours: 7)), 'Etc/GMT-7');
    expect(tripZoneLabel('Asia/Kolkata'), 'UTC+5:30');
  });

  test('server refusals have their own text', () {
    expect(GroupException.fromCode('40001').problem, GroupProblem.changed);
    expect(GroupException.fromCode('55000').problem, GroupProblem.closed);
    expect(GroupException.fromCode('XX000').problem, GroupProblem.failed);
  });
}
