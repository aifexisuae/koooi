import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:koooi/features/diary/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'account_test.dart' show FakeAuth;
import 'conditions_test.dart' show FakeConditionsApi;
import 'sync_test.dart' show FakeDiaryApi;
import 'test_app.dart';

Map<String, dynamic> _fish(
  String slug,
  String name, {
  int count = 0,
  int? g,
  int? mm,
}) => {
  'slug': slug,
  'name': name,
  'malayalam_name': 'മീൻ',
  'scientific_name': 'Genus $slug',
  'habitat': 'marine',
  'release_advised': slug == 'ray',
  'count': count,
  'first_at': count > 0 ? '2026-12-01T06:00:00+00:00' : null,
  'last_at': count > 0 ? '2026-12-05T06:00:00+00:00' : null,
  'best_g': g,
  'best_mm': mm,
  'photo_path': null,
};

Map<String, dynamic> _answer(List<Map<String, dynamic>> fish, {int lost = 0}) =>
    {
      'region': null,
      'total': fish.length,
      'caught': fish.where((f) => (f['count'] as int) > 0).length,
      'without_place': lost,
      'regions': [
        {'code': 'IN-KL', 'name': 'Kerala'},
      ],
      'species': fish,
    };

void main() {
  late FakeDiaryApi api;
  setUp(() {
    api = FakeDiaryApi()
      ..collections[''] = _answer([
        _fish('king', 'Kingfish', count: 2, g: 2500, mm: 740),
        _fish('ray', 'Ray'),
        _fish('snapper', 'Snapper'),
      ], lost: 1)
      ..collections['IN-KL'] = _answer([
        _fish('king', 'Kingfish'),
        _fish('ray', 'Ray'),
      ], lost: 1);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<LocalDb> open(
    WidgetTester tester, {
    String locale = 'en',
    String tab = 'Collection',
    bool signedIn = true,
    bool flag = true,
    Future<void> Function(LocalDb)? seed,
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
          FakeConditionsApi({if (flag) 'diary.collection'}),
        ),
      ],
      seed: seed,
    );
    GoRouter.of(tester.element(find.byType(Navigator).first)).push('/diary');
    await settle(tester);
    if (flag) {
      await tester.tap(find.text(tab));
      await settle(tester);
    }
    return db;
  }

  testWidgets('no Collection tab while the flag is off', (tester) async {
    await open(tester, flag: false);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Collection'), findsNothing);
  });

  testWidgets('guests are asked to sign in', (tester) async {
    await open(tester, signedIn: false);
    expect(find.text('Sign in to start your fish collection'), findsOneWidget);
    expect(api.collectionsAsked, isEmpty);
  });

  testWidgets('progress, filters, search and region', (tester) async {
    await open(tester);
    expect(find.text('1 of 3 fish caught'), findsOneWidget);
    expect(find.text('2 catches'), findsOneWidget);
    expect(find.textContaining('has no place'), findsNothing);

    await tester.tap(find.byKey(const Key('collectionShowcaught')));
    await settle(tester);
    expect(find.byKey(const Key('fish-king')), findsOneWidget);
    expect(find.byKey(const Key('fish-ray')), findsNothing);
    await tester.tap(find.byKey(const Key('collectionShownotCaught')));
    await settle(tester);
    expect(find.byKey(const Key('fish-king')), findsNothing);
    expect(find.byKey(const Key('fish-ray')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('collectionSearch')), 'SNAP');
    await settle(tester);
    expect(find.byKey(const Key('fish-snapper')), findsOneWidget);
    expect(find.byKey(const Key('fish-ray')), findsNothing);

    // The search text and what it hides survive a change of region.
    await tester.tap(find.byKey(const Key('collectionRegionIN-KL')));
    await settle(tester);
    expect(find.text('0 of 2 fish caught'), findsOneWidget);
    expect(find.textContaining('1 catch has no place'), findsOneWidget);
    expect(find.text('SNAP'), findsOneWidget);
    expect(find.text('No fish match.'), findsOneWidget);
    expect(api.collectionsAsked.last, 'IN-KL');
  });

  testWidgets('a fish opens its details', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('fish-king')));
    await settle(tester);
    expect(find.text('74 cm'), findsOneWidget);
    expect(find.text('2.5 kg'), findsOneWidget);
    expect(find.text('First catch'), findsOneWidget);
    expect(find.text('Sea'), findsOneWidget);
  });

  testWidgets('offline shows the last answer, and a catch still waiting', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('Offline.'), findsNothing);
    api.offline = true;
    // A new catch is on the phone only, so the server's count stands.
    final element = tester.element(find.byKey(const Key('collection')));
    final container = ProviderScope.containerOf(element);
    await container
        .read(localDbProvider)
        .addDraft(
          CatchDraftsCompanion.insert(
            caughtAt: DateTime(2026, 12, 7),
            speciesId: const Value('ray'),
            ownerId: const Value('u1'),
            syncState: const Value('pending'),
            createdAt: DateTime(2026, 12, 7),
          ),
        );
    container.invalidate(collectionProvider);
    await settle(tester);
    expect(find.textContaining('Offline.'), findsOneWidget);
    expect(find.text('1 of 3 fish caught'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('fish-ray')),
        matching: find.text('Waiting to sync'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a finished sync asks the server again', (tester) async {
    await open(tester);
    final before = api.collectionsAsked.length;
    await tester.tap(find.byKey(const Key('syncNow')));
    await settle(tester);
    expect(api.collectionsAsked.length, greaterThan(before));
  });

  testWidgets('nothing saved and offline: try again', (tester) async {
    api.offline = true;
    await open(tester);
    expect(find.text("Couldn't load your collection"), findsOneWidget);
    api.offline = false;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('1 of 3 fish caught'), findsOneWidget);
  });

  for (final (locale, tab) in [
    ('ml', 'ശേഖരം'),
    ('hi', 'संग्रह'),
    ('ar', 'المجموعة'),
  ]) {
    testWidgets('fits with large type in $locale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, locale: locale, tab: tab);
      expect(find.byKey(const Key('collectionProgress')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
