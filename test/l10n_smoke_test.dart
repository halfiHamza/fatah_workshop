// language: Dart, file: test/l10n_smoke_test.dart, target: Flutter desktop
import 'package:fatah_workshop/controllers/locale/locale_controller.dart';
import 'package:fatah_workshop/l10n/app_localizations.dart';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('en, fr and ar catalogs resolve with core keys', () {
    for (final Locale locale in const <Locale>[
      Locale('en'),
      Locale('fr'),
      Locale('ar'),
    ]) {
      final AppLocalizations catalog = lookupAppLocalizations(locale);
      expect(catalog.navHome, isNotEmpty);
      expect(catalog.navStatistic, isNotEmpty);
      expect(catalog.settingsLanguage, isNotEmpty);
      expect(catalog.currencySuffix, isNotEmpty);
      expect(catalog.save, isNotEmpty);
      expect(catalog.dailyProfit, isNotEmpty);
      expect(catalog.weeklyProfit, isNotEmpty);
      expect(catalog.yearlyProfit, isNotEmpty);
    }
  });

  test('translations and placeholders are distinct per locale', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));

    expect(en.navHome, 'Home');
    expect(fr.navHome, 'Accueil');
    expect(ar.navHome, 'الرئيسية');
    expect(fr.receiveNumberInfo('42'), contains('42'));
    expect(ar.entriesCount(3, '12,00'), contains('3'));
    expect(ar.currencySuffix, 'د.ج');
  });

  test('locale controller restores saved language and persists changes', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      LocaleController.prefKey: 'ar',
    });
    final LocaleController controller = Get.put(LocaleController());
    await controller.initialize();

    expect(controller.locale.value.languageCode, 'ar');
    expect(Get.locale, const Locale('ar'));
    expect(lookupAppLocalizations(Get.locale!).navHome, 'الرئيسية');

    await controller.changeLocaleCode('fr');
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    expect(controller.locale.value.languageCode, 'fr');
    expect(prefs.getString(LocaleController.prefKey), 'fr');
    expect(lookupAppLocalizations(Get.locale!).navHome, 'Accueil');

    Get.delete<LocaleController>();
  });
}
