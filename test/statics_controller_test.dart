// language: Dart, file: test/statics_controller_test.dart, target: flutter test
import 'package:fatah_workshop/models/statistic/accounting_data_source.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_dashboard.dart';
import 'package:fatah_workshop/views/components/statistic/daily_statistic.dart';
import 'package:fatah_workshop/views/components/statistic/statistic_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeStatisticSource implements StatisticDataSource {
  FakeStatisticSource(this.rows);

  final List<StatisticRow> rows;

  @override
  Future<String> get dbName async => '2025.db';

  @override
  Future<List<StatisticRow>> executeQuery({
    required String query,
    List<Object?>? args,
  }) async {
    final year = args?.isNotEmpty == true ? args!.first?.toString() : null;
    final scoped = year == null
        ? rows
        : rows
            .where((row) => row['day']?.toString().startsWith(year) ?? false)
            .toList();

    if (query.contains('GROUP BY day')) {
      return scoped;
    }
    if (query.contains('WHERE day = ?')) {
      final day = args?.first?.toString();
      return scoped.where((row) => row['day']?.toString() == day).toList();
    }
    if (query.contains('month_key')) {
      final grouped = <String, StatisticRow>{};
      for (final row in scoped) {
        final key = row['day']?.toString().substring(0, 7) ?? '';
        final entry = grouped.putIfAbsent(
          key,
          () => <String, Object?>{
            'month_key': key,
            'total': 0.0,
            'items': 0,
          },
        );
        entry['total'] = StaticsController.toDouble(entry['total']) +
            StaticsController.toDouble(row['price']);
        entry['items'] = StaticsController.toInt(entry['items']) + 1;
      }
      final result = grouped.values.toList();
      result.sort((a, b) => b['month_key'].toString().compareTo(
            a['month_key'].toString(),
          ));
      return result;
    }
    if (query.contains("strftime('%m', day)")) {
      final grouped = <String, StatisticRow>{};
      for (final row in scoped) {
        final key = row['day']?.toString().substring(5, 7) ?? '';
        final entry = grouped.putIfAbsent(
          key,
          () => <String, Object?>{
            'month': key,
            'total': 0.0,
          },
        );
        entry['total'] = StaticsController.toDouble(entry['total']) +
            StaticsController.toDouble(row['price']);
      }
      final result = grouped.values.toList();
      result.sort(
        (a, b) => a['month'].toString().compareTo(b['month'].toString()),
      );
      return result;
    }
    if (query.contains('SUM(CAST(price AS REAL))')) {
      return scoped.isEmpty
          ? <StatisticRow>[
              {'total': null}
            ]
          : <StatisticRow>[
              {
                'total': scoped.fold<double>(
                  0,
                  (sum, row) => sum + StaticsController.toDouble(row['price']),
                ),
              }
            ];
    }
    return <StatisticRow>[];
  }
}

class FakeAccountingDataSource implements AccountingDataSource {
  FakeAccountingDataSource([List<AccountingRow>? rows])
      : _rows = List<AccountingRow>.from(rows ?? const <AccountingRow>[]) {
    _nextId = _rows.fold<int>(
          0,
          (largest, row) => largest > StaticsController.toInt(row['id'])
              ? largest
              : StaticsController.toInt(row['id']),
        ) +
        1;
  }

  final List<AccountingRow> _rows;
  late int _nextId;

  @override
  Future<List<AccountingRow>> query({
    required String query,
    List<Object?>? args,
  }) async {
    final year = args?.isNotEmpty == true ? args!.first?.toString() : null;
    final rows = _rows
        .where(
          (row) =>
              year == null ||
              (row['day']?.toString().startsWith(year) ?? false),
        )
        .map((row) => Map<String, Object?>.from(row))
        .toList();
    rows.sort((a, b) => b['day'].toString().compareTo(a['day'].toString()));
    return rows;
  }

  @override
  Future<int> insertEntry(Map<String, Object?> entry) async {
    final id = _nextId++;
    _rows.add(<String, Object?>{...entry, 'id': id});
    return id;
  }

