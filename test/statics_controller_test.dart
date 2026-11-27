// language: Dart, file: test/statics_controller_test.dart, target: flutter test
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/views/components/statistic/daily_statistic.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<StaticsController> buildController(List<StatisticRow> rows) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StaticsController.chargeKey: 5000,
    });
    return StaticsController(
      dataSource: FakeStatisticSource(rows),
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
}
