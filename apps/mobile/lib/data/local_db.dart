import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_db.g.dart';

/// Device-only key/value settings (for example the chosen language).
/// Nothing here is synced to the backend.
class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Catch drafts logged on the device (Phase 1 prototype, FR-05). Private
/// by default (FR-03). Phase 2/3 sync adds a server id and sync status.
class CatchDrafts extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Null when the angler does not know the species.
  TextColumn get speciesId => text().nullable()();
  TextColumn get spotId => text()();
  DateTimeColumn get caughtAt => dateTime()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get lengthCm => real().nullable()();
  TextColumn get bait => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get released => boolean().withDefault(const Constant(false))();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(true))();
  BoolColumn get hasPhoto => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [LocalSettings, CatchDrafts])
class LocalDb extends _$LocalDb {
  LocalDb([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'koooi_local'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(catchDrafts);
    },
  );

  Stream<List<CatchDraft>> watchDrafts() => (select(
    catchDrafts,
  )..orderBy([(t) => OrderingTerm.desc(t.caughtAt)])).watch();

  Future<int> addDraft(CatchDraftsCompanion draft) =>
      into(catchDrafts).insert(draft);

  Future<void> deleteDraft(int id) =>
      (delete(catchDrafts)..where((t) => t.id.equals(id))).go();

  Future<String?> readSetting(String key) async {
    final row = await (select(
      localSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String value) => into(localSettings)
      .insertOnConflictUpdate(
        LocalSettingsCompanion.insert(key: key, value: value),
      );
}
