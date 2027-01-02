import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'group_money.dart';
import 'local_db.dart';

export 'group_money.dart';

/// Keys of group pages kept on the phone for reading offline.
const groupKeptPrefix = 'groupKept:';

/// A private fishing group I am in, for the list.
class GroupSummary {
  const GroupSummary({
    required this.id,
    required this.name,
    required this.state,
    required this.members,
  });

  factory GroupSummary.fromJson(Map<String, dynamic> j) => GroupSummary(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    state: j['state'] as String? ?? 'active',
    members: (j['members'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String name;

  /// active, archived, or removed (by a moderator; the name is then empty).
  final String state;
  final int members;
}

/// Somebody in a group. Accounts are never identified: a person is their
/// member id inside this group.
class GroupMember {
  const GroupMember({
    required this.id,
    required this.kind,
    this.name,
    this.isAdmin = false,
    this.state = 'active',
  });

  factory GroupMember.fromJson(Map<String, dynamic> j) => GroupMember(
    id: j['id'] as String,
    name: j['name'] as String?,
    kind: j['kind'] as String,
    isAdmin: j['role'] == 'admin',
    state: j['state'] as String? ?? 'active',
  );

  final String id;

  /// Null for a former member, whose account was deleted.
  final String? name;

  /// account, named (a friend without an account) or former.
  final String kind;
  final bool isAdmin;

  /// active, left or removed.
  final String state;

  bool get isActive => state == 'active';
}

/// A trip a group plans together.
enum TripAnswer { going, maybe, declined }

/// Something to bring on a trip; [memberId] brings it.
typedef TripItem = ({String id, String label, String? memberId, bool done});

/// A way to share a cost that the group saved.
typedef SavedSplit = ({
  String id,
  String name,
  SplitMethod method,
  Map<String, int> splits,
});

class GroupTrip {
  const GroupTrip({
    required this.id,
    required this.name,
    required this.startsAt,
    required this.timeZone,
    required this.version,
    required this.organiserId,
    required this.memberIds,
    this.endsAt,
    this.cancelled = false,
    this.meetingPoint,
    this.notes,
    this.answers = const {},
  });

  factory GroupTrip.fromJson(Map<String, dynamic> j) => GroupTrip(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    startsAt: DateTime.parse(j['starts_at'] as String).toUtc(),
    endsAt: j['ends_at'] == null
        ? null
        : DateTime.parse(j['ends_at'] as String).toUtc(),
    timeZone: j['time_zone'] as String? ?? 'UTC',
    cancelled: j['state'] == 'cancelled',
    version: (j['version'] as num).toInt(),
    organiserId: j['organiser_id'] as String,
    memberIds: [for (final m in (j['member_ids'] as List?) ?? const []) '$m'],
    meetingPoint: j['meeting_point'] as String?,
    notes: j['notes'] as String?,
    answers: {
      for (final MapEntry(key: m, value: a)
          in ((j['answers'] as Map?) ?? const {}).entries)
        if (TripAnswer.values.asNameMap()[a] case final TripAnswer x) '$m': x,
    },
  );

  final String id;
  final String name;

  /// In UTC; show with [timeZone] (see trip_zone.dart).
  final DateTime startsAt;
  final DateTime? endsAt;
  final String timeZone;
  final bool cancelled;
  final int version;
  final String organiserId;
  final List<String> memberIds;

  /// What the organiser wrote; never a position.
  final String? meetingPoint;
  final String? notes;

  /// Member id to their answer, for those who answered.
  final Map<String, TripAnswer> answers;
}

/// What the trip form sends.
class GroupTripInput {
  const GroupTripInput({
    required this.name,
    required this.startsAt,
    required this.timeZone,
    required this.memberIds,
    this.endsAt,
    this.meetingPoint,
    this.notes,
  });
  final String? meetingPoint;
  final String? notes;
  final String name;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String timeZone;
  final List<String> memberIds;
}

class FishingGroup {
  const FishingGroup({
    required this.id,
    required this.name,
    required this.currency,
    required this.archived,
    required this.myMemberId,
    required this.iAmAdmin,
    required this.members,
    required this.trips,
    this.about,
    this.splits = const [],
  });

  factory FishingGroup.fromJson(Map<String, dynamic> j) => FishingGroup(
    id: j['id'] as String,
    name: j['name'] as String,
    about: j['about'] as String?,
    currency: j['currency'] as String,
    archived: j['state'] == 'archived',
    myMemberId: j['my_member_id'] as String,
    iAmAdmin: j['my_role'] == 'admin',
    members: [
      for (final m in (j['members'] as List?) ?? const [])
        GroupMember.fromJson(Map<String, dynamic>.from(m as Map)),
    ],
    trips: [
      for (final t in (j['trips'] as List?) ?? const [])
        GroupTrip.fromJson(Map<String, dynamic>.from(t as Map)),
    ],
    splits: [
      for (final x in (j['splits'] as List?) ?? const [])
        (
          id: x['id'] as String,
          name: x['name'] as String,
          method: SplitMethod.values.byName(x['method'] as String),
          splits: {
            for (final v in x['splits'] as List)
              v['member'] as String: (v['value'] as num).toInt(),
          },
        ),
    ],
  );

  final String id;
  final String name;
  final String? about;
  final String currency;
  final bool archived;
  final String myMemberId;
  final bool iAmAdmin;
  final List<GroupMember> members;
  final List<SavedSplit> splits;
  final List<GroupTrip> trips;
}

/// A new invite code. The server keeps only a hash, so it is shown once.
class GroupInvite {
  const GroupInvite({required this.code, required this.expiresAt});
  final String code;
  final DateTime expiresAt;
}

/// What a code leads to, shown before joining.
class InvitePreview {
  const InvitePreview({
    required this.groupId,
    required this.groupName,
    required this.members,
    required this.alreadyMember,
    this.placeName,
  });
  final String groupId;
  final String groupName;
  final int members;
  final bool alreadyMember;

  /// The name a friend was added under, when the code is for their place.
  final String? placeName;
}

/// Why the server refused.
enum GroupProblem {
  notFound,
  notAllowed,
  nameTaken,
  limit,
  changed,
  closed,
  inUse,
  invalid,
  failed,
}

class GroupException implements Exception {
  const GroupException(this.problem);
  final GroupProblem problem;

  static GroupException fromCode(String? code) => GroupException(switch (code) {
    'P0002' => GroupProblem.notFound,
    '42501' => GroupProblem.notAllowed,
    '23505' => GroupProblem.nameTaken,
    '54000' => GroupProblem.limit,
    '40001' => GroupProblem.changed,
    '55000' => GroupProblem.closed,
    '55006' => GroupProblem.inUse,
    '22023' || '23514' => GroupProblem.invalid,
    _ => GroupProblem.failed,
  });
}

/// Private fishing groups and their trips (group expenses spec FR01, FR02).
/// The database owns every rule; this only moves data.
abstract class GroupsApi {
  Future<List<GroupSummary>> myGroups();
  Future<FishingGroup> group(String id);
  Future<String> create({
    required String clientKey,
    required String name,
    required String currency,
    required String myName,
    String? about,
  });
  Future<void> update(String id, String name, String currency, String? about);
  Future<void> setArchived(String id, bool archived);
  Future<void> leave(String id);
  Future<void> report(String id, String reason);

  Future<void> addNamed(String id, String name);
  Future<void> rename(String id, String memberId, String name);
  Future<void> setAdmin(String id, String memberId, bool admin);
  Future<void> remove(String id, String memberId);
  Future<void> block(String id, String memberId);

  /// A general code, or a personal one for [memberId]'s place.
  Future<GroupInvite> invite(String id, {String? memberId});
  Future<InvitePreview> preview(String code);
  Future<String> join(String code, String myName);

  Future<void> createTrip(String id, String clientKey, GroupTripInput trip);
  Future<void> updateTrip(String tripId, int version, GroupTripInput trip);
  Future<void> cancelTrip(String tripId, int version);

  /// For me, or for [memberId] without an account.
  Future<void> answerTrip(String tripId, TripAnswer answer, {String? memberId});
  Future<List<TripItem>> tripItems(String tripId);

  /// Adds an item without [itemId], otherwise changes it.
  Future<void> saveTripItem(
    String tripId, {
    String? itemId,
    required String label,
    String? memberId,
    bool done = false,
  });
  Future<void> deleteTripItem(String tripId, String itemId);

  /// The same name replaces the saved one.
  Future<void> saveSplit(
    String id,
    String name,
    SplitMethod method,
    Map<String, int> splits,
  );
  Future<void> deleteSplit(String id, String splitId);

  /// A trip's expenses, or the group's general ones without [tripId].
  Future<GroupLedger> ledger(String id, {String? tripId});
  Future<List<LedgerSummary>> balances(String id);

  /// Member id to share, as the server will save it.
  Future<Map<String, int>> previewSplit(ExpenseInput input);

  /// [clientKey] makes sending again safe.
  Future<void> addExpense(
    String id,
    String? tripId,
    String clientKey,
    ExpenseInput input,
  );
  Future<void> updateExpense(String expenseId, int version, ExpenseInput input);
  Future<void> deleteExpense(String expenseId, int version);
  Future<void> flagExpense(String expenseId, String reason);

  /// [note] is needed when it is somebody else's flag.
  Future<void> settleFlag(String flagId, {String? note});

  /// Locks the expenses and keeps the plan. [version] is the ledger's.
  Future<void> closeLedger(String id, String? tripId, int version);
  Future<void> reopenLedger(String id, String? tripId, String reason);

  /// Counts at once when I am the one who confirms it.
  Future<void> recordPayment(
    String itemId,
    String clientKey, {
    required int amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String? note,
  });
  Future<void> confirmPayment(String paymentId);
  Future<void> disputePayment(String paymentId, String reason);
  Future<void> cancelPayment(String paymentId);
  Future<void> reversePayment(String paymentId, String reason);

  /// Newest first; [before] is the id of the last one shown.
  Future<List<LedgerEvent>> history(String id, String? tripId, {int? before});

  /// Open money in groups I left.
  Future<List<PastLedger>> pastLedgers();
}

class SupabaseGroupsApi implements GroupsApi {
  SupabaseGroupsApi(this._client, this._db);
  final SupabaseClient _client;
  final LocalDb _db;

  /// Asks the server and keeps the answer, or returns the kept one when the
  /// server cannot be reached. A refusal is never answered from the phone,
  /// and somebody no longer in the group loses the kept copy.
  Future<({dynamic json, bool saved})> _kept(
    String name,
    Future<dynamic> Function() ask,
  ) async {
    final key = '$groupKeptPrefix${_client.auth.currentUser?.id}:$name';
    try {
      final json = await ask();
      await _db.writeSetting(key, jsonEncode(json));
      return (json: json, saved: false);
    } on GroupException catch (e) {
      if (e.problem == GroupProblem.notFound) await _db.deleteSettings(key);
      rethrow;
    } catch (_) {
      final kept = await _db.readSetting(key);
      if (kept == null) rethrow;
      return (json: jsonDecode(kept), saved: true);
    }
  }

  Future<dynamic> _call(String fn, [Map<String, dynamic>? params]) async {
    try {
      return await _client.rpc(fn, params: params);
    } on PostgrestException catch (e) {
      throw GroupException.fromCode(e.code);
    }
  }

  List<Map<String, dynamic>> _rows(dynamic r) => [
    for (final x in (r as List? ?? const []))
      Map<String, dynamic>.from(x as Map),
  ];

  @override
  Future<List<GroupSummary>> myGroups() async =>
      _rows((await _kept('mine', () => _call('my_fishing_groups'))).json)
          .map(GroupSummary.fromJson)
          .toList();

  @override
  Future<FishingGroup> group(String id) async => FishingGroup.fromJson(
    Map<String, dynamic>.from(
      (await _kept(
            'group:$id',
            () => _call('get_fishing_group', {'p_group': id}),
          )).json
          as Map,
    ),
  );

  @override
  Future<String> create({
    required String clientKey,
    required String name,
    required String currency,
    required String myName,
    String? about,
  }) async => await _call('create_fishing_group', {
    'p_client_key': clientKey,
    'p_name': name,
    'p_currency': currency,
    'p_my_name': myName,
    'p_about': about,
  }) as String;

  @override
  Future<void> update(String id, String name, String currency, String? about) =>
      _call('update_fishing_group', {
        'p_group': id,
        'p_name': name,
        'p_currency': currency,
        'p_about': about,
      });

  @override
  Future<void> setArchived(String id, bool archived) => _call(
    'set_fishing_group_archived',
    {'p_group': id, 'p_archived': archived},
  );

  @override
  Future<void> leave(String id) =>
      _call('leave_fishing_group', {'p_group': id});

  @override
  Future<void> report(String id, String reason) =>
      _call('report_fishing_group', {'p_group': id, 'p_reason': reason});

  @override
  Future<void> addNamed(String id, String name) =>
      _call('add_named_group_member', {'p_group': id, 'p_name': name});

  @override
  Future<void> rename(String id, String memberId, String name) => _call(
    'rename_group_member',
    {'p_group': id, 'p_member': memberId, 'p_name': name},
  );

  @override
  Future<void> setAdmin(String id, String memberId, bool admin) => _call(
    'set_group_member_role',
    {'p_group': id, 'p_member': memberId, 'p_role': admin ? 'admin' : 'member'},
  );

  @override
  Future<void> remove(String id, String memberId) =>
      _call('remove_group_member', {'p_group': id, 'p_member': memberId});

  @override
  Future<void> block(String id, String memberId) =>
      _call('block_group_member', {'p_group': id, 'p_member': memberId});

  @override
  Future<GroupInvite> invite(String id, {String? memberId}) async {
    final row = _rows(
      await _call('create_fishing_group_invite', {
        'p_group': id,
        'p_member': memberId,
      }),
    ).single;
    return GroupInvite(
      code: row['code'] as String,
      expiresAt: DateTime.parse(row['expires_at'] as String),
    );
  }

  @override
  Future<InvitePreview> preview(String code) async {
    final row = _rows(
      await _call('preview_fishing_group_invite', {'p_code': code}),
    ).single;
    return InvitePreview(
      groupId: row['group_id'] as String,
      groupName: row['group_name'] as String,
      members: (row['members'] as num).toInt(),
      placeName: row['place_name'] as String?,
      alreadyMember: row['already_member'] == true,
    );
  }

  @override
  Future<String> join(String code, String myName) async =>
      await _call('join_fishing_group', {'p_code': code, 'p_my_name': myName})
          as String;

  Map<String, dynamic> _trip(GroupTripInput t) => {
    'p_name': t.name,
    'p_starts_at': t.startsAt.toUtc().toIso8601String(),
    'p_ends_at': t.endsAt?.toUtc().toIso8601String(),
    'p_meeting_point': t.meetingPoint,
    'p_notes': t.notes,
    'p_time_zone': t.timeZone,
    'p_members': t.memberIds,
  };

  @override
  Future<void> createTrip(String id, String clientKey, GroupTripInput trip) =>
      _call('create_group_trip', {
        'p_group': id,
        'p_client_key': clientKey,
        ..._trip(trip),
      });

  @override
  Future<void> updateTrip(String tripId, int version, GroupTripInput trip) =>
      _call('update_group_trip', {
        'p_trip': tripId,
        'p_version': version,
        ..._trip(trip),
      });

  @override
  Future<void> cancelTrip(String tripId, int version) =>
      _call('cancel_group_trip', {'p_trip': tripId, 'p_version': version});

  @override
  Future<GroupLedger> ledger(String id, {String? tripId}) async {
    final r = await _kept(
      'ledger:$id:$tripId',
      () => _call('get_group_ledger', {'p_group': id, 'p_trip': tripId}),
    );
    return GroupLedger.fromJson(
      Map<String, dynamic>.from(r.json as Map),
      saved: r.saved,
    );
  }

  @override
  Future<List<LedgerSummary>> balances(String id) async {
    final r = await _kept(
      'balances:$id',
      () => _call('my_group_balances', {'p_group': id}),
    );
    return _rows(r.json).map(LedgerSummary.fromJson).toList();
  }

  @override
  Future<Map<String, int>> previewSplit(ExpenseInput input) async => {
    for (final r in _rows(
      await _call('preview_group_split', {
        'p_amount': input.amount,
        'p_method': input.method.name,
        'p_splits': input.splitsJson,
      }),
    ))
      r['member_id'] as String: (r['amount_minor'] as num).toInt(),
  };

  @override
  Future<void> addExpense(
    String id,
    String? tripId,
    String clientKey,
    ExpenseInput input,
  ) => _call('create_group_expense', {
    'p_group': id,
    'p_trip': tripId,
    'p_client_key': clientKey,
    'p_data': input.toJson(),
  });

  @override
  Future<void> updateExpense(
    String expenseId,
    int version,
    ExpenseInput input,
  ) => _call('update_group_expense', {
    'p_expense': expenseId,
    'p_version': version,
    'p_data': input.toJson(),
  });

  @override
  Future<void> deleteExpense(String expenseId, int version) => _call(
    'delete_group_expense',
    {'p_expense': expenseId, 'p_version': version},
  );

  @override
  Future<void> flagExpense(String expenseId, String reason) =>
      _call('flag_group_expense', {'p_expense': expenseId, 'p_reason': reason});

  @override
  Future<void> settleFlag(String flagId, {String? note}) =>
      _call('settle_expense_flag', {'p_flag': flagId, 'p_note': note});

  @override
  Future<void> closeLedger(String id, String? tripId, int version) => _call(
    'close_group_ledger',
    {'p_group': id, 'p_trip': tripId, 'p_version': version},
  );

  @override
  Future<void> reopenLedger(String id, String? tripId, String reason) => _call(
    'reopen_group_ledger',
    {'p_group': id, 'p_trip': tripId, 'p_reason': reason},
  );

  @override
  Future<void> recordPayment(
    String itemId,
    String clientKey, {
    required int amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String? note,
  }) => _call('record_group_payment', {
    'p_item': itemId,
    'p_client_key': clientKey,
    'p_amount': amount,
    'p_paid_on': paidOn.toIso8601String().substring(0, 10),
    'p_method': method.name,
    'p_note': note,
  });

  @override
  Future<void> confirmPayment(String paymentId) =>
      _call('confirm_group_payment', {'p_payment': paymentId});

  @override
  Future<void> disputePayment(String paymentId, String reason) => _call(
    'dispute_group_payment',
    {'p_payment': paymentId, 'p_reason': reason},
  );

  @override
  Future<void> cancelPayment(String paymentId) =>
      _call('cancel_group_payment', {'p_payment': paymentId});

  @override
  Future<void> reversePayment(String paymentId, String reason) => _call(
    'reverse_group_payment',
    {'p_payment': paymentId, 'p_reason': reason},
  );

  @override
  Future<List<LedgerEvent>> history(
    String id,
    String? tripId, {
    int? before,
  }) async => [
    for (final r in _rows(
      await _call('get_group_history', {
        'p_group': id,
        'p_trip': tripId,
        'p_before': before,
      }),
    ))
      LedgerEvent.fromJson(r),
  ];

  @override
  Future<List<PastLedger>> pastLedgers() async => [
    for (final r in _rows(await _call('my_open_past_ledgers')))
      PastLedger.fromJson(r),
  ];

  @override
  Future<void> answerTrip(
    String tripId,
    TripAnswer answer, {
    String? memberId,
  }) => _call('answer_group_trip', {
    'p_trip': tripId,
    'p_answer': answer.name,
    'p_member': memberId,
  });

  @override
  Future<List<TripItem>> tripItems(String tripId) async => [
    for (final r in _rows(
      (await _kept(
        'items:$tripId',
        () => _call('get_group_trip_items', {'p_trip': tripId}),
      )).json,
    ))
      (
        id: r['id'] as String,
        label: r['label'] as String,
        memberId: r['member_id'] as String?,
        done: r['done'] == true,
      ),
  ];

  @override
  Future<void> saveTripItem(
    String tripId, {
    String? itemId,
    required String label,
    String? memberId,
    bool done = false,
  }) => _call('save_group_trip_item', {
    'p_trip': tripId,
    'p_item': itemId,
    'p_label': label,
    'p_member': memberId,
    'p_done': done,
  });

  @override
  Future<void> deleteTripItem(String tripId, String itemId) =>
      _call('delete_group_trip_item', {'p_trip': tripId, 'p_item': itemId});

  @override
  Future<void> saveSplit(
    String id,
    String name,
    SplitMethod method,
    Map<String, int> splits,
  ) => _call('save_group_split', {
    'p_group': id,
    'p_name': name,
    'p_method': method.name,
    'p_splits': [
      for (final MapEntry(key: m, value: v) in splits.entries)
        {'member': m, 'value': v},
    ],
  });

  @override
  Future<void> deleteSplit(String id, String splitId) =>
      _call('delete_group_split', {'p_group': id, 'p_split': splitId});
}
