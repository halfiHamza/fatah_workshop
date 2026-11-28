// language: Dart, file: test/create_database_test.dart, target: flutter test
// *Database creation is exercised in a temporary directory; the real catalog is untouched.*
import 'dart:io';

import 'package:fatah_workshop/controllers/locale/locale_controller.dart';
import 'package:fatah_workshop/controllers/settings_controller.dart';
import 'package:fatah_workshop/l10n/app_localizations.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/common/database_schema.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dbDir;

  String pathFor(String fileName) =>
      '${dbDir.path}${Platform.pathSeparator}$fileName';

  setUp(() async {
    dbDir = await Directory.systemTemp.createTemp('fatah_create_db_');
    SqlDb.databasesPathOverride = dbDir.path;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.locale = const Locale('en');
  });

  tearDown(() async {
    SqlDb.databasesPathOverride = null;
    await SqlDb.reset();
    Get.reset();
    if (dbDir.existsSync()) {
      dbDir.deleteSync(recursive: true);
    }
  });

  test('creates a shaped database file and refuses to overwrite it', () async {
    expect(
      await SqlDb.createNewDatabase('2088'),
      DatabaseCreationResult.created,
    );
    expect(File(pathFor('2088.db')).existsSync(), isTrue);

    final Database db = await databaseFactoryFfi.openDatabase(
      pathFor('2088.db'),
    );
    addTearDown(db.close);

    final List<Map<String, Object?>> tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(
      tables.map((row) => row['name']),
      containsAll(<String>['repair', accountingTableName]),
    );
    expect(
      await tableColumns(db, 'repair'),
      containsAll(<String>['serial_number', 'picture_a', 'picture_b', 'picture_c']),
    );

    await db.insert('repair', <String, Object?>{
      'day': '2088-01-01',
      'receive_n': 1,
      'item': 'sentinel',
    });
    expect(
      await SqlDb.createNewDatabase('2088.db'),
      DatabaseCreationResult.exists,
    );
    expect(
      await db.rawQuery("SELECT item FROM repair WHERE item = 'sentinel'"),
      hasLength(1),
    );
  });

  test('rejects malformed years without creating a file', () async {
    for (final String name in <String>['', '88', '20881', 'abcd', '../2088']) {
      expect(
        await SqlDb.createNewDatabase(name),
        DatabaseCreationResult.invalidName,
      );
    }
    expect(dbDir.listSync(), isEmpty);
  });

  testWidgets('settings create row activates the new database', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(LocaleController());
    final SettingsController controller = Get.put(SettingsController());

    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () => controller.settingsDialog(context: context),
              child: const Text('open settings'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open settings'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '2099');
    expect(
      find.byTooltip(lookupAppLocalizations(const Locale('en')).createDatabase),
      findsOneWidget,
    );
    await tester.runAsync(() => controller.createDatabase('2099'));
    await tester.pumpAndSettle();

    expect(File(pathFor('2099.db')).existsSync(), isTrue);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('_databaseName'), '2099.db');
    expect(controller.dbFiles, contains('2099.db'));
    expect(controller.selectedFile.value, '2099.db');
    expect(controller.changed.value, isTrue);
    expect(find.text('2099.db'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
