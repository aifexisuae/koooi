import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/gear_api.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// In-memory gear profile. Ownership, health and status rules are worked
/// out and tested on the server (supabase/tests/040 and 041); this fake
/// returns what the server would.
class FakeGearApi implements GearApi {
  FakeGearApi({List<GearItem>? gear, List<UpkeepItem>? upkeep})
    : gear = gear ?? [],
      upkeepRows = upkeep ?? [];

  final List<GearItem> gear;
  final List<UpkeepItem> upkeepRows;
  final saved = <GearDraft>[];
  final lines = <(String, String, String?, double?)>[];
  final tasks = <(String, String, int?, int?)>[];
  final done = <String>[];
  GearSuggestion? suggestion;
  ScanProblem? refuse;

  @override
  Future<List<GearItem>> myGear() async => List.of(gear);

  @override
  Future<List<UpkeepItem>> upkeep() async => List.of(upkeepRows);

  @override
  Future<String> saveItem(GearDraft draft, {String? id}) async {
    saved.add(draft);
    final newId = id ?? 'g${gear.length + 1}';
    gear.add(
      GearItem(
        id: newId,
        name: draft.name,
        category: draft.category,
        brand: draft.brand,
        model: draft.model,
        series: draft.series,
        specs: draft.specs,
      ),
    );
    return newId;
  }

  @override
  Future<void> deleteItem(String id) async =>
      gear.removeWhere((g) => g.id == id);

  @override
  Future<void> logLineChange(
    String gearItemId, {
    required String type,
    String? brand,
    double? strengthLb,
    DateTime? spooledAt,
  }) async => lines.add((gearItemId, type, brand, strengthLb));

  @override
  Future<void> addTask(
    String gearItemId,
    String task, {
    int? intervalDays,
    int? intervalSessions,
  }) async => tasks.add((gearItemId, task, intervalDays, intervalSessions));

  @override
  Future<void> markDone(String taskId) async => done.add(taskId);

  @override
  Future<GearSuggestion> scan(Uint8List image, String mimeType) async {
    if (refuse != null) throw ScanException(refuse!);
    return suggestion!;
  }
}

/// A 1x1 PNG so the photo previews decode.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

final _reel = GearItem(
  id: 'reel1',
  name: 'Shimano Stradic 4000',
  category: 'reel',
  brand: 'Shimano',
  model: 'Stradic FL',
  series: '4000',
  specs: const {'gear_ratio': '6.0:1'},
  purchasedAt: DateTime(2021, 1, 10),
  pricePaid: 8500,
  maintenanceCount: 1,
  dueSoonCount: 1,
  status: GearStatus.soon,
  line: LineInfo(
    id: 'line1',
    brand: 'Daiwa J-Braid',
    type: 'braid',
    strengthLb: 20,
    spooledAt: DateTime(2026, 6, 14),
    sessionsSince: 12,
    daysSince: 176,
    intervalSessions: 15,
    intervalDays: 365,
    healthPct: 80,
    status: GearStatus.soon,
  ),
);

const _rod = GearItem(
  id: 'rod1',
  name: 'Daiwa Crossfire 702M',
  category: 'rod',
  brand: 'Daiwa',
);

