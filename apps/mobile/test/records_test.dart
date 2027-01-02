import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:koooi/features/diary/records.dart';
import 'package:material_ui/material_ui.dart';

import 'account_test.dart' show FakeAuth;
import 'conditions_test.dart' show FakeConditionsApi;
import 'sync_test.dart' show FakeDiaryApi;
import 'test_app.dart';

void main() {
  late FakeDiaryApi api;
  setUp(() {
    api = FakeDiaryApi()
      ..records = {
        'records': [
          {
            'slug': 'king',
            'name': 'Kingfish',
            'longest': {
              'catch_id': 'srv-long',
              'value': 745,
              'caught_at': '2026-12-01T06:00:00+00:00',
            },
            'heaviest': {
              'catch_id': 'srv-gone',
              'value': 2450,
              'caught_at': '2026-12-02T06:00:00+00:00',
            },
          },
          {
            'slug': 'ray',
            'name': 'Ray',
            'longest': null,
            'heaviest': {
              'catch_id': 'srv-ray',
              'value': 50,
              'caught_at': '2026-12-03T06:00:00+00:00',
            },
          },
        ],
      };
  });

  CatchDraftsCompanion row(
    String species, {
    String? serverId,
    String state = 'synced',
    String? bait,
  }) => CatchDraftsCompanion.insert(
    caughtAt: DateTime(2026, 12, 1, 10),
    createdAt: DateTime(2026, 12, 1, 10),
    speciesId: Value(species),
    speciesName: Value(species),
    ownerId: const Value('u1'),
    clientUuid: Value('uuid-$species-$serverId'),
    serverId: Value(serverId),
    syncState: Value(state),
    bait: Value(bait),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<LocalDb> open(
    WidgetTester tester, {
    String locale = 'en',
    bool signedIn = true,
    bool flag = true,
  }) async {
    final db = await pumpKoooi(
      tester,
      locale: locale,
      overrides: [
        if (signedIn)
          authRepositoryProvider.overrideWithValue(
            FakeAuth(
              user: const AuthUser(id: 'u1', email: 'a@example.test'),
            ),
          ),
        diaryApiProvider.overrideWithValue(api),
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({if (flag) 'diary.records', 'community.posts'}),
        ),
      ],
      seed: (db) async {
        await db.addDraft(
          row('king', serverId: 'srv-long', bait: 'Live sardine'),
        );
      },
    );
    GoRouter.of(tester.element(find.byType(Navigator).first)).push('/diary');
    await settle(tester);
    await tester.tap(find.byType(Tab).last);
    await settle(tester);
    return db;
  }

  testWidgets('longest and heaviest, and the catch behind them', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Personal records'), findsOneWidget);
    expect(find.text('Personal bests', skipOffstage: false), findsNothing);
    expect(find.text('74.5 cm'), findsOneWidget);
    expect(find.text('2.45 kg'), findsOneWidget);
    expect(find.text('0.05 kg'), findsOneWidget);
    expect(find.byKey(const Key('longest-ray')), findsNothing);

    await tester.tap(find.byKey(const Key('longest-king')));
    await settle(tester);
    final sheet = find.byKey(const Key('recordSheet'));
    Finder inSheet(Finder f) => find.descendant(of: sheet, matching: f);
    expect(inSheet(find.text('Longest: 74.5 cm')), findsOneWidget);
    expect(inSheet(find.textContaining('Live sardine')), findsOneWidget);
    expect(inSheet(find.text('Share')), findsOneWidget);
    // Nothing is deleted from a record.
    expect(inSheet(find.text('Delete')), findsNothing);
  });

  testWidgets('a record whose catch is not on this phone says so', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('heaviest-king')));
    await settle(tester);
    expect(find.textContaining("isn't on this phone yet"), findsOneWidget);
  });

  testWidgets('offline keeps the last records; a waiting catch is noted', (
    tester,
  ) async {
    final db = await open(tester);
    expect(find.textContaining('Offline.'), findsNothing);
    api.offline = true;
    await db.addDraft(row('ray', state: 'pending'));
    ProviderScope.containerOf(tester.element(find.byKey(const Key('records'))))
        .invalidate(recordsProvider);
    await settle(tester);
    expect(find.textContaining('Offline.'), findsOneWidget);
    expect(find.text('74.5 cm'), findsOneWidget);
    expect(find.textContaining('waiting to sync'), findsOneWidget);
  });

  testWidgets('no records yet, and a failed load that is tried again', (
    tester,
  ) async {
    final full = api.records;
    api
      ..records = {'records': <Map<String, dynamic>>[]}
      ..offline = true;
    await open(tester);
    expect(find.text("Couldn't load your records."), findsOneWidget);
    api.offline = false;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.textContaining('Add a length or weight'), findsOneWidget);
    // A finished sync asks again.
    api.records = full;
    await tester.tap(find.byKey(const Key('syncNow')));
    await settle(tester);
    expect(find.text('74.5 cm'), findsOneWidget);
  });

  testWidgets('flag off or guest: the old bests stay', (tester) async {
    await open(tester, flag: false);
    expect(find.byKey(const Key('records')), findsNothing);
  });

  testWidgets('guests keep the sample bests', (tester) async {
    await open(tester, signedIn: false);
    expect(find.byKey(const Key('records')), findsNothing);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('fits with large type in $locale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, locale: locale);
      expect(find.byKey(const Key('records')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
