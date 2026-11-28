// language: Dart, file: test/navigation_bar_layout_test.dart, target: Flutter desktop
import 'package:fatah_workshop/controllers/home/index_controller.dart';
import 'package:fatah_workshop/controllers/locale/locale_controller.dart';
import 'package:fatah_workshop/controllers/theme/theme_controller.dart';
import 'package:fatah_workshop/l10n/app_localizations.dart';
import 'package:fatah_workshop/views/components/common/navigation_bar.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('top menu row fits localized labels in Arabic', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'theme': 'light',
      LocaleController.prefKey: 'ar',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    Get.put(LocaleController());
    Get.put(ThemeController());
    Get.put(PagesController());
    Get.locale = const Locale('ar');

    await tester.pumpWidget(GetMaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
// ignore: deprecated_member_use
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
// ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: NavBar(sharedPref: prefs)),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(NavBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الإحصائيات'), findsOneWidget);
  });
}
