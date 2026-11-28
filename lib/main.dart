import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:fatah_workshop/controllers/locale/locale_controller.dart';
import 'package:fatah_workshop/controllers/theme/theme_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:fatah_workshop/l10n/app_localizations.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ui/themes.dart';
import 'views/pages/index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ThemeController themeController = Get.put(ThemeController());
  final LocaleController localeController = Get.put(LocaleController());
  await localeController.initialize();

  final SharedPreferences sharedPref = await SharedPreferences.getInstance();
  String? themePref = sharedPref.getString('theme');
  if (themePref == null) {
    themePref = 'light';
    await sharedPref.setString('theme', themePref);
  }
  themeController.themeMode.value = themePref;
  // Statistics queries start only when the statistics page is first opened.
  Get.lazyPut<StaticsController>(
    () => StaticsController(sharedPref: sharedPref),
    fenix: true,
  );
  // debugPaintLayerBordersEnabled = true;
  runApp(GetMaterialApp(
    debugShowCheckedModeBanner: false,
    themeMode: themePref == 'light' ? ThemeMode.light : ThemeMode.dark,
    theme: CustomTheme.customLightTheme,
    darkTheme: CustomTheme.customDarkTheme,
    locale: localeController.locale.value,
    fallbackLocale: const Locale('en'),
    supportedLocales: localeController.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
// ignore: deprecated_member_use
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
// ignore: deprecated_member_use
      GlobalCupertinoLocalizations.delegate,
    ],
    initialRoute: "/",
    getPages: [
      GetPage(
        name: '/',
        page: () => Index(
          sharedPref: sharedPref,
        ),
      ),
    ],
  ));
  doWhenWindowReady(() {
    const initialSize = Size(1200, 980);
    appWindow.minSize = initialSize;
    appWindow.size = initialSize;
    appWindow.alignment = Alignment.center;
    appWindow.show();
  });
}
