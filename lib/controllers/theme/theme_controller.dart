import 'package:fatah_workshop/ui/themes.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  late RxString themeMode = ''.obs;

  Future changeTheme() async {
    final SharedPreferences sharedPref = await SharedPreferences.getInstance();
    if (Get.isDarkMode) {
      themeMode.value = 'light';
      Get.changeThemeMode(ThemeMode.light);
      Get.changeTheme(CustomTheme.customLightTheme);
      await sharedPref.setString('theme', 'light');
    } else {
      themeMode.value = 'dark';
      Get.changeThemeMode(ThemeMode.dark);
      Get.changeTheme(CustomTheme.customDarkTheme);
      await sharedPref.setString('theme', 'dark');
    }
  }

  @override
  void onInit() async {
    final SharedPreferences sharedPref = await SharedPreferences.getInstance();
    String? theme = sharedPref.getString('theme');
    if (theme != null) {
      themeMode.value = theme;
    } else {
      themeMode.value = 'light';
    }
    super.onInit();
  }
}
