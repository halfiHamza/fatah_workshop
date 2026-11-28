// language: Dart, file: lib/models/common/database_restore.dart, target: Flutter desktop
import 'dart:io';
import 'dart:isolate';

import 'package:fatah_workshop/models/common/database_schema.dart'
    show accountingTableName, ensureWorkshopSchema, tableColumns;
import 'package:get/get.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DbRestore {
  late RxBool progress = false.obs;
  List<Map<String, Object?>> data = [];
  List<Map<String, Object?>> accountingData = [];
  static var databaseFactory = databaseFactoryFfi;

  Future<Database> readDbFile(String dbName) async {
    data.clear();
    accountingData.clear();

    final receivePort = ReceivePort();
    final Database db = await databaseFactory.openDatabase(dbName);

    final repairRows = await readRepairRows(db);
    if (repairRows.isNotEmpty) {
      data.addAll(repairRows);
    }

    final accountingTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name = 'accounting_entry'",
    );
    if (accountingTable.isNotEmpty) {
      final accountingRows = await db.rawQuery(
        'SELECT day, kind, category, description, amount, created_at '
        'FROM accounting_entry',
      );
      accountingData.addAll(
        List<Map<String, Object?>>.from(accountingRows),
      );
    }

    if (data.isNotEmpty || accountingData.isNotEmpty) {
      await Isolate.spawn(restore, [
        receivePort.sendPort,
        data,
        accountingData,
      ]);

      receivePort.listen((message) {
        if (message == false) {
          progress.value = false;
        }
      });
    }

    return db;
  }

  static Future<List<Map<String, Object?>>> readRepairRows(Database db) async {
    final columns = await tableColumns(db, 'repair');
    if (columns.isEmpty) return <Map<String, Object?>>[];

    const candidates = <String>[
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
    ];
    final selected = candidates.where(columns.contains).toList();
    if (selected.isEmpty) return <Map<String, Object?>>[];

    final rows = await db.rawQuery('SELECT ${selected.join(', ')} FROM repair');
    return List<Map<String, Object?>>.from(rows);
  }

  static void restore(List<dynamic> args) async {
    final sendPort = args[0] as SendPort;
    final String? userHome =
        Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    databaseFactory.setDatabasesPath('$userHome/workshop databases/');

    final repairRows = args[1] as List<Map<String, Object?>>;
    final accountingRows = args[2] as List<Map<String, Object?>>;

    final years = <String>{};
    for (final row in repairRows) {
      final year = _yearFromDay(row['day']);
      if (year != null) years.add(year);
    }
    for (final row in accountingRows) {
      final year = _yearFromDay(row['day']);
      if (year != null) years.add(year);
    }

    for (final year in years) {
      final Database db = await databaseFactory.openDatabase(
        '$year.db',
        options: OpenDatabaseOptions(onConfigure: _onCreate),
      );

      try {
        await db.execute('ALTER TABLE repair ADD COLUMN serial_number TEXT');
      } catch (_) {
        // Column already exists on upgraded databases.
      }

      for (final row in repairRows) {
        if (_yearFromDay(row['day']) != year) continue;
        await db.insert('repair', {
          'day': row['day'],
          'receive_n': row['receive_n'],
          'item': '${row['item']}',
          'price': row['price'],
          'remark': '${row['remark']}',
          'level': row['level'],
          'serial_number': row['serial_number'],
          'picture_a': '${row['picture_a']}',
          'picture_b': '${row['picture_b']}',
          'picture_c': '${row['picture_c']}',
        });
      }

      for (final row in accountingRows) {
        if (_yearFromDay(row['day']) != year) continue;
        await db.insert(accountingTableName, {
          'day': row['day'],
          'kind': row['kind'],
          'category': row['category'],
          'description': row['description'],
          'amount': row['amount'],
          'created_at': row['created_at'] ?? DateTime.now().toIso8601String(),
        });
      }

      await db.close();
    }

    sendPort.send(false);
    Isolate.exit(sendPort, args);
  }

  static String? _yearFromDay(Object? value) {
    final day = value?.toString() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(day)) return null;
    return day.substring(0, 4);
  }

  static void _onCreate(Database db) async {
    await ensureWorkshopSchema(db);
  }
}