  @override
  Future<int> updateEntry(int id, Map<String, Object?> entry) async {
    final index = _rows.indexWhere(
      (row) => StaticsController.toInt(row['id']) == id,
    );
    if (index < 0) return 0;
    _rows[index] = <String, Object?>{..._rows[index], ...entry, 'id': id};
    return 1;
  }

  @override
  Future<int> deleteEntry(int id) async {
    final before = _rows.length;
    _rows.removeWhere((row) => StaticsController.toInt(row['id']) == id);
    return before - _rows.length;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<StaticsController> buildController(
    List<StatisticRow> rows, {
    List<AccountingRow>? accountingRows,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StaticsController.chargeKey: 5000,
    });
    return StaticsController(
      dataSource: FakeStatisticSource(rows),
      accountingDataSource: FakeAccountingDataSource(accountingRows),
      sharedPref: await SharedPreferences.getInstance(),
    );
  }

  test('adapter normalizes dynamic rows into typed statistic rows', () async {
    final source = SqlDbStatisticDataSource.raw(
      rawQuery: ({required query, args}) async => <dynamic>[
        <String, Object?>{'day': '2025-01-01', 'total': 10},
        <dynamic, dynamic>{'day': '2025-01-02', 'total': 20},
      ],
      dbName: Future.value('2025.db'),
    );

    final rows = await source.executeQuery(query: 'SELECT 1');

    expect(rows, isA<List<StatisticRow>>());
    expect(rows.first['day'], '2025-01-01');
    expect(rows.last['total'], 20);
  });

  test('monthly cards and chart use the active year and fill missing months',
      () async {
    final controller = await buildController([
      <String, Object?>{'day': '2025-01-05', 'price': '100.5', 'item': 'a'},
      <String, Object?>{'day': '2025-01-20', 'price': 200, 'item': 'b'},
      <String, Object?>{'day': '2024-01-10', 'price': 9999, 'item': 'old'},
      <String, Object?>{'day': '2025-03-02', 'price': 50, 'item': 'c'},
    ]);

    await controller.refresh();

    expect(controller.activeYear, '2025');
    expect(controller.totalLabel.value, 'TOTAL OF 2025');
    expect(controller.chargeAmount.value, 5000);
    expect(controller.cardData.length, 2);
    expect(controller.cardData.first['month_key'], '2025-03');
    expect(controller.cardData.first['items'], 1);
    expect(controller.flSpots.length, 12);
    expect(controller.flSpots[0]['total'], 300.5);
    expect(controller.flSpots[1]['total'], 0.0);
    expect(controller.flSpots[2]['total'], 50.0);
    expect(controller.yearlyAmount.value, 350.5);
  });

  test('accounting entries affect monthly and yearly net', () async {
    final controller = await buildController(
      [
        <String, Object?>{'day': '2025-01-05', 'price': 1000, 'item': 'repair'},
      ],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-10',
          'kind': 'expense',
          'category': 'rent',
          'description': 'January rent',
          'amount': 200,
        },
        <String, Object?>{
          'id': 2,
          'day': '2025-01-15',
          'kind': 'income',
          'category': 'sale',
          'description': 'old parts',
          'amount': 100,
        },
        <String, Object?>{
          'id': 3,
          'day': '2024-12-15',
          'kind': 'expense',
          'category': 'old',
          'description': 'last year',
          'amount': 9999,
        },
      ],
    );

    await controller.refresh();

    expect(controller.accountingRows.length, 2);
    expect(controller.accountingExpenseAmount.value, 200);
    expect(controller.accountingIncomeAmount.value, 100);
    expect(controller.accountingChargeAmount.value, 5000);
    expect(controller.netAmount.value, -4100);

    final january = controller.accountingCards.singleWhere(
      (row) => StaticsController.toInt(row['month']) == 1,
    );
    expect(january['revenue'], 1000);
    expect(january['income'], 100);
    expect(january['expenses'], 200);
    expect(january['charge'], 5000);
    expect(january['net'], -4100);

