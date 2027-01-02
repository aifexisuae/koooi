/// Shared expenses of a private group, as the server sends them. All amounts
/// are whole minor units; the server works out every share and balance.
library;

/// How a cost is shared.
enum SplitMethod { equal, exact, percent, shares }

/// Somebody's objection to an expense.
typedef ExpenseFlag = ({String id, String memberId, String reason});

/// Positive [net] is owed money; negative owes it.
typedef MemberBalance = ({String memberId, int paid, int share, int net});
typedef SuggestedPayment = ({String from, String to, int amount});

Map<String, dynamic> _map(Object? x) => Map<String, dynamic>.from(x as Map);
int _int(Object? x) => (x as num).toInt();

/// What the expense form sends.
class ExpenseInput {
  const ExpenseInput({
    required this.description,
    required this.category,
    required this.spentOn,
    required this.amount,
    required this.method,
    required this.payers,
    required this.splits,
    this.refund = false,
    this.note,
  });

  factory ExpenseInput.fromJson(Map<String, dynamic> j) => ExpenseInput(
    refund: j['kind'] == 'refund',
    description: j['description'] as String,
    category: j['category'] as String,
    spentOn: DateTime.parse(j['spent_on'] as String),
    amount: _int(j['amount']),
    method: SplitMethod.values.byName(j['method'] as String),
    note: j['note'] as String?,
    payers: {
      for (final p in (j['payers'] as List).map(_map))
        p['member'] as String: _int(p['amount']),
    },
    splits: {
      for (final s in (j['splits'] as List).map(_map))
        s['member'] as String: _int(s['value']),
    },
  );

  final bool refund;
  final String description;
  final String category;
  final DateTime spentOn;
  final int amount;
  final SplitMethod method;
  final String? note;

  /// Member id to what they paid.
  final Map<String, int> payers;

  /// Member id to what was entered: 1 for equal, minor units for exact,
  /// hundredths of a percent, or parts.
  final Map<String, int> splits;

  List<Map<String, dynamic>> get splitsJson => [
    for (final MapEntry(key: m, value: v) in splits.entries)
      {'member': m, 'value': v},
  ];

  Map<String, dynamic> toJson() => {
    'kind': refund ? 'refund' : 'expense',
    'description': description,
    'category': category,
    'spent_on': spentOn.toIso8601String().substring(0, 10),
    'amount': amount,
    'method': method.name,
    'note': note,
    'payers': [
      for (final MapEntry(key: m, value: v) in payers.entries)
        {'member': m, 'amount': v},
    ],
    'splits': splitsJson,
  };
}

class GroupExpense {
  const GroupExpense({
    required this.id,
    required this.input,
    required this.createdBy,
    required this.version,
    required this.shares,
    this.flags = const [],
  });

  factory GroupExpense.fromJson(Map<String, dynamic> j) => GroupExpense(
    id: j['id'] as String,
    input: ExpenseInput.fromJson(j),
    createdBy: j['created_by'] as String,
    version: _int(j['version']),
    shares: {
      for (final s in (j['splits'] as List).map(_map))
        s['member'] as String: _int(s['amount']),
    },
    flags: [
      for (final f in ((j['flags'] as List?) ?? const []).map(_map))
        (
          id: f['id'] as String,
          memberId: f['member'] as String,
          reason: f['reason'] as String,
        ),
    ],
  );

  final String id;
  final ExpenseInput input;
  final String createdBy;
  final int version;

  /// Member id to their share.
  final Map<String, int> shares;
  final List<ExpenseFlag> flags;
}

/// One payment of a closed plan.
typedef PlanItem = ({
  String id,
  String from,
  String to,
  int amount,
  int confirmed,
  int pending,
  bool mayRecord,
  bool mayConfirm,
});

enum PaymentMethod { cash, bank, app, other }

enum PaymentState { pending, confirmed, disputed, cancelled, reversed }

/// What somebody says they paid. Counts only once it is confirmed.
class GroupPayment {
  const GroupPayment({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.paidOn,
    required this.method,
    required this.state,
    this.note,
    this.reason,
    this.mayConfirm = false,
    this.mayCancel = false,
  });

  factory GroupPayment.fromJson(Map<String, dynamic> j) => GroupPayment(
    id: j['id'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
    amount: _int(j['amount']),
    paidOn: DateTime.parse(j['paid_on'] as String),
    method:
        PaymentMethod.values.asNameMap()[j['method']] ?? PaymentMethod.other,
    state: PaymentState.values.byName(j['state'] as String),
    note: j['note'] as String?,
    reason: j['reason'] as String?,
    mayConfirm: j['may_confirm'] == true,
    mayCancel: j['may_cancel'] == true,
  );

  final String id;
  final String from;
  final String to;
  final int amount;
  final DateTime paidOn;
  final PaymentMethod method;
  final PaymentState state;
  final String? note;

  /// Why it was disputed or reversed.
  final String? reason;

  /// True for the person who receives the money, or who stands in for them.
  final bool mayConfirm;
  final bool mayCancel;
}

/// One line of a ledger's history.
class LedgerEvent {
  const LedgerEvent({
    required this.id,
    required this.at,
    required this.action,
    required this.detail,
    this.actor,
  });

