import 'dart:io';
import 'package:fatah_workshop/controllers/locale/locale_controller.dart';
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/common/database_restore.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  SettingsController() {
    databaseFiles();
  }
  late RxList dbFiles = [].obs;
  late RxString selectedFile = "".obs;
  late RxInt dropDownValue = 0.obs;
  late RxBool chargeValidate = true.obs;
  late RxBool changed = false.obs;
  late RxBool empty = false.obs;
  late RxString databaseFeedback = ''.obs;
  final chargeController = TextEditingController();
  final databaseName = TextEditingController();
  SqlDb database = SqlDb();
  final LocaleController localeController = Get.find<LocaleController>();

  String get changeMsg => l10n.restartNotice;

  chargeAmount({int value = 0}) async {
    final SharedPreferences sharedPref = await SharedPreferences.getInstance();
    int? chargePref = sharedPref.getInt("charge");
    if (value > 0) {
      await sharedPref.setInt("charge", value);
      reloadStatisticsChargeIfRegistered();
    } else {
      chargeController.text =
          (chargePref ?? StaticsController.defaultMonthlyCharge).toString();
    }
  }

  databaseFiles() async {
    final SharedPreferences sharedPref = await SharedPreferences.getInstance();
    var dbPref = sharedPref.getString("_databaseName");
    String databaseName = dbPref != null
        ? dbPref.toString()
        : '${DateTime.now().year.toString()}.db';
    dbFiles.clear();
    Directory dbDir = Directory(SqlDb.databasesPath);
    if (!dbDir.existsSync()) {
      dropDownValue.value = -1;
      selectedFile.value = databaseName;
      return;
    }
    await for (var entity in dbDir.list(recursive: true, followLinks: false)) {
      dbFiles.add(entity.path.split('\\').last);
    }
    int index = dbFiles.indexOf(databaseName);
    if (index < 0 && dbFiles.isNotEmpty) {
      index = 0;
    }
    dropDownValue.value = index;
    selectedFile.value = dbFiles.isNotEmpty ? dbFiles[index] : databaseName;
  }

  Future<DatabaseCreationResult> createDatabase(String input) async {
    final DatabaseCreationResult result = await SqlDb.createNewDatabase(input);
    switch (result) {
      case DatabaseCreationResult.invalidName:
        databaseFeedback.value = l10n.invalidDatabaseYear;
        break;
      case DatabaseCreationResult.exists:
        databaseFeedback.value = l10n.databaseAlreadyExists;
        break;
      case DatabaseCreationResult.created:
        final String fileName = '${SqlDb.normalizeDatabaseName(input)}.db';
        final SharedPreferences sharedPref =
            await SharedPreferences.getInstance();
        await sharedPref.setString('_databaseName', fileName);
        await SqlDb.reset();
        await databaseFiles();
        final int index = dbFiles.indexOf(fileName);
        if (index >= 0) {
          dropDownValue.value = index;
          selectedFile.value = fileName;
        }
        databaseName.clear();
        changed.value = true;
        databaseFeedback.value = l10n.databaseCreated;
        break;
    }
    return result;
  }

  settingsDialog({required BuildContext context}) async {
    DbRestore dbRestore = Get.put(DbRestore());
    showGeneralDialog(
      context: context,
      barrierLabel: l10n.settingsAction,
      barrierDismissible: false,
// ignore: deprecated_member_use
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (context, __, ___) {
        return Obx(() => Center(
              child: SizedBox(
                width: 600,
                height: 700,
                child: Scaffold(
                  body: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      children: [
                        const Divider(),
                        // language settings
                        Row(
                          children: [
                            const Icon(Icons.language),
                            const SizedBox(width: 5),
                            Text(
                              l10n.settingsLanguage,
                              style: const TextStyle(
                                fontSize: 18,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            DropdownButton<String>(
                              value: localeController.locale.value.languageCode,
                              items: [
                                DropdownMenuItem(
                                  value: 'en',
                                  child: Text(l10n.languageEnglish),
                                ),
                                DropdownMenuItem(
                                  value: 'fr',
                                  child: Text(l10n.languageFrench),
                                ),
                                DropdownMenuItem(
                                  value: 'ar',
                                  child: Text(l10n.languageArabic),
                                ),
                              ],
                              onChanged: (String? code) {
                                if (code != null) {
                                  localeController.changeLocaleCode(code);
                                }
                              },
                            ),
                          ],
                        ),
                        const Divider(),
                        // database settings
                        Row(
                          children: [
                            const Icon(FluentIcons.database_48_regular),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(
                              l10n.databaseTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          children: [
                            SizedBox(
                              width: 200,
                              child: TextField(
                                controller: databaseName,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                maxLength: 4,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(
                                      borderSide: BorderSide(width: 0.5)),
                                  label: Text(
                                    l10n.createDatabaseName,
                                    style: const TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.w600),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => createDatabase(databaseName.text),
                              tooltip: l10n.createDatabase,
                              icon: const Icon(
                                FluentIcons.checkbox_arrow_right_24_regular,
                                size: 28,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        Obx(() => databaseFeedback.value.isEmpty
                            ? const SizedBox()
                            : Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  databaseFeedback.value,
                                  style: TextStyle(
                                      color: Get.isDarkMode
                                          ? Colors.grey
                                          : Colors.green[800]),
                                ),
                              )),
                        const Divider(),
                        SizedBox(
                          height: 150,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      l10n.databaseFileLabel,
                                      style: const TextStyle(fontSize: 14),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  DropdownButton(
                                    underline: null,
                                    value: dropDownValue.value,
                                    items: List.generate(
                                        dbFiles.length,
                                        (index) => DropdownMenuItem(
                                              value: index,
                                              child: Text(
                                                dbFiles[index],
                                                style: const TextStyle(
                                                    fontSize: 14),
                                              ),
                                            )),
                                    onChanged: (int? value) {
                                      dropDownValue.value = value!;
                                    },
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  IconButton(
                                      hoverColor: Colors.green[200],
                                      onPressed: () async {
                                        final SharedPreferences sharedPref =
                                            await SharedPreferences
                                                .getInstance();
                                        await sharedPref.setString(
                                          '_databaseName',
                                          dbFiles[dropDownValue.value],
                                        );
                                        await SqlDb.reset();
                                        changed.value = true;
                                      },
                                      tooltip: l10n.selectDatabase,
                                      icon: Icon(
                                        FluentIcons.select_all_on_24_regular,
                                        color: Colors.green[800],
                                        size: 24,
                                      )),
                                  const SizedBox(
                                    width: 20,
                                  ),
                                ],
                              ),
                              Obx(() => changed.value
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        changeMsg,
                                        style: TextStyle(
                                            color: Get.isDarkMode
                                                ? Colors.grey
                                                : Colors.grey[800]),
                                      ),
                                    )
                                  : const SizedBox()),
                              Row(
                                children: [
                                  Text(l10n.restoreDatabaseLabel),
                                  const SizedBox(width: 10),
                                  IconButton(
                                      onPressed: () async {
                                        FilePickerResult? result =
                                            await FilePicker.pickFiles(
                                                initialDirectory: "databases",
                                                type: FileType.custom,
                                                allowedExtensions: ['db']);
                                        if (result != null) {
                                          String filePath = result
                                              .files.single.path
                                              .toString();
                                          dbRestore.progress.value = true;
                                          await dbRestore.readDbFile(filePath);
                                          empty.value = false;
                                        } else {
                                          empty.value = true;
                                        }
                                        dbRestore.progress.value = false;
                                        await databaseFiles();
                                      },
                                      tooltip: l10n.selectDatabaseFile,
                                      icon: const Icon(
                                          FluentIcons.folder_20_regular)),
                                  const SizedBox(
                                    width: 30,
                                  ),
                                  empty.value
                                      ? Text(
                                          l10n.emptyDatabaseFile,
                                          style: TextStyle(
                                              color: Get.isDarkMode
                                                  ? Colors.grey
                                                  : Colors.grey[800]),
                                        )
                                      : const SizedBox()
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Obx(() => dbRestore.progress.value
                            ? const LinearProgressIndicator(
                                color: Colors.lightBlue,
                              )
                            : const SizedBox()),
                        // monthly charge
                        const Divider(),
                        Row(
                          children: [
                            const Icon(FluentIcons.chart_multiple_20_regular),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(
                              l10n.monthlyChargeTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        const SizedBox(
                          height: 20,
                        ),
                        // text field
                        Row(
                          children: [
                            SizedBox(
                              width: 200,
                              child: TextField(
                                controller: chargeController,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  label: Text(
                                    l10n.chargeAmount,
                                    textAlign: TextAlign.center,
                                  ),
                                  errorText: chargeValidate.value
                                      ? null
                                      : l10n.mustBeNumber,
                                ),
                                onChanged: (value) {
                                  if (value.isNotEmpty) {
                                    if (value.isNumericOnly) {
                                      chargeValidate.value = true;
                                      chargeAmount(value: int.parse(value));
                                    } else {
                                      chargeValidate.value = false;
                                    }
                                  } else {
                                    chargeValidate.value = true;
                                  }
                                },
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  floatingActionButton: FloatingActionButton(
                    onPressed: () {
                      Get.delete<DbRestore>();
                      Get.back();
                    },
                    backgroundColor: Colors.redAccent,
                    child: const Icon(
                      FluentIcons.arrow_exit_20_regular,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ));
      },
      transitionBuilder: (_, anim, __, child) {
        Tween<Offset> tween;
        if (anim.status == AnimationStatus.reverse) {
          tween = Tween(begin: const Offset(0, -1), end: Offset.zero);
        } else {
          tween = Tween(begin: const Offset(0, 1), end: Offset.zero);
        }

        return SlideTransition(
          position: tween.animate(anim),
          child: FadeTransition(
            opacity: anim,
            child: child,
          ),
        );
      },
    );
  }

  @override
  void onInit() {
    databaseFiles();
    chargeAmount();
    super.onInit();
  }
}

class ColorPick extends StatefulWidget {
  const ColorPick({Key? key}) : super(key: key);

  @override
  State<ColorPick> createState() => _ColorPickState();
}

class _ColorPickState extends State<ColorPick> {
  List<dynamic> colors = [
    Colors.purple,
    Colors.orange,
    Colors.green,
    Colors.blue,
    Colors.cyan,
    Colors.teal
  ];
  List<bool> selected = [false, false, false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: List.generate(colors.length, (index) {
          return IconButton(
              key: UniqueKey(),
              isSelected: selected[index],
              onPressed: () {
                setState(() {
                  selected[index] = !selected[index];
                });
              },
              splashColor: colors[index][300],
              hoverColor: colors[index][200],
              selectedIcon: Icon(Icons.circle, color: colors[index]),
              icon: Icon(Icons.circle_outlined, color: colors[index]));
        }),
      ),
    );
  }
}
