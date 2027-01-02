import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/groups_api.dart';
import 'package:koooi/features/groups/group_ui.dart';
import 'package:koooi/l10n/generated/app_localizations.dart';
import 'package:koooi/ui/money.dart';
import 'package:material_ui/material_ui.dart';

import 'groups_test.dart' show FakeGroupsApi;
import 'test_app.dart';

List<Override> _signedIn(FakeGroupsApi api, {bool expenses = true}) => [
  groupsApiProvider.overrideWithValue(api),
  signedInUidProvider.overrideWithValue('u1'),
  enabledFlagsProvider.overrideWith(
    (ref) async => {groupsFlag, if (expenses) expensesFlag},
  ),
];

final _trip = GroupTrip(
  id: 't1',
  name: 'Kingfish morning',
  startsAt: DateTime.utc(2026, 12, 12),
  timeZone: 'Asia/Kolkata',
  version: 3,
  organiserId: 'm2',
  memberIds: const ['me', 'm2', 'm3'],
);

GroupLedger _book({
  bool closed = false,
  bool iRunIt = false,
  bool saved = false,
  String createdBy = 'm2',
  List<ExpenseFlag> flags = const [],
}) => GroupLedger(
  currency: 'AED',
  decimals: 2,
  closed: closed,
  iRunIt: iRunIt,
  saved: saved,
  total: 30000,
  expenseCount: 1,
  balances: const [
    (memberId: 'm2', paid: 30000, share: 10000, net: 20000),
    (memberId: 'me', paid: 0, share: 10000, net: -10000),
    (memberId: 'm3', paid: 0, share: 10000, net: -10000),
  ],
  payments: const [
    (from: 'me', to: 'm2', amount: 10000),
    (from: 'm3', to: 'm2', amount: 10000),
  ],
  expenses: [
    GroupExpense(
      id: 'e1',
      createdBy: createdBy,
      version: 2,
      shares: const {'me': 10000, 'm2': 10000, 'm3': 10000},
      flags: flags,
      input: ExpenseInput(
        description: 'Boat hire',
        category: 'boat',
        spentOn: DateTime(2026, 12, 12),
        amount: 30000,
        method: SplitMethod.equal,
        payers: const {'m2': 30000},
        splits: const {'me': 1, 'm2': 1, 'm3': 1},
      ),
    ),
  ],
);

GroupLedger _closed({
  bool iRunIt = false,
  List<GroupPayment> recorded = const [],
  int confirmed = 0,
  int pending = 0,
}) => GroupLedger(
  currency: 'AED',
  decimals: 2,
  closed: true,
  iRunIt: iRunIt,
  total: 30000,
  me: 'me',
  groupName: 'Dawn crew',
  tripName: 'Kingfish morning',
  people: const {'me': 'Anas', 'm2': 'Babu'},
  balances: [(memberId: 'me', paid: 0, share: 10000, net: confirmed - 10000)],
  plan: [
    (
      id: 'i1',
      from: 'me',
      to: 'm2',
      amount: 10000,
      confirmed: confirmed,
      pending: pending,
      mayRecord: true,
      mayConfirm: false,
    ),
  ],
  recorded: recorded,
);

GroupPayment _paid(
  PaymentState state, {
  bool mayConfirm = false,
  bool mayCancel = false,
}) => GroupPayment(
  id: 'p1',
  from: mayConfirm ? 'm2' : 'me',
  to: mayConfirm ? 'me' : 'm2',
  amount: 4000,
  paidOn: DateTime(2026, 12, 13),
  method: PaymentMethod.cash,
  state: state,
  mayConfirm: mayConfirm,
  mayCancel: mayCancel,
);

