import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/groups_api.dart';
import 'package:koooi/features/groups/group_ui.dart';
import 'package:koooi/features/groups/ledger_csv.dart';
import 'package:koooi/l10n/generated/app_localizations.dart';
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
  meetingPoint: 'Marina gate 3',
  answers: const {'m2': TripAnswer.going, 'm3': TripAnswer.declined},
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

void main() {
  late FakeGroupsApi api;
  String? csv;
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
    overrides: [
      ..._signedIn(api, expenses: expenses),
      shareCsvProvider.overrideWithValue((c) async => csv = c),
    ],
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

  testWidgets('the trip page: where, who, and my answer', (tester) async {
    await show(tester);
    expect(find.text('Marina gate 3'), findsOneWidget);
    expect(find.text('Coming: Babu'), findsOneWidget);
    expect(find.text('Not coming: Carl'), findsOneWidget);
    expect(find.text('No answer yet: Anas (you)'), findsOneWidget);
    await tap(tester, 'answer-me-maybe');
    expect(api.calls, ['answer null maybe']);
    // Only the organiser or an admin answers for others.
    expect(find.byKey(const Key('answerOthers')), findsNothing);
  });

  testWidgets('an admin answers for a friend without an account', (
    tester,
  ) async {
    api = FakeGroupsApi(trips: [_trip]);
    await show(tester);
    await tap(tester, 'answerOthers');
    await tap(tester, 'answer-m3-going');
    expect(api.calls, ['answer m3 going']);
    expect(find.byKey(const Key('answer-m2-going')), findsNothing);
  });

  testWidgets('what to bring: add, tick, who, remove', (tester) async {
    api.items = const [(id: 'i1', label: 'Ice', memberId: null, done: false)];
    await show(tester);
    await tap(tester, 'itemAdd');
    await tester.enterText(find.byType(TextField), 'Net');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tap(tester, 'item-i1');
    await tap(tester, 'itemMore-i1');
    await tap(tester, 'brings-m2');
    await tap(tester, 'itemMore-i1');
    await tap(tester, 'itemDelete');
    expect(api.calls, [
      'item null Net null false',
      'item i1 Ice null true',
      'item i1 Ice m2 false',
      'remove item i1',
    ]);
  });

  testWidgets('who is not coming is not charged unless ticked', (tester) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Fuel');
    await type(tester, 'spendAmount', '90');
    await tap(tester, 'spendSave');
    expect(api.sentExpense!.splits, {'me': 1, 'm2': 1});
  });

  testWidgets('save a split, use it, delete it', (tester) async {
    await show(tester);
    await tap(tester, 'addExpense');
    await type(tester, 'spendWhat', 'Fuel');
    await type(tester, 'spendAmount', '90');
    await tap(tester, 'split-shares');
    await type(tester, 'value-m2', '2');
    await tap(tester, 'splitSave');
    await tester.enterText(find.byType(TextField).last, 'Boat owner');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await tester.pumpAndSettle();
    expect(api.calls, ['split Boat owner shares']);
    await tap(tester, 'split-equal');
    await tap(tester, 'in-me');
    await tap(tester, 'saved-s1');
    await tap(tester, 'spendSave');
    expect(api.sentExpense!.method, SplitMethod.shares);
    expect(api.sentExpense!.splits, {'me': 1, 'm2': 2});
  });

  testWidgets('search by words, person or category; export', (tester) async {
    final one = _book().expenses.single;
    api.book = GroupLedger(
      currency: 'AED',
      decimals: 2,
      balances: _book().balances,
      expenseCount: 6,
      expenses: [
        one,
        for (var i = 0; i < 5; i++)
          GroupExpense(
            id: 'x$i',
            createdBy: 'm2',
            version: 1,
            shares: const {'me': 100},
            input: ExpenseInput(
              description: 'Snack $i',
              category: 'food',
              spentOn: DateTime(2026, 12, 12),
              amount: 100,
              method: SplitMethod.equal,
              payers: const {'me': 100},
              splits: const {'me': 1},
            ),
          ),
      ],
    );
    await show(tester);
    await type(tester, 'spendSearch', 'babu');
    expect(find.byKey(const Key('expense-e1')), findsOneWidget);
    expect(find.byKey(const Key('expense-x0')), findsNothing);
    await type(tester, 'spendSearch', 'nothing like it');
    expect(find.text('Nothing found.'), findsOneWidget);
    await tap(tester, 'ledgerExport');
    // The export has everything, whatever is being searched.
    expect('\n'.allMatches(csv!).length, 8);
    expect(csv, contains('2026-12-12,Boat hire,Boat,300.00,Babu 300.00,'));
  });

  test('the spreadsheet never runs what somebody typed', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    final csv = ledgerCsv(
      l,
      GroupLedger(
        currency: 'AED',
        decimals: 2,
        balances: const [(memberId: 'a', paid: 0, share: 500, net: -500)],
        expenses: [
          GroupExpense(
            id: 'e',
            createdBy: 'a',
            version: 1,
            shares: const {'a': 500},
            input: ExpenseInput(
              description: '=HYPERLINK("http://x")',
              category: 'food',
              spentOn: DateTime(2026, 12, 12),
              amount: 500,
              method: SplitMethod.equal,
              payers: const {'a': 500},
              splits: const {'a': 1},
              note: 'one, "two"',
              refund: true,
            ),
          ),
        ],
      ),
      name: (_) => '+Anas',
      category: (c) => c,
    );
    expect(csv, contains('"\'=HYPERLINK(""http://x"")"'));
    expect(csv, contains(",'+Anas,"));
    expect(csv, contains('"one, ""two"""'));
    expect(csv, contains(',-5.00,'));
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('the trip page fits a small phone in $locale', (tester) async {
      api = FakeGroupsApi(trips: [_trip])
        ..items = const [(id: 'i1', label: 'Ice', memberId: 'm2', done: true)]
        ..splits = const [
          (
            id: 's1',
            name: 'A long name for it',
            method: SplitMethod.shares,
            splits: {'me': 2},
          ),
        ]
        ..book = _book();
      await show(tester, locale: locale);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      await tap(tester, 'answerOthers');
      await tap(tester, 'itemMore-i1');
      await tap(tester, 'brings-m3');
      await tap(tester, 'addExpense');
      await tap(tester, 'saved-s1');
      await tap(tester, 'splitSave');
      expect(tester.takeException(), isNull);
    });
  }
}