  factory LedgerEvent.fromJson(Map<String, dynamic> j) => LedgerEvent(
    id: _int(j['id']),
    at: DateTime.parse(j['at'] as String),
    actor: j['actor'] as String?,
    action: j['action'] as String,
    detail: _map(j['detail']),
  );

  final int id;
  final DateTime at;
  final String? actor;
  final String action;
  final Map<String, dynamic> detail;
}

/// Money still open in a group I left.
class PastLedger {
  const PastLedger({
    required this.groupId,
    required this.groupName,
    required this.currency,
    required this.decimals,
    required this.myNet,
    this.tripId,
    this.tripName,
  });

  factory PastLedger.fromJson(Map<String, dynamic> j) => PastLedger(
    groupId: j['group_id'] as String,
    groupName: j['group_name'] as String,
    tripId: j['trip_id'] as String?,
    tripName: j['trip_name'] as String?,
    currency: j['currency'] as String,
    decimals: _int(j['decimals']),
    myNet: _int(j['my_net']),
  );

  final String groupId;
  final String groupName;
  final String? tripId;
  final String? tripName;
  final String currency;
  final int decimals;
  final int myNet;
}

/// The expenses of one trip, or the group's general costs.
class GroupLedger {
  const GroupLedger({
    required this.currency,
    required this.decimals,
    this.closed = false,
    this.iRunIt = false,
    this.total = 0,
    this.balances = const [],
    this.payments = const [],
    this.fewestProven = true,
    this.expenses = const [],
    this.expenseCount = 0,
    this.saved = false,
    this.version = 0,
    this.plan = const [],
    this.recorded = const [],
    this.me,
    this.groupName,
    this.tripName,
    this.people = const {},
  });

  factory GroupLedger.fromJson(Map<String, dynamic> j, {bool saved = false}) =>
      GroupLedger(
        currency: j['currency'] as String,
        decimals: _int(j['decimals']),
        closed: j['state'] != 'open',
        iRunIt: j['i_run_it'] == true,
        total: _int(j['total']),
        balances: [
          for (final b in (j['balances'] as List).map(_map))
            (
              memberId: b['member'] as String,
              paid: _int(b['paid']),
              share: _int(b['share']),
              net: _int(b['net']),
            ),
        ],
        payments: [
          for (final p in (j['payments'] as List).map(_map))
            (
              from: p['from'] as String,
              to: p['to'] as String,
              amount: _int(p['amount']),
            ),
        ],
        fewestProven: switch (j['settlement']) {
          final Map<dynamic, dynamic> s => s['proven'] == true,
          _ => j['fewest_proven'] == true,
        },
        version: _int(j['version']),
        plan: [
          if (j['settlement'] case final Map<dynamic, dynamic> s)
            for (final i in (s['items'] as List).map(_map))
              (
                id: i['id'] as String,
                from: i['from'] as String,
                to: i['to'] as String,
                amount: _int(i['amount']),
                confirmed: _int(i['confirmed']),
                pending: _int(i['pending']),
                mayRecord: i['may_record'] == true,
                mayConfirm: i['may_confirm'] == true,
              ),
        ],
        recorded: [
          for (final p in ((j['recorded'] as List?) ?? const []).map(_map))
            GroupPayment.fromJson(p),
        ],
        me: j['me'] as String?,
        groupName: j['group_name'] as String?,
        tripName: j['trip_name'] as String?,
        people: {
          for (final p in ((j['people'] as List?) ?? const []).map(_map))
            p['id'] as String: p['name'] as String?,
        },
        expenseCount: _int(j['expense_count']),
        expenses: [
          for (final e in (j['expenses'] as List).map(_map))
            GroupExpense.fromJson(e),
        ],
        saved: saved,
      );

  final String currency;
  final int decimals;
  final bool closed;

  /// True for an admin and the trip's organiser.
  final bool iRunIt;
  final int total;
  final List<MemberBalance> balances;
  final List<SuggestedPayment> payments;

  /// False when the plan is valid but may not be the shortest.
  final bool fewestProven;
  final List<GroupExpense> expenses;
  final int expenseCount;

  /// True when this is the copy kept on the phone.
  final bool saved;

  /// What closing compares with, so nobody closes something they did not see.
  final int version;

  /// The payments to make once closed.
  final List<PlanItem> plan;
  final List<GroupPayment> recorded;

  /// For somebody who left the group and can no longer open it.
  final String? me;
  final String? groupName;
  final String? tripName;
  final Map<String, String?> people;

  bool get settled => closed && balances.every((b) => b.net == 0);
}

/// My balance in one ledger, for the group screen.
class LedgerSummary {
  const LedgerSummary({
    required this.currency,
    required this.decimals,
    required this.total,
    required this.myNet,
    this.tripId,
  });

  factory LedgerSummary.fromJson(Map<String, dynamic> j) => LedgerSummary(
    tripId: j['trip_id'] as String?,
    currency: j['currency'] as String,
    decimals: _int(j['decimals']),
    total: _int(j['total']),
    myNet: _int(j['my_net']),
  );

  /// Null for the group's general costs.
  final String? tripId;
  final String currency;
  final int decimals;
  final int total;
  final int myNet;
}