void main() {
  late FakeGroupsApi api;
  setUp(() => api = FakeGroupsApi(admin: false, trips: [_trip]));

  Future<void> show(
    WidgetTester tester, {
    String route = '/groups/g1/trips/t1',
    String locale = 'en',
    bool expenses = true,
  }) => pumpKoooi(
    tester,
    locale: locale,
    route: route,
    overrides: _signedIn(api, expenses: expenses),
  );

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    final f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.enterText(f, text);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  // The list is lazy: look for text further down too.
  Future<void> sees(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.textContaining(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }

  testWidgets('flag off: no expenses anywhere', (tester) async {
    await show(tester, route: '/groups/g1', expenses: false);
    expect(find.byKey(const Key('generalExpenses')), findsNothing);
  });

  testWidgets('group: my balance per trip, and a warning when leaving', (
    tester,
  ) async {
    api.mine = const [
      LedgerSummary(
        tripId: 't1',
        currency: 'AED',
        decimals: 2,
        total: 30000,
        myNet: -10000,
      ),
    ];
    await show(tester, route: '/groups/g1');
    await sees(tester, 'You owe \u2066AED 100.00\u2069');
    await tap(tester, 'generalExpenses');
    expect(find.text('General expenses'), findsOneWidget);
  });

  testWidgets('a trip shows my balance, who pays whom and everyone', (
    tester,
  ) async {
    api.book = _book();
    await show(tester);
    expect(find.text('You owe \u2066AED 100.00\u2069'), findsOneWidget);
    expect(find.text('You pay Babu'), findsOneWidget);
    await sees(tester, 'never borrowed from');
    await sees(tester, 'gets back \u2066AED 200.00');
    await sees(tester, 'Boat hire');
  });

  testWidgets('add: equal split, shares shown, same key when sent again', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await tap(tester, 'spendSave');
    expect(find.text('Say what it was for.'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await type(tester, 'spendWhat', 'Fuel');
    await type(tester, 'spendAmount', '90');
    expect(find.text('\u2066AED 30.00\u2069'), findsWidgets);
    api.refuse = GroupProblem.limit;
    await tap(tester, 'spendSave');
    expect(api.keys, hasLength(1));
    api.refuse = null;
    await tap(tester, 'spendSave');
    expect(api.keys.toSet(), hasLength(1));
    expect(api.calls.last, 'expense t1 Fuel');
    final sent = api.sentExpense!;
    expect(sent.amount, 9000);
    expect(sent.payers, {'me': 9000});
    expect(sent.splits, {'me': 1, 'm2': 1, 'm3': 1});
  });

  testWidgets('several payers and amounts must add up', (tester) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Food');
    await type(tester, 'spendAmount', '100');
    await tap(tester, 'spendSeveral');
    await type(tester, 'paid-me', '60');
    await tap(tester, 'spendSave');
    expect(
      find.text('What people paid must add up to the amount.'),
      findsOneWidget,
    );
    await type(tester, 'paid-m2', '40');
    await tap(tester, 'split-exact');
    await tap(tester, 'in-m3');
    await type(tester, 'value-me', '70');
    await type(tester, 'value-m2', '20');
    await tap(tester, 'spendSave');
    expect(find.textContaining('Left: \u2066AED 10.00'), findsOneWidget);
    await type(tester, 'value-m2', '30');
    await tap(tester, 'spendSave');
    expect(api.sentExpense!.payers, {'me': 6000, 'm2': 4000});
    expect(api.sentExpense!.splits, {'me': 7000, 'm2': 3000});
  });

  testWidgets('percentages are sent in hundredths and must make 100', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Ice');
    await type(tester, 'spendAmount', '10');
    await tap(tester, 'split-percent');
    await type(tester, 'value-me', '33.34');
    await type(tester, 'value-m2', '33.33');
    await type(tester, 'value-m3', '33');
    await tap(tester, 'spendSave');
    expect(find.text('The percentages must add up to 100.'), findsOneWidget);
    await type(tester, 'value-m3', '33.33');
    await tap(tester, 'spendSave');
    expect(api.sentExpense!.splits, {'me': 3334, 'm2': 3333, 'm3': 3333});
  });

  testWidgets('offline: kept on the phone, then sent once with its key', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Bait');
    await type(tester, 'spendAmount', '12.5');
    api.offline = true;
    await tap(tester, 'spendSave');
    expect(find.text('Waiting to send'), findsOneWidget);
    expect(find.textContaining('Bait · \u2066AED 12.50'), findsOneWidget);
    api.offline = false;
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Waiting to send'), findsNothing);
    expect(api.calls, ['expense t1 Bait']);
    expect(api.keys.toSet(), hasLength(1));
  });

  testWidgets('a refused draft says why and can be deleted', (tester) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Bait');
    await type(tester, 'spendAmount', '12.5');
    api.offline = true;
    await tap(tester, 'spendSave');
    api
      ..offline = false
      ..refuse = GroupProblem.closed;
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Not added:'));
    await tester.pumpAndSettle();
    await tap(tester, 'draftDelete');
    expect(find.text('Waiting to send'), findsNothing);
  });

  testWidgets('someone else’s expense: no editing, but I can disagree', (
    tester,
  ) async {
    api.book = _book();
    await show(tester);
    await tap(tester, 'expense-e1');
    expect(find.byKey(const Key('expenseEdit')), findsNothing);
    await tap(tester, 'expenseFlag');
    await tester.enterText(find.byType(TextField), 'no');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Write at least 3 characters.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'I was not there');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(api.calls, ['flag e1 I was not there']);
  });

  testWidgets('my own objection: take it back in one tap', (tester) async {
    api.book = _book(
      flags: const [(id: 'f1', memberId: 'me', reason: 'Too much')],
    );
    await show(tester);
    await tap(tester, 'expense-e1');
    expect(find.byKey(const Key('expenseFlag')), findsNothing);
    await tap(tester, 'settle-f1');
    expect(api.calls, ['settle f1 null']);
  });

  testWidgets('organiser settles with a note', (tester) async {
    api.book = _book(
      iRunIt: true,
      flags: const [(id: 'f1', memberId: 'm3', reason: 'Too much')],
    );
    await show(tester);
    await tap(tester, 'expense-e1');
    await tap(tester, 'settle-f1');
    await tester.enterText(find.byType(TextField), 'Agreed by phone');
    await tester.tap(find.widgetWithText(FilledButton, 'Settle'));
    await tester.pumpAndSettle();
    expect(api.calls, ['settle f1 Agreed by phone']);
  });

  testWidgets('edit: a newer change is never overwritten', (tester) async {
    api
      ..book = _book(createdBy: 'me')
      ..refuse = GroupProblem.changed;
    await show(tester);
    await tap(tester, 'expense-e1');
    await tap(tester, 'expenseEdit');
    await type(tester, 'spendAmount', '310');
    await tap(tester, 'spendSave');
    expect(api.calls, ['edit e1 v2']);
    expect(find.byKey(const Key('spendSave')), findsNothing);
    expect(find.textContaining('just changed this'), findsOneWidget);
  });

  testWidgets('delete asks first', (tester) async {
    api.book = _book(createdBy: 'me');
    await show(tester);
    await tap(tester, 'expense-e1');
    await tap(tester, 'expenseDelete');
    expect(api.calls, isEmpty);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(api.calls, ['delete e1 v2']);
  });

  testWidgets('closed: nothing to add or change', (tester) async {
    api.book = _book(closed: true, createdBy: 'me');
    await show(tester);
    expect(find.byKey(const Key('addExpense')), findsNothing);
    await tap(tester, 'expense-e1');
    expect(find.byKey(const Key('expenseEdit')), findsNothing);
    expect(find.byKey(const Key('expenseFlag')), findsNothing);
  });

  testWidgets('close: blocked by an open challenge, then asks first', (
    tester,
  ) async {
    api.book = _book(
      iRunIt: true,
      flags: const [(id: 'f1', memberId: 'm3', reason: 'Too much')],
    );
    await show(tester);
    await tap(tester, 'ledgerClose');
    expect(find.textContaining('settle every disagreement'), findsOneWidget);
    expect(api.calls, isEmpty);
  });

  testWidgets('close sends the version I saw', (tester) async {
    api.book = _book(iRunIt: true);
    await show(tester);
    await tap(tester, 'ledgerClose');
    expect(find.textContaining('2 payments settle everything'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Close the expenses'));
    await tester.pumpAndSettle();
    expect(api.calls, ['close t1 v0']);
  });

  testWidgets('members who do not run it cannot close', (tester) async {
    api.book = _book();
    await show(tester);
    await sees(tester, 'Boat hire');
    expect(find.byKey(const Key('ledgerClose')), findsNothing);
  });

  testWidgets('pay a part: not more than what is left, one key', (
    tester,
  ) async {
    api.book = _closed(confirmed: 2000);
    await show(tester);
    expect(
      find.textContaining(
        'paid \u2066AED 20.00\u2069 · left \u2066AED 80.00\u2069',
      ),
      findsOneWidget,
    );
    await tap(tester, 'plan-i1');
    expect(find.textContaining('confirms it'), findsOneWidget);
    await type(tester, 'payAmount', '80.01');
    await tap(tester, 'paySave');
    expect(find.textContaining('At most'), findsOneWidget);
    await type(tester, 'payAmount', '50');
    await tap(tester, 'method-bank');
    api.refuse = GroupProblem.failed;
    await tap(tester, 'paySave');
    api.refuse = null;
    await tap(tester, 'paySave');
    expect(api.calls.last, 'pay i1 5000 bank null');
    expect(api.keys, hasLength(2));
    expect(api.keys.toSet(), hasLength(1));
  });

  testWidgets('the receiver answers: got it', (tester) async {
    api.book = _closed(
      recorded: [_paid(PaymentState.pending, mayConfirm: true)],
    );
    await show(tester);
    expect(find.textContaining('Babu says they paid you'), findsOneWidget);
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    await tap(tester, 'payConfirm');
    expect(api.calls, ['confirm p1']);
  });

  testWidgets('the receiver answers: not received, with a reason', (
    tester,
  ) async {
    api.book = _closed(
      recorded: [_paid(PaymentState.pending, mayConfirm: true)],
    );
    await show(tester);
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    await tap(tester, 'payDispute');
    await tester.enterText(find.byType(TextField), 'Nothing came');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(api.calls, ['dispute p1 Nothing came']);
  });

  testWidgets('the payer can only take it back', (tester) async {
    api.book = _closed(
      pending: 4000,
      recorded: [_paid(PaymentState.pending, mayCancel: true)],
    );
    await show(tester);
    expect(find.text('Answer'), findsNothing);
    await tap(tester, 'payment-p1');
    expect(find.byKey(const Key('payConfirm')), findsNothing);
    await tap(tester, 'payCancel');
    expect(api.calls, ['cancel p1']);
  });

  testWidgets('reverse a confirmed payment, reopen with a reason', (
    tester,
  ) async {
    api.book = _closed(
      iRunIt: true,
      recorded: [_paid(PaymentState.confirmed, mayConfirm: true)],
    );
    await show(tester);
    await tap(tester, 'payment-p1');
    await tap(tester, 'payReverse');
    await tester.enterText(find.byType(TextField), 'It bounced');
    await tester.tap(
      find.widgetWithText(FilledButton, 'Reverse the confirmation'),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'ledgerReopen');
    await tester.enterText(find.byType(TextField), 'Forgot ice');
    await tester.tap(find.widgetWithText(FilledButton, 'Reopen the expenses'));
    await tester.pumpAndSettle();
    expect(api.calls, ['reverse p1 It bounced', 'reopen t1 Forgot ice']);
  });

  testWidgets('everything paid', (tester) async {
    api.book = _closed(confirmed: 10000);
    await show(tester);
    expect(find.text('Everyone is settled up.'), findsOneWidget);
    expect(find.textContaining('Tap to record'), findsNothing);
  });

  testWidgets('after leaving: my open money, and my part only', (tester) async {
    api
      ..gone = true
      ..book = _closed()
      ..past = const [
        PastLedger(
          groupId: 'g1',
          groupName: 'Dawn crew',
          tripId: 't1',
          tripName: 'Kingfish morning',
          currency: 'AED',
          decimals: 2,
          myNet: -10000,
        ),
      ];
    await show(tester, route: '/groups');
    await tap(tester, 'past-g1-t1');
    expect(find.textContaining('You left this group'), findsOneWidget);
    expect(find.byKey(const Key('addExpense')), findsNothing);
    expect(find.byKey(const Key('ledgerHistory')), findsNothing);
    expect(find.textContaining('You pay Babu'), findsOneWidget);
    expect(find.textContaining('Tap to record'), findsOneWidget);
  });

  testWidgets('history names people and amounts', (tester) async {
    api
      ..book = _book()
      ..events = [
        LedgerEvent(
          id: 2,
          at: DateTime.utc(2026, 12, 13),
          actor: 'm2',
          action: 'payment_confirmed',
          detail: const {'from': 'me', 'to': 'm2', 'amount': 4000},
        ),
        LedgerEvent(
          id: 1,
          at: DateTime.utc(2026, 12, 12),
          actor: 'm4',
          action: 'flag_raised',
          detail: const {'description': 'Boat hire', 'reason': 'Too much'},
        ),
      ];
    await show(tester);
    await tap(tester, 'ledgerHistory');
    expect(
      find.textContaining('Anas pays Babu · \u2066AED 40.00'),
      findsOneWidget,
    );
    expect(find.textContaining('Boat hire · Too much'), findsOneWidget);
  });

  testWidgets('the saved copy says so', (tester) async {
    api.book = _book(saved: true);
    await show(tester);
    expect(find.textContaining('last copy on your phone'), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('fits a small phone in $locale', (tester) async {
      api.book = _book(
        createdBy: 'me',
        flags: const [(id: 'f1', memberId: 'm3', reason: 'Too much')],
      );
      await show(tester, locale: locale);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      await tap(tester, 'expense-e1');
      await tap(tester, 'expenseEdit');
      await tap(tester, 'spendSeveral');
      await tap(tester, 'split-percent');
      await type(tester, 'value-m3', '50');
      await tap(tester, 'spendSave');
      expect(tester.takeException(), isNull);
    });

    testWidgets('settling fits a small phone in $locale', (tester) async {
      api.book = _closed(
        iRunIt: true,
        confirmed: 1000,
        pending: 4000,
        recorded: [_paid(PaymentState.pending, mayConfirm: true)],
      );
      await show(tester, locale: locale);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      await tap(tester, 'payment-p1');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tap(tester, 'plan-i1');
      await tap(tester, 'paySave');
      expect(api.calls, ['pay i1 5000 cash null']);
      expect(tester.takeException(), isNull);
    });
  }

  test('typed amounts', () {
    expect(parseMoney('12.5', 2), 1250);
    expect(parseMoney('12,50', 2), 1250);
    expect(parseMoney('١٢٫٥', 2), 1250);
    expect(parseMoney('१२.५०', 2), 1250);
    expect(parseMoney('1.234', 3), 1234);
    expect(parseMoney('500', 0), 500);
    for (final bad in ['', '0', '-5', '1,234', '1.2.3', 'abc']) {
      expect(parseMoney(bad, 2), isNull, reason: bad);
    }
    expect(parseMoney('5.5', 0), isNull);
    expect(moneyInput(1205, 2), '12.05');
    expect(moneyInput(7, 3), '0.007');
  });

  test('strings exist in every language', () async {
    for (final c in ['en', 'ml', 'hi', 'ar']) {
      final l = await AppLocalizations.delegate.load(Locale(c));
      expect(l.spendPays('A', 'B'), allOf(contains('A'), contains('B')));
    }
  });
}
