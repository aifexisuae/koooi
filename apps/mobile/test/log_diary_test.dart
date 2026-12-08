import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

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
}
