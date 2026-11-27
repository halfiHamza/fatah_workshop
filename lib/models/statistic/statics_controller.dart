// language: Dart, file: lib/models/statistic/statics_controller.dart, target: Flutter desktop
import 'dart:async';

import 'package:fatah_workshop/models/common/database.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef StatisticRow = Map<String, Object?>;
typedef StatisticRawQuery = Future<Iterable<Object?>> Function({
  required String query,
  List<Object?>? args,
});

abstract class StatisticDataSource {
  Future<List<StatisticRow>> executeQuery({
    required String query,
    List<Object?>? args,
  });

  Future<String> get dbName;
}

List<StatisticRow> normalizeStatisticRows(Iterable<Object?> rows) {
  return rows
      .map((row) => Map<String, Object?>.from(row as Map))
      .toList(growable: true);
}

class SqlDbStatisticDataSource implements StatisticDataSource {
  SqlDbStatisticDataSource(SqlDb db)
      : _rawQuery = db.executeQuery,
        _dbNameFuture = db.dbName;

  SqlDbStatisticDataSource.raw({
    required StatisticRawQuery rawQuery,
    required Future<String> dbName,
  })  : _rawQuery = rawQuery,
        _dbNameFuture = dbName;

  final StatisticRawQuery _rawQuery;
  final Future<String> _dbNameFuture;

  @override
  Future<List<StatisticRow>> executeQuery({
    required String query,
    List<Object?>? args,
  }) async {
    final rows = await _rawQuery(query: query, args: args);
    return normalizeStatisticRows(rows);
  }

  @override
  Future<String> get dbName => _dbNameFuture;
}

class StaticsController extends GetxController {
  StaticsController({
    StatisticDataSource? dataSource,
    SharedPreferences? sharedPref,
    String? activeYear,
  })  : _source = dataSource ?? SqlDbStatisticDataSource(SqlDb()),
        _sharedPref = sharedPref,
        _activeYearOverride = activeYear;

  static const String chargeKey = 'charge';
  static const int defaultMonthlyCharge = 39000;

  final StatisticDataSource _source;
  final SharedPreferences? _sharedPref;
  final String? _activeYearOverride;

  String? activeYear;
  final RxString totalLabel = 'TOTAL OF YEAR'.obs;

  final RxList<StatisticRow> cardData = <StatisticRow>[].obs;
  final RxList<StatisticRow> dailyData = <StatisticRow>[].obs;
  final RxList<StatisticRow> flSpots = <StatisticRow>[].obs;
  final RxMap<String, List<StatisticRow>> dailyDetails =
      <String, List<StatisticRow>>{}.obs;
  final RxSet<String> expandedDays = <String>{}.obs;

  final RxDouble maxY = 0.0.obs;
  final RxDouble minY = 0.0.obs;
  final RxDouble yearlyAmount = 0.0.obs;
  final RxInt chargeAmount = defaultMonthlyCharge.obs;

  final RxBool isLoading = false.obs;
  final RxBool hasData = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void>? _refreshFuture;
  final Map<String, Future<void>> _detailRequests = <String, Future<void>>{};

  @override
  void onInit() {
    super.onInit();
    unawaited(refresh());
  }

  @override
  Future<void> refresh() {
    final running = _refreshFuture;
    if (running != null) return running;

    final future = _refresh();
    _refreshFuture = future;
    future.whenComplete(() => _refreshFuture = null);
    return future;
  }

  Future<void> _refresh() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _resolvePeriod();
      await _loadCharge();
      await Future.wait<void>([
        getMonthly(),
        getYearly(),
        getDaily(),
      ]);

      hasData.value = cardData.isNotEmpty ||
          dailyData.isNotEmpty ||
          yearlyAmount.value != 0;

