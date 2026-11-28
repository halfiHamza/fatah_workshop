// language: Dart, file: test/performance_regression_test.dart, target: flutter test
// *Locks the batch-update and debounce behavior that keeps weak machines responsive.*
import 'dart:async';
import 'dart:io';

import 'package:fatah_workshop/controllers/home/index_controller.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/home/home_list_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dbDir;

  Future<void> seedRows(int count) async {
    expect(
      await SqlDb.createNewDatabase('2091'),
      DatabaseCreationResult.created,
    );
    final Database db = await databaseFactoryFfi.openDatabase(
      '${dbDir.path}${Platform.pathSeparator}2091.db',
    );
    final Batch batch = db.batch();
    for (int i = 0; i < count; i++) {
      batch.insert('repair', <String, Object?>{
        'day': '2091-01-01',
        'receive_n': i,
        'item': 'laptop $i',
        'price': 100.0 + i,
        'level': i % 3,
      });
    }
    await batch.commit(noResult: true);
    await db.close();
  }

  setUp(() async {
    dbDir = await Directory.systemTemp.createTemp('fatah_perf_');
    SqlDb.databasesPathOverride = dbDir.path;
    SharedPreferences.setMockInitialValues(<String, Object>{
      '_databaseName': '2091.db',
    });
  });

  tearDown(() async {
    await SqlDb.reset();
    SqlDb.databasesPathOverride = null;
    Get.reset();
    if (dbDir.existsSync()) {
      dbDir.deleteSync(recursive: true);
    }
  });

  test('getData publishes one list notification for many rows', () async {
    await seedRows(120);
    final DataController controller = DataController();
    addTearDown(controller.onClose);

    int notifications = 0;
    final StreamSubscription<List<dynamic>> subscription =
        controller.data.stream.skip(1).listen((_) => notifications++);

    await controller.getData();

    expect(controller.data, hasLength(120));
    expect(notifications, 1);
    await subscription.cancel();
  });

  test('search waits for the debounce window before querying', () async {
    await seedRows(3);
    final DataController controller = DataController();
    addTearDown(controller.onClose);

    int notifications = 0;
    final StreamSubscription<List<dynamic>> subscription =
        controller.data.stream.skip(1).listen((_) => notifications++);

    controller.setSearch('laptop');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(notifications, 0);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(notifications, 1);
    expect(controller.data, hasLength(3));
    await subscription.cancel();
  });

  test('page selection updates the observable index directly', () {
    final PagesController pages = PagesController();
    addTearDown(pages.onClose);

    final List<int> seen = <int>[];
    final StreamSubscription<int> subscription =
        pages.selectedPage.listen(seen.add);

    pages.setSelectedPage(1);
    pages.setSelectedPage(0);

    expect(seen, <int>[1, 0]);
    expect(pages.pageController.initialPage, 0);
    subscription.cancel();
  });
}
