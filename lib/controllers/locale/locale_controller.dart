// language: Dart, file: lib/controllers/locale/locale_controller.dart, target: Flutter desktop
// *Get.updateLocale forces a reassemble so const widgets also pick up the new locale.*
import 'dart:ui';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends GetxController {
  static const String prefKey = 'language';
  static const Locale defaultLocale = Locale('en');
  static const List<Locale> availableLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  final Rx<Locale> locale = defaultLocale.obs;

  List<Locale> get supportedLocales => List<Locale>.unmodifiable(availableLocales);

  Future<void> initialize() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedCode = prefs.getString(prefKey);
    final Locale resolved = availableLocales.firstWhere(
      (Locale item) => item.languageCode == savedCode,
      orElse: () => defaultLocale,
    );
    await _apply(resolved, prefs);
  }

  Future<void> changeLocaleCode(String code) async {
    final Locale selected = availableLocales.firstWhere(
      (Locale item) => item.languageCode == code,
      orElse: () => defaultLocale,
    );
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await _apply(selected, prefs);
  }

  Future<void> _apply(Locale next, SharedPreferences prefs) async {
    locale.value = next;
    Get.locale = next;
    Intl.defaultLocale = next.languageCode;
    await initializeDateFormatting(next.languageCode);
    await prefs.setString(prefKey, next.languageCode);
    await Get.updateLocale(next);
  }
}
