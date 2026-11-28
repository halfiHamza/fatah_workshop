// language: Dart, file: lib/models/statistic/accounting_data_source.dart, target: Flutter desktop
import 'package:fatah_workshop/models/common/database.dart';

typedef AccountingRow = Map<String, Object?>;

abstract class AccountingDataSource {
  Future<List<AccountingRow>> query({
    required String query,
    List<Object?>? args,
  });

  Future<int> insertEntry(Map<String, Object?> entry);

  Future<int> updateEntry(int id, Map<String, Object?> entry);

  Future<int> deleteEntry(int id);
}

List<AccountingRow> normalizeAccountingRows(Iterable<Object?> rows) {
  return rows
      .map((row) => Map<String, Object?>.from(row as Map))
      .toList(growable: true);
}

class SqlDbAccountingDataSource implements AccountingDataSource {
  SqlDbAccountingDataSource(this._db);

  final SqlDb _db;

  @override
  Future<List<AccountingRow>> query({
    required String query,
    List<Object?>? args,
  }) async {
    final rows = await _db.executeQuery(query: query, args: args);
    return normalizeAccountingRows(rows);
  }

  @override
  Future<int> insertEntry(Map<String, Object?> entry) {
    return _db.insertData(table: 'accounting_entry', data: entry);
  }

  @override
  Future<int> updateEntry(int id, Map<String, Object?> entry) {
    return _db.updateData(
      table: 'accounting_entry',
      colId: 'id',
      id: id,
      data: entry,
    );
  }

  @override
  Future<int> deleteEntry(int id) {
    return _db.deleteData(
      table: 'accounting_entry',
      colId: 'id',
      id: id,
    );
  }
}
