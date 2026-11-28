// language: Dart, file: test/database_schema_test.dart, target: flutter test
import 'dart:io';

import 'package:fatah_workshop/models/common/database_restore.dart';
import 'package:fatah_workshop/models/common/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test('workshop schema creates repair and accounting tables', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);

    await ensureWorkshopSchema(db);

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final tableNames = tables.map((row) => row['name']).toList();
    expect(tableNames, contains('repair'));
    expect(tableNames, contains(accountingTableName));

    final columns = await db.rawQuery(
      'PRAGMA table_info(accounting_entry)',
    );
    final columnNames = columns.map((row) => row['name']).toList();
    expect(
      columnNames,
      containsAll(<String>[
        'id',
        'day',
        'kind',
        'category',
        'description',
        'amount',
        'created_at',
      ]),
    );

    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final indexNames = indexes.map((row) => row['name']).toList();
    expect(indexNames, contains('idx_accounting_entry_day'));

    await db.close();
  });

  test('old repair schema migrates additively and stays repeatable', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE repair (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day DATE,
        receive_n INTEGER,
        item TEXT,
        price REAL)
    ''');
    await db.insert('repair', <String, Object?>{
      'day': '2025-01-01',
      'receive_n': 7,
      'item': 'old repair',
      'price': 10,
    });

    await migrateWorkshopSchema(
      db,
      fromVersion: 0,
      toVersion: workshopSchemaVersion,
    );
    await ensureWorkshopSchema(db);

    final columns = await tableColumns(db, 'repair');
    expect(
      columns,
      containsAll(<String>[
        'id',
        'day',
        'receive_n',
        'item',
        'price',
        'remark',
        'level',
        'serial_number',
        'picture_a',
        'picture_b',
        'picture_c',
      ]),
    );

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(tables.map((row) => row['name']), contains(accountingTableName));

    final rows = await db.rawQuery('SELECT * FROM repair');
    expect(rows.single['item'], 'old repair');
    expect(rows.single['serial_number'], isNull);

    await db.close();
  });

  test('current release registers no data migration steps', () {
    expect(workshopMigrationSteps, isEmpty);
  });

  test('migration runner executes registered steps in version order', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    final order = <int>[];

    await migrateWorkshopSchema(
      db,
      fromVersion: 0,
      toVersion: workshopSchemaVersion,
      steps: <int, List<WorkshopMigrationStep>>{
        1: [
          (_) async {
            order.add(1);
          },
        ],
        2: [
          (_) async {
            order.add(2);
          },
        ],
      },
    );

    expect(order, <int>[1, 2]);
    await db.close();
  });

  test('old database file upgrades through the open path', () async {
    final dbPath = '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'workshop_old_${DateTime.now().microsecondsSinceEpoch}.db';

    final oldDb = await databaseFactoryFfi.openDatabase(dbPath);
    await oldDb.execute('''
      CREATE TABLE repair (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day DATE,
        receive_n INTEGER,
        item TEXT,
        price REAL)
    ''');
    await oldDb.insert('repair', <String, Object?>{
      'day': '2025-01-01',
      'receive_n': 3,
      'item': 'open path legacy',
      'price': 25,
    });
    await oldDb.close();

    final db = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        singleInstance: false,
        readOnly: false,
        version: workshopSchemaVersion,
        onConfigure: (database) async => ensureWorkshopSchema(database),
        onCreate: (database, version) async => ensureWorkshopSchema(database),
        onUpgrade: (database, oldVersion, newVersion) async {
          await migrateWorkshopSchema(
            database,
            fromVersion: oldVersion,
            toVersion: newVersion,
          );
        },
      ),
    );

    final columns = await tableColumns(db, 'repair');
    expect(
      columns,
      containsAll(<String>['remark', 'level', 'serial_number', 'picture_a']),
    );
    expect(
      await tableColumns(db, accountingTableName),
      containsAll(<String>['id', 'day', 'kind', 'category', 'amount']),
    );

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(tables.map((row) => row['name']), contains(accountingTableName));

    final rows = await db.rawQuery('SELECT item, price FROM repair');
    expect(rows.single['item'], 'open path legacy');
    expect(rows.single['price'], 25);

    await db.close();

    final file = File(dbPath);
    if (file.existsSync()) await file.delete();
  });

  test('restore reader tolerates old repair backups', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE repair (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day DATE,
        receive_n INTEGER,
        item TEXT,
        price REAL,
        remark TEXT,
        level INTEGER DEFAULT 0,
        picture_a TEXT,
        picture_b TEXT,
        picture_c TEXT)
    ''');
    await db.insert('repair', <String, Object?>{
      'day': '2025-01-01',
      'receive_n': 7,
      'item': 'legacy',
      'price': 10,
      'remark': 'keep me',
      'level': 2,
    });

    final rows = await DbRestore.readRepairRows(db);

    expect(rows, hasLength(1));
    expect(rows.single['item'], 'legacy');
    expect(rows.single['remark'], 'keep me');
    expect(rows.single.containsKey('serial_number'), isFalse);

    await db.close();
  });
}
