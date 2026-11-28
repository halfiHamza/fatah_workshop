// language: Dart, file: lib/models/statistic/statics_controller.dart, target: Flutter desktop
import 'dart:async';

import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/statistic/accounting_data_source.dart';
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
    AccountingDataSource? accountingDataSource,
    SharedPreferences? sharedPref,
    String? activeYear,
  })  : _source = dataSource ?? SqlDbStatisticDataSource(SqlDb()),
        _accountingSource =
            accountingDataSource ?? SqlDbAccountingDataSource(SqlDb()),
        _sharedPref = sharedPref,
        _activeYearOverride = activeYear;

  static const String chargeKey = 'charge';
  static const int defaultMonthlyCharge = 39000;
  static NumberFormat get _moneyFormatter => NumberFormat('#,##0.00');

  final StatisticDataSource _source;
  final AccountingDataSource _accountingSource;
  final SharedPreferences? _sharedPref;
  final String? _activeYearOverride;

  String? activeYear;
  final RxString totalLabel = l10n.totalInDatabase.obs;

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

  final RxString selectedStatisticView = 'overview'.obs;

  final RxList<AccountingRow> accountingRows = <AccountingRow>[].obs;
  final RxList<StatisticRow> accountingCards = <StatisticRow>[].obs;
  final RxList<StatisticRow> accountingRevenueRows = <StatisticRow>[].obs;
  final RxMap<String, List<StatisticRow>> profitPeriodRows =
      <String, List<StatisticRow>>{}.obs;
  final RxString selectedProfitPeriod = 'monthly'.obs;
  final RxString selectedProfitKey = ''.obs;
  final RxDouble accountingRevenueAmount = 0.0.obs;
  final RxDouble accountingIncomeAmount = 0.0.obs;
  final RxDouble accountingExpenseAmount = 0.0.obs;
  final RxDouble accountingChargeAmount = 0.0.obs;
  final RxDouble netAmount = 0.0.obs;
  final RxString accountingUpdatedAt = ''.obs;
  final RxBool isAccountingLoading = false.obs;
  final RxString accountingErrorMessage = ''.obs;

  final RxInt selectedAccountingMonth = 0.obs;
  final RxString accountingTypeFilter = 'all'.obs;
  final RxString accountingSearchQuery = ''.obs;
  final RxBool accountingGroupByDay = true.obs;
  final RxString accountingSortOrder = 'desc'.obs;
  final RxString accountingDateFrom = ''.obs;
  final RxString accountingDateTo = ''.obs;
  final RxSet<String> collapsedAccountingDays = <String>{}.obs;

  Future<void>? _refreshFuture;
  Future<void> _accountingReloadQueue = Future.value();
  final Map<String, Future<void>> _detailRequests = <String, Future<void>>{};

  final RxString accountingPeriodLabel = l10n.allYears.obs;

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
      await getAccounting();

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

    final String? year = activeYear;
    totalLabel.value =
        year == null ? l10n.totalInDatabase : l10n.totalOfYear(year);
    _updateAccountingPeriodLabel();
  }

  Future<void> _loadCharge() async {
    final prefs = _sharedPref ?? await SharedPreferences.getInstance();
    chargeAmount.value = prefs.getInt(chargeKey) ?? defaultMonthlyCharge;
  }

  Future<void> reloadCharge() async {
    await _loadCharge();
    await getAccounting();
  }

  String get _whereClause => activeYear == null
      ? 'WHERE day IS NOT NULL'
      : "WHERE day IS NOT NULL AND strftime('%Y', day) = ?";

  List<Object?> get _whereArgs =>
      activeYear == null ? const <Object?>[] : <Object?>[activeYear];

  bool get hasAccountingDateRange =>
      accountingDateFrom.value.isNotEmpty || accountingDateTo.value.isNotEmpty;

  String get _accountingPeriodClause {
    if (!hasAccountingDateRange) return _whereClause;
    final conditions = <String>['day IS NOT NULL'];
    if (accountingDateFrom.value.isNotEmpty) conditions.add('day >= ?');
    if (accountingDateTo.value.isNotEmpty) conditions.add('day <= ?');
    return 'WHERE ${conditions.join(' AND ')}';
  }

  List<Object?> get _accountingPeriodArgs {
    if (!hasAccountingDateRange) return _whereArgs;
    final args = <Object?>[];
    if (accountingDateFrom.value.isNotEmpty) args.add(accountingDateFrom.value);
    if (accountingDateTo.value.isNotEmpty) args.add(accountingDateTo.value);
    return args;
  }

  void _updateAccountingPeriodLabel() {
    if (!hasAccountingDateRange) {
      accountingPeriodLabel.value = activeYear ?? l10n.allYears;
      return;
    }
    final from = accountingDateFrom.value;
    final to = accountingDateTo.value;
    accountingPeriodLabel.value = switch ((from.isEmpty, to.isEmpty)) {
      (true, false) => '… → $to',
      (false, true) => '$from → …',
      _ => '$from → $to',
    };
  }

  Future<void> _queueAccountingReload() {
    _updateAccountingPeriodLabel();
    final next = _accountingReloadQueue.then((_) => getAccounting());
    _accountingReloadQueue = next.catchError((_) {});
    return next;
  }

  String _accountingMonthKey(int month) {
    final padded = month.toString().padLeft(2, '0');
    String? year;
    if (hasAccountingDateRange) {
      final bound = accountingDateFrom.value.isNotEmpty
          ? accountingDateFrom.value
          : accountingDateTo.value;
      year = bound.substring(0, 4);
    } else {
      year = activeYear;
    }
    return year == null ? month.toString() : '$year-$padded';
  }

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

  Future<void> getAccounting() async {
    isAccountingLoading.value = true;
    accountingErrorMessage.value = '';

    try {
      final revenueRows = await _source.executeQuery(
        query: 'SELECT day, CAST(price AS REAL) AS price '
            'FROM repair $_accountingPeriodClause '
            'ORDER BY day DESC',
        args: _accountingPeriodArgs,
      );
      final rows = await _accountingSource.query(
        query:
            'SELECT id, day, kind, category, description, amount, created_at '
            'FROM accounting_entry $_accountingPeriodClause '
            'ORDER BY day DESC, id DESC',
        args: _accountingPeriodArgs,
      );

      accountingRevenueRows.value = revenueRows;
      accountingRows.value = normalizeAccountingRows(rows);
      _buildAccountingCards();
      accountingUpdatedAt.value = DateFormat.Hm().format(DateTime.now());
    } catch (error) {
      accountingRows.clear();
      accountingRevenueRows.clear();
      accountingCards.clear();
      profitPeriodRows.clear();
      accountingRevenueAmount.value = 0;
      accountingIncomeAmount.value = 0;
      accountingExpenseAmount.value = 0;
      accountingChargeAmount.value = 0;
      netAmount.value = 0;
      accountingErrorMessage.value = error.toString();
    } finally {
      isAccountingLoading.value = false;
    }
  }

  void _buildAccountingCards() {
    final ranged = hasAccountingDateRange;
    final repairByMonth = <int, double>{};
    final repairByMonthKey = <String, double>{};
    final incomeByMonth = <int, double>{};
    final expensesByMonth = <int, double>{};
    final incomeByMonthKey = <String, double>{};
    final expensesByMonthKey = <String, double>{};

    void addKeyed(Map<String, double> target, String day, double amount) {
      if (day.length < 7) return;
      final key = day.substring(0, 7);
      if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) return;
      target[key] = (target[key] ?? 0) + amount;
    }

    for (final row in accountingRevenueRows) {
      final day = normalizeDayOrOriginal(row['day']);
      final amount = toDouble(row['total'] ?? row['price']);
      final month = _monthFromDay(day);
      if (month != null) {
        repairByMonth[month] = (repairByMonth[month] ?? 0) + amount;
      }
      addKeyed(repairByMonthKey, day, amount);
    }

    for (final row in accountingRows) {
      final day = normalizeDayOrOriginal(row['day']);
      final amount = toDouble(row['amount']);
      final month = _monthFromDay(day);
      final income = _kindOf(row) == 'income';
      if (month != null) {
        final target = income ? incomeByMonth : expensesByMonth;
        target[month] = (target[month] ?? 0) + amount;
      }
      addKeyed(
        income ? incomeByMonthKey : expensesByMonthKey,
        day,
        amount,
      );
    }

    final cards = <StatisticRow>[];
    var totalCharge = 0.0;
    var totalNet = 0.0;

    void addCard({
      required int month,
      required String monthKey,
      required double revenue,
      required double income,
      required double expenses,
    }) {
      final hasActivity = revenue != 0 || income != 0 || expenses != 0;
      final charge = hasActivity ? chargeAmount.value.toDouble() : 0.0;
      final net = revenue + income - expenses - charge;
      cards.add(<String, Object?>{
        'month': month,
        'month_key': monthKey,
        'revenue': revenue,
        'income': income,
        'expenses': expenses,
        'charge': charge,
        'net': net,
        'has_activity': hasActivity ? 1 : 0,
      });
      totalCharge += charge;
      totalNet += net;
    }

    if (!ranged) {
      for (var month = 1; month <= 12; month++) {
        addCard(
          month: month,
          monthKey: activeYear == null
              ? ''
              : '$activeYear-${month.toString().padLeft(2, '0')}',
          revenue: repairByMonth[month] ?? 0.0,
          income: incomeByMonth[month] ?? 0.0,
          expenses: expensesByMonth[month] ?? 0.0,
        );
      }
    } else {
      final monthKeys = <String>{
        ...repairByMonthKey.keys,
        ...incomeByMonthKey.keys,
        ...expensesByMonthKey.keys,
      };
      final from = accountingDateFrom.value;
      final to = accountingDateTo.value;
      if (from.isNotEmpty && from.length >= 7) {
        monthKeys.add(from.substring(0, 7));
      }
      if (to.isNotEmpty && to.length >= 7) {
        monthKeys.add(to.substring(0, 7));
      }
      if (from.length >= 7 && to.length >= 7) {
        var year = int.tryParse(from.substring(0, 4));
        var month = int.tryParse(from.substring(5, 7));
        final endYear = int.tryParse(to.substring(0, 4));
        final endMonth = int.tryParse(to.substring(5, 7));
        var guard = 0;
        while (year != null &&
            month != null &&
            endYear != null &&
            endMonth != null &&
            (year < endYear || (year == endYear && month <= endMonth)) &&
            guard < 240) {
          monthKeys.add(
            '${year.toString().padLeft(4, '0')}-'
            '${month.toString().padLeft(2, '0')}',
          );
          month++;
          if (month > 12) {
            month = 1;
            year++;
          }
          guard++;
        }
      }

      final sortedKeys = monthKeys.toList()..sort();
      for (final key in sortedKeys.reversed) {
        addCard(
          month: int.tryParse(key.split('-').last) ?? 0,
          monthKey: key,
          revenue: repairByMonthKey[key] ?? 0.0,
          income: incomeByMonthKey[key] ?? 0.0,
          expenses: expensesByMonthKey[key] ?? 0.0,
        );
      }
    }

    accountingCards.value = cards;
    _buildProfitPeriodRows();
    accountingRevenueAmount.value = accountingRevenueRows.fold<double>(
      0,
      (sum, row) => sum + toDouble(row['total'] ?? row['price']),
    );
    accountingIncomeAmount.value = (ranged
            ? incomeByMonthKey.values
            : incomeByMonth.values)
        .fold<double>(0, (sum, value) => sum + value);
    accountingExpenseAmount.value = (ranged
            ? expensesByMonthKey.values
            : expensesByMonth.values)
        .fold<double>(0, (sum, value) => sum + value);
    accountingChargeAmount.value = totalCharge;
    netAmount.value = totalNet;
  }

  void _buildProfitPeriodRows() {
    final daily = _buildDailyProfitRows();
    final weekly = _buildWeeklyProfitRows(daily);
    final monthly = accountingCards
        .map(
          (row) => <String, Object?>{
            'period_key': (row['month_key']?.toString().isEmpty ?? true)
                ? toInt(row['month']).toString()
                : row['month_key'],
            'month': row['month'],
            'month_key': row['month_key'],
            'revenue': row['revenue'],
            'income': row['income'],
            'expenses': row['expenses'],
            'charge': row['charge'],
            'net': row['net'],
            'has_activity': row['has_activity'],
          },
        )
        .toList();
    final yearly = _buildYearlyProfitRows(daily);

    profitPeriodRows.value = <String, List<StatisticRow>>{
      'daily': daily,
      'weekly': weekly,
      'monthly': monthly,
      'yearly': yearly,
    };
  }

  List<StatisticRow> _buildDailyProfitRows() {
    final revenueByDay = <String, double>{};
    for (final row in accountingRevenueRows) {
      final day = normalizeDayOrOriginal(row['day']);
      revenueByDay[day] = (revenueByDay[day] ?? 0) +
          toDouble(row['total'] ?? row['price']);
    }

    final incomeByDay = <String, double>{};
    final expensesByDay = <String, double>{};
    for (final row in accountingRows) {
      final day = normalizeDayOrOriginal(row['day']);
      final amount = toDouble(row['amount']);
      if (_kindOf(row) == 'income') {
        incomeByDay[day] = (incomeByDay[day] ?? 0) + amount;
      } else {
        expensesByDay[day] = (expensesByDay[day] ?? 0) + amount;
      }
    }

    final keys = <String>{
      ...revenueByDay.keys,
      ...incomeByDay.keys,
      ...expensesByDay.keys,
    };
    final rows = keys.map((day) {
      final revenue = revenueByDay[day] ?? 0;
      final income = incomeByDay[day] ?? 0;
      final expenses = expensesByDay[day] ?? 0;
      return <String, Object?>{
        'period_key': day,
        'day': day,
        'revenue': revenue,
        'income': income,
        'expenses': expenses,
        'charge': 0.0,
        'net': revenue + income - expenses,
        'has_activity': 1,
      };
    }).toList();
    rows.sort((left, right) =>
        right['period_key'].toString().compareTo(left['period_key'].toString()));
    return rows;
  }

  List<StatisticRow> _buildWeeklyProfitRows(List<StatisticRow> dailyRows) {
    final grouped = <String, StatisticRow>{};
    for (final row in dailyRows) {
      final key = weekKeyForDay(row['period_key']);
      if (key.isEmpty) continue;
      final target = grouped.putIfAbsent(
        key,
        () => <String, Object?>{
          'period_key': key,
          'revenue': 0.0,
          'income': 0.0,
          'expenses': 0.0,
          'charge': 0.0,
          'net': 0.0,
          'has_activity': 0,
          'days': 0,
        },
      );
      for (final field in <String>['revenue', 'income', 'expenses', 'net']) {
        target[field] = toDouble(target[field]) + toDouble(row[field]);
      }
      target['days'] = toInt(target['days']) + 1;
      target['has_activity'] = 1;
    }

    final rows = grouped.values.toList();
    rows.sort((left, right) =>
        right['period_key'].toString().compareTo(left['period_key'].toString()));
    return rows;
  }

  List<StatisticRow> _buildYearlyProfitRows(List<StatisticRow> dailyRows) {
    final revenueByYear = <String, double>{};
    final incomeByYear = <String, double>{};
    final expensesByYear = <String, double>{};
    for (final row in dailyRows) {
      final day = row['period_key'].toString();
      if (day.length < 4) continue;
      final year = day.substring(0, 4);
      revenueByYear[year] =
          (revenueByYear[year] ?? 0) + toDouble(row['revenue']);
      incomeByYear[year] =
          (incomeByYear[year] ?? 0) + toDouble(row['income']);
      expensesByYear[year] =
          (expensesByYear[year] ?? 0) + toDouble(row['expenses']);
    }

    final chargedMonths = <String>{};
    for (final row in accountingCards) {
      final key = row['month_key']?.toString() ?? '';
      if (toInt(row['has_activity']) != 1) continue;
      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) chargedMonths.add(key);
    }
    for (final row in accountingRows) {
      final day = normalizeDayOrOriginal(row['day']);
      if (day.length < 7) continue;
      final key = day.substring(0, 7);
      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) chargedMonths.add(key);
    }

    final chargeByYear = <String, double>{};
    for (final monthKey in chargedMonths) {
      final year = monthKey.substring(0, 4);
      chargeByYear[year] = (chargeByYear[year] ?? 0) + chargeAmount.value;
    }

    final years = <String>{
      ...revenueByYear.keys,
      ...incomeByYear.keys,
      ...expensesByYear.keys,
      ...chargeByYear.keys,
    };
    if (activeYear != null) years.add(activeYear!);

    final rows = years.map((year) {
      final revenue = revenueByYear[year] ?? 0;
      final income = incomeByYear[year] ?? 0;
      final expenses = expensesByYear[year] ?? 0;
      final charge = chargeByYear[year] ?? 0;
      return <String, Object?>{
        'period_key': year,
        'revenue': revenue,
        'income': income,
        'expenses': expenses,
        'charge': charge,
        'net': revenue + income - expenses - charge,
        'has_activity':
            revenue != 0 || income != 0 || expenses != 0 || charge != 0 ? 1 : 0,
      };
    }).toList();
    rows.sort((left, right) =>
        right['period_key'].toString().compareTo(left['period_key'].toString()));
    return rows;
  }

  List<StatisticRow> get profitRowsForSelectedPeriod =>
      profitPeriodRows[selectedProfitPeriod.value] ?? const <StatisticRow>[];

  String get profitEmptyMessage => switch (selectedProfitPeriod.value) {
        'daily' => l10n.noDailyProfitData,
        'weekly' => l10n.noWeeklyProfitData,
        'yearly' => l10n.noYearlyProfitData,
        _ => l10n.noMonthlyAccountingData,
      };

  String formatProfitLabel(String period, StatisticRow row) => switch (period) {
        'daily' => formatDay(row['period_key']),
        'weekly' => formatWeekKey(row['period_key']),
        'monthly' => formatMonthNumber(toInt(row['month'])),
        'yearly' => row['period_key']?.toString() ?? l10n.unknown,
        _ => row['period_key']?.toString() ?? l10n.unknown,
      };

  void selectProfitPeriod(String period) {
    if (period != 'daily' &&
        period != 'weekly' &&
        period != 'monthly' &&
        period != 'yearly') {
      return;
    }
    selectedProfitPeriod.value = period;
    selectedProfitKey.value = '';
    selectedAccountingMonth.value = 0;
  }

  void selectProfitRow(StatisticRow row) {
    final key = row['period_key']?.toString() ?? '';
    if (key.isEmpty) return;
    if (selectedProfitKey.value == key) {
      selectedProfitKey.value = '';
      selectedAccountingMonth.value = 0;
      return;
    }
    selectedProfitKey.value = key;
    if (selectedProfitPeriod.value == 'monthly') {
      final monthKey = row['month_key']?.toString() ?? '';
      selectedAccountingMonth.value =
          int.tryParse(monthKey.split('-').last) ?? toInt(row['month']);
    }
  }

  Future<void> addAccountingEntry({
    required String day,
    required String kind,
    required String category,
    String? description,
    required double amount,
  }) async {
    await _accountingSource.insertEntry(_buildEntryMap(
      day: day,
      kind: kind,
      category: category,
      description: description,
      amount: amount,
    ));
    await getAccounting();
  }

  Future<void> updateAccountingEntry({
    required int id,
    required String day,
    required String kind,
    required String category,
    String? description,
    required double amount,
  }) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'A saved entry is required');
    }
    await _accountingSource.updateEntry(
      id,
      _buildEntryMap(
        day: day,
        kind: kind,
        category: category,
        description: description,
        amount: amount,
      ),
    );
    await getAccounting();
  }

  Future<void> deleteAccountingEntry(int id) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'A saved entry is required');
    }
    await _accountingSource.deleteEntry(id);
    await getAccounting();
  }

  Map<String, Object?> _buildEntryMap({
    required String day,
    required String kind,
    required String category,
    String? description,
    required double amount,
  }) {
    final normalizedKind = kind.trim().toLowerCase();
    if (normalizedKind != 'expense' && normalizedKind != 'income') {
      throw ArgumentError.value(kind, 'kind', 'Use expense or income');
    }
    final normalizedCategory = category.trim();
    if (normalizedCategory.isEmpty) {
      throw ArgumentError.value(category, 'category', 'Category is required');
    }
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(
          amount, 'amount', 'Amount must be greater than zero');
    }

    return <String, Object?>{
      'day': normalizeDay(day),
      'kind': normalizedKind,
      'category': normalizedCategory,
      'description':
          description?.trim().isEmpty == true ? null : description?.trim(),
      'amount': amount,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  void selectStatisticView(String view) {
    if (view == 'overview' || view == 'accounting') {
      selectedStatisticView.value = view;
    }
  }

  void selectAccountingMonth(int month) {
    if (month < 0 || month > 12) return;
    final next = selectedAccountingMonth.value == month ? 0 : month;
    selectedAccountingMonth.value = next;
    selectedProfitPeriod.value = 'monthly';
    selectedProfitKey.value = next == 0 ? '' : _accountingMonthKey(next);
  }

  void selectAccountingMonthKey(String key) {
    if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) return;
    if (selectedProfitKey.value == key) {
      selectedProfitKey.value = '';
      selectedAccountingMonth.value = 0;
      return;
    }
    selectedProfitPeriod.value = 'monthly';
    selectedProfitKey.value = key;
    selectedAccountingMonth.value = int.tryParse(key.split('-').last) ?? 0;
  }

  void setAccountingTypeFilter(String value) {
    if (value == 'all' || value == 'expense' || value == 'income') {
      accountingTypeFilter.value = value;
    }
  }

  void setAccountingSearchQuery(String value) {
    accountingSearchQuery.value = value;
  }

  Future<void> setAccountingDateFrom(String value) {
    final normalized = value.trim().isEmpty ? '' : normalizeDay(value);
    final to = accountingDateTo.value;
    if (normalized.isNotEmpty &&
        to.isNotEmpty &&
        normalized.compareTo(to) > 0) {
      accountingDateTo.value = normalized;
    }
    accountingDateFrom.value = normalized;
    return _queueAccountingReload();
  }

  Future<void> setAccountingDateTo(String value) {
    final normalized = value.trim().isEmpty ? '' : normalizeDay(value);
    final from = accountingDateFrom.value;
    if (normalized.isNotEmpty &&
        from.isNotEmpty &&
        normalized.compareTo(from) < 0) {
      accountingDateFrom.value = normalized;
    }
    accountingDateTo.value = normalized;
    return _queueAccountingReload();
  }

  Future<void> clearAccountingDateRange() {
    accountingDateFrom.value = '';
    accountingDateTo.value = '';
    return _queueAccountingReload();
  }

  void toggleAccountingGrouping() {
    accountingGroupByDay.value = !accountingGroupByDay.value;
  }

  void toggleAccountingSort() {
    accountingSortOrder.value =
        accountingSortOrder.value == 'desc' ? 'asc' : 'desc';
  }

  void toggleAccountingDayCollapse(String day, bool expanded) {
    if (day.isEmpty) return;
    if (expanded) {
      collapsedAccountingDays.remove(day);
    } else {
      collapsedAccountingDays.add(day);
    }
  }

  void clearAccountingFilters() {
    selectedAccountingMonth.value = 0;
    selectedProfitKey.value = '';
    accountingTypeFilter.value = 'all';
    accountingSearchQuery.value = '';
  }

  List<AccountingRow> get visibleAccountingRows {
    var rows = List<AccountingRow>.from(accountingRows);

    final period = selectedProfitPeriod.value;
    final key = selectedProfitKey.value;
    if (period == 'monthly') {
      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) {
        rows = rows
            .where(
              (row) => normalizeDayOrOriginal(row['day']).startsWith(key),
            )
            .toList();
      } else {
        final month = int.tryParse(key);
        if (month != null && month > 0) {
          rows =
              rows.where((row) => _monthFromDay(row['day']) == month).toList();
        }
      }
    } else if (key.isNotEmpty) {
      rows = rows.where((row) {
        return switch (period) {
          'daily' => normalizeDayOrOriginal(row['day']) == key,
          'weekly' => weekKeyForDay(row['day']) == key,
          'yearly' => _yearFromDay(row['day']) == key,
          _ => true,
        };
      }).toList();
    }

    final type = accountingTypeFilter.value;
    if (type != 'all') {
      rows = rows.where((row) => _kindOf(row) == type).toList();
    }

    final from = accountingDateFrom.value;
    final to = accountingDateTo.value;
    if (from.isNotEmpty || to.isNotEmpty) {
      rows = rows.where((row) {
        final day = normalizeDayOrOriginal(row['day']);
        if (from.isNotEmpty && day.compareTo(from) < 0) return false;
        if (to.isNotEmpty && day.compareTo(to) > 0) return false;
        return true;
      }).toList();
    }

    final term = accountingSearchQuery.value.trim().toLowerCase();
    if (term.isNotEmpty) {
      rows = rows.where((row) {
        final haystack = <String>[
          row['day']?.toString() ?? '',
          row['category']?.toString() ?? '',
          row['description']?.toString() ?? '',
        ].join(' ').toLowerCase();
        return haystack.contains(term);
      }).toList();
    }

    final ascending = accountingSortOrder.value == 'asc';
    rows.sort((left, right) {
      final dayCompare = (left['day']?.toString() ?? '')
          .compareTo(right['day']?.toString() ?? '');
      if (dayCompare != 0) return ascending ? dayCompare : -dayCompare;

      final idCompare = toInt(left['id']).compareTo(toInt(right['id']));
      return ascending ? idCompare : -idCompare;
    });

    return rows;
  }

  Map<String, List<AccountingRow>> get accountingDayGroups {
    final groups = <String, List<AccountingRow>>{};
    for (final row in visibleAccountingRows) {
      final day = normalizeDayOrOriginal(row['day']);
      groups.putIfAbsent(day, () => <AccountingRow>[]).add(row);
    }
    return groups;
  }

  static String _kindOf(AccountingRow row) =>
      (row['kind']?.toString() ?? 'expense').toLowerCase();

  static int? _monthFromDay(Object? value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed != null) return parsed.month;
    return null;
  }

  static String? _yearFromDay(Object? value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    return parsed?.year.toString();
  }

  static String weekKeyForDay(Object? value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed == null) return '';
    final date = DateTime.utc(parsed.year, parsed.month, parsed.day);
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final isoYear = thursday.year;
    final januaryFourth = DateTime.utc(isoYear, 1, 4);
    final firstMonday =
        januaryFourth.subtract(Duration(days: januaryFourth.weekday - 1));
    final week = (date.difference(firstMonday).inDays ~/ 7) + 1;
    return '$isoYear-W${week.toString().padLeft(2, '0')}';
  }

  static String formatWeekKey(Object? value) {
    final text = value?.toString() ?? '';
    final match = RegExp(r'^(\d{4})-W(\d{2})$').firstMatch(text);
    if (match == null) return text.isEmpty ? l10n.unknown : text;

    final year = int.tryParse(match.group(1) ?? '') ?? 0;
    final week = int.tryParse(match.group(2) ?? '') ?? 0;
    final januaryFourth = DateTime.utc(year, 1, 4);
    final firstMonday =
        januaryFourth.subtract(Duration(days: januaryFourth.weekday - 1));
    final start = firstMonday.add(Duration(days: (week - 1) * 7));
    final end = start.add(const Duration(days: 6));
    return '${l10n.weekNumber(week)} · '
        '${DateFormat.yMMMd().format(start)} – ${DateFormat.yMMMd().format(end)}';
  }

  static double toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse((value?.toString() ?? '').replaceAll(',', '')) ??
        0.0;
  }

  static int toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String normalizeDay(Object? value) {
    final parsed = DateTime.tryParse(value?.toString().trim() ?? '');
    if (parsed == null) {
      throw ArgumentError.value(value, 'day', 'Use yyyy-MM-dd');
    }
    return DateFormat('yyyy-MM-dd').format(parsed);
  }

  static String normalizeDayOrOriginal(Object? value) {
    try {
      return normalizeDay(value);
    } on ArgumentError {
      return value?.toString() ?? l10n.unknownDay;
    }
  }

  static String formatDay(Object? value) {
    final text = normalizeDayOrOriginal(value);
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text.isEmpty ? l10n.unknownDay : text;
    return DateFormat.yMMMEd().format(parsed);
  }

  static String formatMonthKey(Object? value) {
    final text = value?.toString() ?? '';
    final parsed = DateTime.tryParse('$text-01');
    if (parsed == null) return text.isEmpty ? l10n.unknownMonth : text;
    return DateFormat.yMMM().format(parsed);
  }

  static String formatMonthNumber(int month) {
    if (month < 1 || month > 12) return l10n.unknown;
    return DateFormat.MMM().format(DateTime(2000, month, 1));
  }

  static String formatAmount(Object? value) =>
      _moneyFormatter.format(toDouble(value));

  static String formatMoney(Object? value) {
    final amount = toDouble(value);
    final prefix = amount < 0 ? '-' : '';
    return '$prefix${formatAmount(amount)} ${l10n.currencySuffix}';
  }

  static String formatSignedMoney(Object? value) {
    final amount = toDouble(value);
    final prefix = amount >= 0 ? '+' : '-';
    return '$prefix${formatAmount(amount)} ${l10n.currencySuffix}';
  }
}

bool _statisticsDirty = false;

/// Mark statistics stale after a repair or accounting mutation.
/// Refreshes immediately only when the statistics controller is already alive.
void refreshStatisticsIfRegistered() {
  _statisticsDirty = true;
  if (Get.isRegistered<StaticsController>()) {
    Get.find<StaticsController>().refresh();
  }
}

/// Consume the stale flag when the statistics view is opened.
/// A freshly created controller runs refresh() from onInit, so this avoids a
/// duplicate set of queries on first visit.
void refreshStatisticsIfNeeded() {
  if (!_statisticsDirty) return;
  _statisticsDirty = false;
  if (Get.isRegistered<StaticsController>()) {
    Get.find<StaticsController>().refresh();
  }
}

void reloadStatisticsChargeIfRegistered() {
  if (Get.isRegistered<StaticsController>()) {
    Get.find<StaticsController>().reloadCharge();
  }
}