    final february = controller.accountingCards.singleWhere(
      (row) => StaticsController.toInt(row['month']) == 2,
    );
    expect(february['charge'], 0);
    expect(february['net'], 0);
  });

  test('daily, weekly, monthly and yearly profits derive from one ledger',
      () async {
    final controller = await buildController(
      [
        <String, Object?>{'day': '2025-01-05', 'price': 1000, 'item': 'a'},
        <String, Object?>{'day': '2025-01-12', 'price': 500, 'item': 'b'},
        <String, Object?>{'day': '2025-02-03', 'price': 200, 'item': 'c'},
      ],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-05',
          'kind': 'expense',
          'category': 'parts',
          'amount': 100,
        },
        <String, Object?>{
          'id': 2,
          'day': '2025-01-06',
          'kind': 'income',
          'category': 'sale',
          'amount': 50,
        },
        <String, Object?>{
          'id': 3,
          'day': '2025-01-12',
          'kind': 'expense',
          'category': 'rent',
          'amount': 20,
        },
        <String, Object?>{
          'id': 4,
          'day': '2025-02-03',
          'kind': 'income',
          'category': 'sale',
          'amount': 30,
        },
      ],
    );

    await controller.refresh();

    final daily = controller.profitPeriodRows['daily']!;
    expect(daily.map((row) => row['period_key']).toList(), <String>[
      '2025-02-03',
      '2025-01-12',
      '2025-01-06',
      '2025-01-05',
    ]);
    expect(daily.first['net'], 230);
    expect(daily.last['net'], 900);
    expect(daily.first['charge'], 0);

    final weekly = controller.profitPeriodRows['weekly']!;
    expect(weekly.map((row) => row['period_key']).toList(), <String>[
      '2025-W06',
      '2025-W02',
      '2025-W01',
    ]);
    expect(
      weekly.singleWhere((row) => row['period_key'] == '2025-W02')['net'],
      530,
    );
    expect(StaticsController.formatWeekKey('2025-W02'), contains('WEEK 2'));

    final monthly = controller.profitPeriodRows['monthly']!;
    expect(
      monthly.singleWhere((row) => StaticsController.toInt(row['month']) == 1)['net'],
      -3570,
    );

    final yearly = controller.profitPeriodRows['yearly']!;
    expect(yearly.single['period_key'], '2025');
    expect(yearly.single['charge'], 10000);
    expect(yearly.single['net'], -8340);

    controller.selectProfitPeriod('weekly');
    controller.selectProfitRow(
      weekly.singleWhere((row) => row['period_key'] == '2025-W02'),
    );
    expect(controller.visibleAccountingRows.length, 2);

    controller.selectProfitPeriod('daily');
    controller.selectProfitRow(daily.last);
    expect(controller.visibleAccountingRows.length, 1);
    expect(controller.visibleAccountingRows.single['category'], 'parts');
  });

  test('accounting filters narrow visible rows without changing totals',
      () async {
    final controller = await buildController(
      [],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-10',
          'kind': 'expense',
          'category': 'rent',
          'amount': 200,
        },
        <String, Object?>{
          'id': 2,
          'day': '2025-03-02',
          'kind': 'income',
          'category': 'sale',
          'amount': 50,
        },
      ],
    );
    await controller.refresh();

    controller.selectAccountingMonth(1);
    expect(controller.visibleAccountingRows.length, 1);
    expect(controller.visibleAccountingRows.single['category'], 'rent');

    controller.setAccountingTypeFilter('income');
    expect(controller.visibleAccountingRows, isEmpty);

    controller.clearAccountingFilters();
    controller.setAccountingSearchQuery('sale');
    expect(controller.visibleAccountingRows.single['category'], 'sale');
    expect(controller.accountingExpenseAmount.value, 200);
  });

  test('string amounts normalize before accounting aggregation', () async {
    final controller = await buildController(
      [
        <String, Object?>{'day': '2025-01-05', 'price': 1000, 'item': 'repair'},
      ],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-10',
          'kind': 'expense',
          'category': 'parts',
          'amount': '250.50',
        },
      ],
    );

    await controller.refresh();

    expect(controller.accountingExpenseAmount.value, closeTo(250.5, 0.001));
    expect(controller.netAmount.value, closeTo(-4250.5, 0.001));
  });

  testWidgets('expanded daily cards keep their own item lists', (tester) async {
    final controller = await buildController([
      <String, Object?>{'day': '2025-01-05', 'price': 100.0, 'item': 'alpha'},
      <String, Object?>{'day': '2025-01-20', 'price': 200.0, 'item': 'beta'},
    ]);

    await controller.refresh();
    await controller.loadDailyDetails('2025-01-05');
    await controller.loadDailyDetails('2025-01-20');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DailyStatics(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    final tiles = find.byType(ExpansionTile);
    expect(tiles, findsNWidgets(2));

    await tester.tap(tiles.at(0));
    await tester.pumpAndSettle();
    await tester.tap(tiles.at(1));
    await tester.pumpAndSettle();

    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsOneWidget);
  });

  testWidgets('accounting dashboard exposes net, KPIs, and entries',
      (tester) async {
    final controller = await buildController(
      [
        <String, Object?>{'day': '2025-01-05', 'price': 1000, 'item': 'repair'},
      ],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-10',
          'kind': 'expense',
          'category': 'rent',
          'description': 'January rent',
          'amount': 200,
        },
      ],
    );
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 1100,
              child: AccountingDashboard(controller: controller),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ACCOUNTING — 2025'), findsOneWidget);
    expect(find.text('NET PROFIT'), findsOneWidget);
    expect(find.text('EXTRA INCOME'), findsOneWidget);
    expect(find.text('MONTHLY PROFIT'), findsOneWidget);
    expect(find.text('ADD ENTRY'), findsWidgets);
    expect(find.text('rent'), findsOneWidget);

    await tester.tap(find.text('WEEKLY'));
    await tester.pumpAndSettle();

    expect(find.text('WEEKLY PROFIT'), findsOneWidget);
  });

  test('add and delete accounting entries refresh totals', () async {
    final controller = await buildController(
      [
        <String, Object?>{'day': '2025-01-05', 'price': 1000, 'item': 'repair'},
      ],
      accountingRows: [
        <String, Object?>{
          'id': 1,
          'day': '2025-01-10',
          'kind': 'expense',
          'category': 'rent',
          'amount': 200,
        },
      ],
    );
    await controller.refresh();

    await controller.addAccountingEntry(
      day: '2025-01-20',
      kind: 'expense',
      category: 'parts',
      description: 'motherboard',
      amount: 50,
    );

    expect(controller.accountingExpenseAmount.value, 250);
    expect(controller.netAmount.value, -4250);

    final added = controller.accountingRows.singleWhere(
      (row) => row['category'] == 'parts',
    );
    await controller.deleteAccountingEntry(
      StaticsController.toInt(added['id']),
    );

    expect(controller.accountingExpenseAmount.value, 200);
    expect(controller.netAmount.value, -4200);
  });

  test('daily details stay keyed by day', () async {
    final controller = await buildController([
      <String, Object?>{'day': '2025-01-05', 'price': '100.5', 'item': 'a'},
      <String, Object?>{'day': '2025-03-02', 'price': 50, 'item': 'c'},
    ]);

    await controller.refresh();
    await controller.loadDailyDetails('2025-01-05');
    await controller.loadDailyDetails('2025-03-02');

    expect(controller.dailyDetails['2025-01-05']!.single['item'], 'a');
    expect(controller.dailyDetails['2025-03-02']!.single['item'], 'c');

    controller.toggleDay('2025-03-02', false);
    expect(controller.expandedDays.contains('2025-03-02'), isFalse);
  });

  testWidgets('statistic tabs react to observable period label',
      (tester) async {
    final controller = await buildController([]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StatisticTabs(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('ALL YEARS'), findsOneWidget);

    await controller.refresh();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('2025'), findsOneWidget);
  });
}
