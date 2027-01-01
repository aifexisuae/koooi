import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koooi/app/app.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/catch_photos.dart';
import 'package:koooi/data/local_db.dart';
import 'package:material_ui/material_ui.dart';

/// Where the fake camera "saves" its photo (no file exists).
const testPhotoPath = '/test/koooi-fish.jpg';

/// Pumps the app with an in-memory database, a fixed clock ([now], or a
/// moving [clock]) and [locale],
/// then opens [route] if given. Returns the database.
Future<LocalDb> pumpKoooi(
  WidgetTester tester, {
  String locale = 'en',
  String? route,
  DateTime? now,
  DateTime Function()? clock,
  List<Override> overrides = const [],
  Future<void> Function(LocalDb db)? seed,
  Duration utcOffset = const Duration(hours: 5, minutes: 30),
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  // Synchronous stream cleanup keeps drift from leaving timers behind in
  // widget tests (drift testing docs).
  final db = LocalDb(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  await db.writeSetting('locale', locale);
  if (seed != null) await seed(db);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        nowProvider.overrideWith(
          (ref) => clock?.call() ?? now ?? DateTime(2026, 12, 7, 6, 30),
        ),
        // A fixed time zone (India by default), so sky and fallback checks
        // don't depend on the machine running the tests.
        phoneUtcOffsetProvider.overrideWithValue(utcOffset),
        catchPhotoPickerProvider.overrideWithValue((_) async => testPhotoPath),
        ...overrides,
      ],
      child: const KoooiApp(),
    ),
  );
  await tester.pumpAndSettle();
  if (route != null) {
    GoRouter.of(tester.element(find.byType(Navigator).first)).push(route);
    await tester.pumpAndSettle();
  }
  return db;
}
