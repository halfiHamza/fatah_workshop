// language: Dart, file: lib/models/common/database_schema.dart, target: Flutter desktop
// *Schema shape is additive; version-keyed data migrations stay dormant in v2.*
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String accountingTableName = 'accounting_entry';
const int workshopSchemaVersion = 2;

typedef WorkshopMigrationStep = Future<void> Function(Database db);

/// Steps are keyed by the schema version they produce. v2 needs no data rewrite,
/// so the registry is empty; add a step here only with a version bump.
const Map<int, List<WorkshopMigrationStep>> workshopMigrationSteps =
    <int, List<WorkshopMigrationStep>>{};

const Map<String, String> repairUpgradeColumns = <String, String>{
  'remark': 'TEXT',
  'level': 'INTEGER DEFAULT 0',
  'serial_number': 'TEXT',
  'picture_a': 'TEXT',
  'picture_b': 'TEXT',
  'picture_c': 'TEXT',
};

Future<void> ensureWorkshopSchema(Database db) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS `repair` (
      `id` INTEGER PRIMARY KEY AUTOINCREMENT,
      `day` DATE,
      `receive_n` INTEGER,
      `item` TEXT VARCHAR(255),
      `price` REAL,
      `remark` TEXT VARCHAR(255),
      `level` INTEGER DEFAULT 0,
      `serial_number` TEXT,
      `picture_a` TEXT,
      `picture_b` TEXT,
      `picture_c` TEXT)
  ''');

  for (final entry in repairUpgradeColumns.entries) {
    await _ensureColumn(
      db,
      table: 'repair',
      column: entry.key,
      definition: entry.value,
    );
  }

  await db.execute('''
    CREATE TABLE IF NOT EXISTS `$accountingTableName` (
      `id` INTEGER PRIMARY KEY AUTOINCREMENT,
      `day` DATE NOT NULL,
      `kind` TEXT NOT NULL,
      `category` TEXT NOT NULL,
      `description` TEXT,
      `amount` REAL NOT NULL,
      `created_at` TEXT NOT NULL)
  ''');

  await db.execute(
    'CREATE INDEX IF NOT EXISTS `idx_accounting_entry_day` '
    'ON `$accountingTableName` (`day`)',
  );
}

Future<void> migrateWorkshopSchema(
  Database db, {
  required int fromVersion,
  required int toVersion,
  Map<int, List<WorkshopMigrationStep>>? steps,
}) async {
  if (fromVersion >= toVersion) return;

  final Map<int, List<WorkshopMigrationStep>> registry =
      steps ?? workshopMigrationSteps;
  for (int targetVersion = fromVersion + 1;
      targetVersion <= toVersion;
      targetVersion++) {
    for (final WorkshopMigrationStep step in registry[targetVersion] ??
        const <WorkshopMigrationStep>[]) {
      await step(db);
    }
  }

  await ensureWorkshopSchema(db);
}

Future<List<String>> tableColumns(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA table_info(`$table`)');
  return rows
      .map((row) => row['name']?.toString() ?? '')
      .where((name) => name.isNotEmpty)
      .toList(growable: false);
}

Future<void> _ensureColumn(
  Database db, {
  required String table,
  required String column,
  required String definition,
}) async {
  final columns = await tableColumns(db, table);
  if (columns.contains(column)) return;
  await db.execute('ALTER TABLE `$table` ADD COLUMN `$column` $definition');
}