      for (final day in expandedDays.toList()) {
        unawaited(loadDailyDetails(day));
      }
    } catch (error) {
      errorMessage.value = error.toString();
      hasData.value = cardData.isNotEmpty || dailyData.isNotEmpty;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _resolvePeriod() async {
    final requestedYear = _activeYearOverride?.trim();
    if (requestedYear != null && requestedYear.isNotEmpty) {
      activeYear = requestedYear;
    } else {
      final fileName = await _source.dbName;
      final baseName = fileName.replaceAll('\\', '/').split('/').last;
      final stem = baseName.replaceFirst(RegExp(r'\.db$'), '');
      activeYear = RegExp(r'^\d{4}$').hasMatch(stem) ? stem : null;
    }

    totalLabel.value =
        activeYear == null ? 'TOTAL IN DATABASE' : 'TOTAL OF $activeYear';
  }

  Future<void> _loadCharge() async {
    final prefs = _sharedPref ?? await SharedPreferences.getInstance();
    chargeAmount.value = prefs.getInt(chargeKey) ?? defaultMonthlyCharge;
  }

  Future<void> reloadCharge() => _loadCharge();

  String get _whereClause => activeYear == null
      ? 'WHERE day IS NOT NULL'
      : "WHERE day IS NOT NULL AND strftime('%Y', day) = ?";

  List<Object?> get _whereArgs =>
      activeYear == null ? const <Object?>[] : <Object?>[activeYear];

  Future<void> getDaily() async {
    final rows = await _source.executeQuery(
      query: 'SELECT day, SUM(CAST(price AS REAL)) AS total '
          'FROM repair $_whereClause '
          'GROUP BY day ORDER BY day DESC',
      args: _whereArgs,
    );
    dailyData.value = rows;
    dailyDetails.clear();
  }

  void toggleDay(String day, bool expanded) {
    if (day.isEmpty) return;
    if (expanded) {
      expandedDays.add(day);
      unawaited(loadDailyDetails(day));
    } else {
      expandedDays.remove(day);
    }
  }

  Future<void> loadDailyDetails(String day) {
    if (day.isEmpty) return Future.value();

    final pending = _detailRequests[day];
    if (pending != null) return pending;
    if (dailyDetails.containsKey(day)) return Future.value();

    final future = _fetchDailyDetails(day);
    _detailRequests[day] = future;
    future.whenComplete(() => _detailRequests.remove(day));
    return future;
  }

  Future<void> _fetchDailyDetails(String day) async {
    try {
      final rows = await _source.executeQuery(
        query: 'SELECT item, CAST(price AS REAL) AS price '
            'FROM repair WHERE day = ? ORDER BY id DESC',
        args: <Object?>[day],
      );
      dailyDetails[day] = rows;
    } catch (error) {
      dailyDetails[day] = <StatisticRow>[];
      errorMessage.value = error.toString();
    }
  }

  Future<void> getMonthly() async {
    final cardRows = await _source.executeQuery(
      query: 'SELECT strftime(\'%Y-%m\', day) AS month_key, '
          'SUM(CAST(price AS REAL)) AS total, COUNT(id) AS items '
          'FROM repair $_whereClause '
          'GROUP BY month_key ORDER BY month_key DESC',
      args: _whereArgs,
    );
    cardData.value = cardRows;

    final chartRows = await _source.executeQuery(
      query: 'SELECT strftime(\'%m\', day) AS month, '
          'SUM(CAST(price AS REAL)) AS total '
          'FROM repair $_whereClause '
          'GROUP BY strftime(\'%m\', day) ORDER BY month',
      args: _whereArgs,
    );

    final totals = <int, double>{};
    for (final row in chartRows) {
      final month = int.tryParse(row['month']?.toString() ?? '');
      if (month == null || month < 1 || month > 12) continue;
      totals[month] = toDouble(row['total']);
    }

    flSpots.value = List<StatisticRow>.generate(12, (index) {
      return <String, Object?>{
        'month': index + 1,
        'total': totals[index + 1] ?? 0.0,
      };
    });

    var largest = 0.0;
    for (final value in totals.values) {
      if (value > largest) largest = value;
    }
    maxY.value = largest <= 0 ? 1000.0 : largest * 1.1;
    minY.value = 0.0;
  }

  Future<void> getYearly() async {
    final rows = await _source.executeQuery(
      query: 'SELECT SUM(CAST(price AS REAL)) AS total '
          'FROM repair $_whereClause',
      args: _whereArgs,
    );
    yearlyAmount.value = rows.isEmpty ? 0.0 : toDouble(rows.first['total']);
  }

  static double toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String formatDay(Object? value) {
    final text = value?.toString() ?? '';
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text.isEmpty ? 'Unknown day' : text;
    return DateFormat.yMMMEd().format(parsed);
  }

  static String formatMonthKey(Object? value) {
    final text = value?.toString() ?? '';
    final parsed = DateTime.tryParse('$text-01');
    if (parsed == null) return text.isEmpty ? 'Unknown month' : text;
    return DateFormat.yMMM().format(parsed);
  }
}

void refreshStatisticsIfRegistered() {
  if (Get.isRegistered<StaticsController>()) {
    Get.find<StaticsController>().refresh();
  }
}

void reloadStatisticsChargeIfRegistered() {
  if (Get.isRegistered<StaticsController>()) {
    Get.find<StaticsController>().reloadCharge();
  }
}
