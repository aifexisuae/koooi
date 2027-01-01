import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/conditions_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/fish_id_api.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'conditions_test.dart'
    show FakeConditionsApi, FakeDeviceLocation, sample;
import 'test_app.dart';

class FakeFishIdApi implements FishIdApi {
  List<FishCandidate> found = const [];
  FishIdProblem? refuse;
  final photos = <String>[];

  /// When set, the answer waits for it.
  Completer<void>? gate;

  @override
  Future<List<FishCandidate>> identify(String photoPath) async {
    photos.add(photoPath);
    await gate?.future;
    if (refuse != null) throw FishIdException(refuse!);
    return found;
  }
}

Future<void> openLog(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('photo, AI suggestions, details, saved on the phone', (
    tester,
  ) async {
    final db = await pumpKoooi(tester);
    await openLog(tester);
    await tester.tap(find.text('Take photo'));
    await tester.pump();
    expect(find.text('Looking at your photo…'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Which fish is it?'), findsOneWidget);
    expect(find.textContaining('You choose the species'), findsOneWidget);
    expect(find.byKey(const Key('candidate-pearl-spot')), findsOneWidget);
    await tester.tap(find.byKey(const Key('candidate-pearl-spot')));
    await tester.pumpAndSettle();

    expect(find.text('Catch details'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('weight')), 'abc');
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a number, for example 1.5'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('weight')), '0,6');
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();

    final drafts = (await tester.runAsync(() => db.watchDrafts().first))!;
    expect(drafts, hasLength(1));
    expect(drafts.single.speciesId, 'pearl-spot');
    expect(drafts.single.weightKg, 0.6);
    expect(drafts.single.isPrivate, isTrue);
    expect(drafts.single.hasPhoto, isTrue);
    expect(drafts.single.photoPath, testPhotoPath);
    expect(
      drafts.single.photoClientUuid,
      isNull,
      reason: 'guests keep it local',
    );
    expect(find.text('On this phone'), findsOneWidget);
  });

  group('signed in', () {
    Future<FakeFishIdApi> photo(
      WidgetTester tester, {
      required FakeFishIdApi api,
    }) async {
      await pumpKoooi(
        tester,
        overrides: [
          realDataProvider.overrideWithValue(true),
          fishIdApiProvider.overrideWithValue(api),
        ],
      );
      await openLog(tester);
      expect(find.textContaining('sent to an AI service'), findsOneWidget);
      await tester.tap(find.text('Take photo'));
      await tester.pump();
      return api;
    }

    testWidgets('sends the photo and shows what came back', (tester) async {
      final api = await photo(
        tester,
        api: FakeFishIdApi()
          ..found = const [
            (slug: 'milkfish', confidence: 0.7),
            (slug: 'not-on-this-phone', confidence: 0.2),
          ],
      );
      await tester.pumpAndSettle();
      expect(api.photos, [testPhotoPath]);
      expect(find.byKey(const Key('candidate-milkfish')), findsOneWidget);
      expect(find.byKey(const Key('candidate-pearl-spot')), findsNothing);
      expect(find.text('70% match'), findsOneWidget);
      expect(find.byType(SampleBadge), findsNothing);
    });

    testWidgets('no match goes to the species list', (tester) async {
      await photo(tester, api: FakeFishIdApi());
      await tester.pumpAndSettle();
      expect(find.textContaining('No match in our fish list'), findsOneWidget);
      expect(find.text('Choose the species'), findsOneWidget);
    });

    for (final (problem, text) in [
      (FishIdProblem.off, 'not available right now'),
      (FishIdProblem.quota, "today's fish suggestions"),
      (FishIdProblem.failed, 'Could not check the photo'),
    ]) {
      testWidgets('$problem explains and never shows samples', (tester) async {
        await photo(tester, api: FakeFishIdApi()..refuse = problem);
        await tester.pumpAndSettle();
        expect(find.textContaining(text), findsOneWidget);
        expect(find.byKey(const Key('candidate-pearl-spot')), findsNothing);
      });
    }

    testWidgets('an answer after starting over is ignored', (tester) async {
      final gate = Completer<void>();
      await photo(
        tester,
        api: FakeFishIdApi()
          ..gate = gate
          ..found = const [(slug: 'milkfish', confidence: 0.7)],
      );
      await tester.tap(find.byIcon(Icons.restart_alt));
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Add a photo'), findsOneWidget);
    });
  });

  testWidgets('log without photo as an unidentified fish', (tester) async {
    final db = await pumpKoooi(tester);
    await openLog(tester);
    await tester.tap(find.text('Log without a photo'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text("I don't know"), 200);
    await tester.tap(find.text("I don't know"));
    await tester.pumpAndSettle();
    expect(find.text('Unidentified fish'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();
    final drafts = (await tester.runAsync(() => db.watchDrafts().first))!;
    expect(drafts.single.speciesId, isNull);
    expect(drafts.single.hasPhoto, isFalse);
  });

  testWidgets('drafts can be deleted after confirming', (tester) async {
    await pumpKoooi(tester);
    await openLog(tester);
    await tester.tap(find.text('Log without a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pearl spot'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete this draft?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('On this phone'), findsNothing);
  });

  testWidgets('analytics shows totals, species, moon, time of day and bests', (
    tester,
  ) async {
    await pumpKoooi(tester, route: '/diary');
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Catches by species'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Personal bests'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('analytics')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Personal bests'), findsOneWidget);
    expect(find.text('Catches by time of day'), findsOneWidget);
  });

  for (final locale in ['ml', 'hi', 'ar']) {
    testWidgets('diary and share render in $locale', (tester) async {
      await pumpKoooi(tester, locale: locale, route: '/diary');
      expect(tester.takeException(), isNull);
      await pumpKoooi(tester, locale: locale, route: '/share/c1');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('share preview shows what becomes public', (tester) async {
    await pumpKoooi(tester, route: '/share/c1');
    expect(find.text('What becomes public'), findsOneWidget);
    expect(find.text('District only: Kottayam'), findsOneWidget);
    expect(find.text('Exact spot and GPS stay private'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Publish to community'), 200);
    await tester.tap(find.text('Publish to community'));
    await tester.pumpAndSettle();
    expect(find.text('Prototype: nothing was published.'), findsOneWidget);
  });

  test('tide state at a time', () {
    final c = LiveConditions.fromJson(sample);
    expect(c.tideStateAt(DateTime(2026, 12, 7, 3, 30)), 'high');
    expect(c.tideStateAt(DateTime(2026, 12, 7, 6, 30)), 'falling');
    expect(c.tideStateAt(DateTime(2026, 12, 7, 8, 20)), 'low');
    expect(c.tideStateAt(DateTime(2026, 12, 7, 12)), 'rising');
    // Outside the forecast there is nothing to say.
    expect(c.tideStateAt(DateTime(2026, 12, 6, 12)), isNull);
    expect(c.tideStateAt(DateTime(2026, 12, 8, 12)), isNull);
  });

  testWidgets('catch details: live weather fills in, tackle and water saved', (
    tester,
  ) async {
    final db = await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}),
        ),
        deviceLocationProvider.overrideWithValue(
          FakeDeviceLocation(at: (lat: 25.1, lng: 55.1)),
        ),
      ],
    );
    await openLog(tester);
    await tester.tap(find.text('Log without a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pearl spot'));
    await tester.pumpAndSettle();

    // The forecast fills water temperature, tide and weather.
    expect(find.byKey(const Key('weatherAuto')), findsOneWidget);
    final temp = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('waterTemp')),
        matching: find.byType(TextField),
      ),
    );
    expect(temp.controller!.text, '28.1');

    await tester.enterText(find.byKey(const Key('bait')), 'Squid');
    await tester.enterText(find.byKey(const Key('hookSize')), '4/0');
    await tester.ensureVisible(find.byKey(const Key('technique-jigging')));
    await tester.tap(find.byKey(const Key('technique-jigging')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('depth')), '42');
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();

    final d = (await tester.runAsync(() => db.watchDrafts().first))!.single;
    expect(d.bait, 'Squid');
    expect(d.hookSize, '4/0');
    expect(d.technique, 'jigging');
    expect(d.depthM, 42);
    expect(d.waterTempC, 28.1);
    expect(d.tideState, 'falling');
    expect(d.weatherCode, 2);
    expect(d.airTempC, 29.4);
    expect(d.windKmh, 12);
    expect(d.waveM, 1.2);
  });

  testWidgets('old catches get no live weather; out of range is refused', (
    tester,
  ) async {
    final db = await pumpKoooi(
      tester,
      overrides: [
        conditionsApiProvider.overrideWithValue(
          FakeConditionsApi({'conditions.open_meteo'}),
        ),
      ],
    );
    await openLog(tester);
    await tester.tap(find.text('Log without a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pearl spot'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('weatherAuto')));
    await tester.tap(find.byTooltip('Clear weather'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weatherEmpty')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('waterTemp')), '55');
    await tester.ensureVisible(find.byKey(const Key('tide-rising')));
    await tester.tap(find.byKey(const Key('tide-rising')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(() => db.watchDrafts().first))!,
      isEmpty,
      reason: '55 °C water is refused',
    );
    await tester.enterText(find.byKey(const Key('waterTemp')), '');
    await tester.ensureVisible(find.byKey(const Key('saveCatch')));
    await tester.tap(find.byKey(const Key('saveCatch')));
    await tester.pumpAndSettle();
    final d = (await tester.runAsync(() => db.watchDrafts().first))!.single;
    expect(d.tideState, 'rising');
    expect(d.weatherCode, isNull);
    expect(d.waterTempC, isNull);
  });

  testWidgets('diary shows technique, bait, depth and tide', (tester) async {
    await pumpKoooi(
      tester,
      route: '/diary',
      seed: (db) => db.addDraft(
        CatchDraftsCompanion.insert(
          speciesId: const Value('pearl-spot'),
          caughtAt: DateTime(2026, 12, 7, 5),
          bait: const Value('Squid'),
          technique: const Value('trolling'),
          depthM: const Value(30),
          tideState: const Value('high'),
          createdAt: DateTime(2026, 12, 7, 5),
        ),
      ),
    );
    expect(find.textContaining('Trolling'), findsWidgets);
    expect(find.textContaining('Squid'), findsWidgets);
    expect(find.textContaining('30 m'), findsWidgets);
    expect(find.textContaining('High'), findsWidgets);
  });
}