final _upkeep = [
  UpkeepItem(
    id: 't1',
    isLine: false,
    gearItemId: 'reel1',
    gearName: 'Shimano Stradic 4000',
    category: 'reel',
    task: 'Clean and grease',
    intervalDays: 90,
    lastDoneAt: DateTime(2026, 8, 1),
    daysLeft: -45,
    status: GearStatus.overdue,
  ),
  const UpkeepItem(
    id: 'line1',
    isLine: true,
    gearItemId: 'reel1',
    gearName: 'Shimano Stradic 4000',
    category: 'reel',
    intervalDays: 365,
    intervalSessions: 15,
    sessionsSince: 12,
    daysLeft: 189,
    sessionsLeft: 3,
    status: GearStatus.soon,
  ),
];

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeGearApi> open(
    WidgetTester tester, {
    FakeGearApi? api,
    bool scanOn = false,
    String locale = 'en',
    bool cameraRefused = false,
  }) async {
    final fake =
        api ?? FakeGearApi(gear: [_reel, _rod], upkeep: List.of(_upkeep));
    await pumpKoooi(
      tester,
      locale: locale,
      route: '/gear',
      overrides: [
        gearApiProvider.overrideWithValue(fake),
        signedInUidProvider.overrideWithValue('u1'),
        enabledFlagsProvider.overrideWith(
          (ref) async => scanOn ? {'gear.ai_scan'} : <String>{},
        ),
        gearPhotoPickerProvider.overrideWithValue(
          ({required camera}) async => cameraRefused
              ? throw Exception('camera_access_denied')
              : (bytes: _png, mimeType: 'image/png'),
        ),
      ],
    );
    await settle(tester);
    return fake;
  }

  testWidgets('gear grouped by type with status and line health', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('MY TACKLE BOX · 2 ITEMS'), findsOneWidget);
    expect(find.text('REELS'), findsOneWidget);
    expect(find.text('RODS'), findsOneWidget);
    expect(find.text('Line due soon'), findsOneWidget);
    // Scan is behind gear.ai_scan, off here.
    expect(find.byKey(const Key('scanGear')), findsNothing);

    await tester.tap(find.byKey(const Key('gear-reel1')));
    await settle(tester);
    expect(find.byKey(const Key('lineTracker-reel1')), findsOneWidget);
    expect(find.text('Daiwa J-Braid'), findsOneWidget);
    expect(find.text('Braid 20 lb'), findsOneWidget);
    expect(find.text('80% used'), findsOneWidget);
    expect(find.text('Gear ratio'), findsOneWidget);
    expect(find.text('1 upkeep task'), findsOneWidget);
  });

  testWidgets('changed today logs new line on the reel', (tester) async {
    final api = await open(tester);
    await tester.tap(find.byKey(const Key('gear-reel1')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('changeLine-reel1')));
    await settle(tester);
    expect(find.text('New line on Shimano Stradic 4000'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('lineStrength')), '30');
    await tester.tap(find.byKey(const Key('saveLine')));
    await settle(tester);
    expect(api.lines.single, ('reel1', 'braid', 'Daiwa J-Braid', 30.0));
  });

  testWidgets('upkeep sorted with mark done and add task', (tester) async {
    final api = await open(tester);
    await tester.tap(find.text('Upkeep'));
    await settle(tester);
    expect(find.text('OVERDUE · 1'), findsOneWidget);
    expect(find.text('DUE SOON · 1'), findsOneWidget);
    expect(find.text('45 days late'), findsOneWidget);
    expect(find.text('Replace fishing line'), findsOneWidget);
    expect(find.text('3 trips left'), findsOneWidget);

    await tester.tap(find.byKey(const Key('done-t1')));
    await settle(tester);
    expect(api.done, ['t1']);

    await tester.tap(find.byKey(const Key('filter-overdue')));
    await settle(tester);
    expect(find.text('Replace fishing line'), findsNothing);

    // Add a task from the gear card.
    await tester.tap(find.text('Gear'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('gear-rod1')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('addTask-rod1')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('taskName')), 'Check guides');
    await tester.tap(find.byKey(const Key('saveTask')));
    await settle(tester);
    expect(find.text('Set days, trips or both.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('taskTrips')), '5');
    await tester.tap(find.byKey(const Key('saveTask')));
    await settle(tester);
    expect(api.tasks.single, ('rod1', 'Check guides', null, 5));
  });

  testWidgets('add gear by hand', (tester) async {
    final api = await open(tester, api: FakeGearApi());
    expect(find.text('Your tackle box is empty'), findsOneWidget);
    await tester.tap(find.byKey(const Key('addGear')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('saveGear')));
    await settle(tester);
    expect(find.text('Give it a name.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('gear-name')),
      'Penn Squall 30',
    );
    await tester.enterText(find.byKey(const Key('gear-brand')), 'Penn');
    await tester.tap(find.byKey(const Key('saveGear')));
    await settle(tester);
    expect(api.saved.single.name, 'Penn Squall 30');
    expect(api.saved.single.category, 'reel');
    expect(find.text('Penn Squall 30'), findsOneWidget);
  });

  testWidgets('scan fills the form with AI marks; edits drop the mark', (
    tester,
  ) async {
    final api = await open(tester, api: FakeGearApi(), scanOn: true);
    api.suggestion = const GearSuggestion(
      name: 'Shimano Stradic FL 4000',
      brand: 'Shimano',
      model: 'Stradic FL',
      series: '4000',
      category: 'reel',
      confidence: 0.95,
      specs: {'gear_ratio': '6.0:1'},
    );
    await tester.tap(find.byKey(const Key('scanGear')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    expect(find.text('✦ AI identified'), findsOneWidget);
    expect(find.text('Reel · 95% sure'), findsOneWidget);
    // Name, type, brand, model, series and one spec carry the mark.
    expect(find.text('✦ AI'), findsNWidgets(6));
    await tester.enterText(find.byKey(const Key('gear-model')), 'Stradic');
    await tester.pump();
    expect(find.text('✦ AI'), findsNWidgets(5));

    await tester.ensureVisible(find.byKey(const Key('saveGear')));
    await tester.tap(find.byKey(const Key('saveGear')));
    await settle(tester);
    final d = api.saved.single;
    expect((d.brand, d.model, d.series), ('Shimano', 'Stradic', '4000'));
    expect(d.specs, {'gear_ratio': '6.0:1'});
    // Back on the list.
    expect(find.text('MY TACKLE BOX · 1 ITEM'), findsOneWidget);
  });

  testWidgets('scan refused explains and offers adding by hand', (
    tester,
  ) async {
    final api = await open(tester, api: FakeGearApi(), scanOn: true);
    api.refuse = ScanProblem.quota;
    await tester.tap(find.byKey(const Key('scanGear')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    expect(
      find.text("You have used today's scans. Try again tomorrow."),
      findsOneWidget,
    );
    expect(find.byKey(const Key('addByHand')), findsOneWidget);
  });

  testWidgets('a refused camera says so', (tester) async {
    await open(tester, api: FakeGearApi(), scanOn: true, cameraRefused: true);
    await tester.tap(find.byKey(const Key('scanGear')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    expect(find.textContaining("Couldn't open the camera"), findsOneWidget);
    expect(find.byKey(const Key('addByHand')), findsOneWidget);
  });

  testWidgets('Arabic lays out right to left with translated labels', (
    tester,
  ) async {
    await open(tester, locale: 'ar');
    expect(find.text('البكرات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('البكرات'))),
      TextDirection.rtl,
    );
  });
}
