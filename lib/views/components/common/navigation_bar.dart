// language: Dart, file: lib/views/components/common/navigation_bar.dart, target: Flutter desktop
// *Horizontal top-right menu row: destination buttons stay observable while settings/theme sit at the end.*
import 'package:fatah_workshop/controllers/home/index_controller.dart';
import 'package:fatah_workshop/controllers/settings_controller.dart';
import 'package:fatah_workshop/controllers/theme/theme_controller.dart';
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavBar extends StatelessWidget {
  final SharedPreferences sharedPref;

  const NavBar({super.key, required this.sharedPref});

  @override
  Widget build(BuildContext context) {
    final PagesController indexing = Get.find();
    final ThemeController themeController = Get.find();
    final SettingsController settingsController =
        Get.isRegistered<SettingsController>()
            ? Get.find<SettingsController>()
            : Get.put(SettingsController());

    return Obx(() {
      final bool isDark = themeController.themeMode.value == 'dark';
      final int selected = indexing.selectedPage.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isDark
              ? const Color.fromRGBO(66, 67, 70, 0.94)
              : const Color.fromRGBO(255, 255, 255, 0.96),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.18),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _MenuButton(
              icon: FluentIcons.home_20_regular,
              label: l10n.navHome,
              selected: selected == 0,
              onPressed: () => indexing.changePage(0),
            ),
            _MenuButton(
              icon: FluentIcons.chart_multiple_20_regular,
              label: l10n.navStatistic,
              selected: selected == 1,
              onPressed: () => indexing.changePage(1),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 40,
              height: 40,
              child: Tooltip(
                message: l10n.settingsAction,
                child: IconButton(
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 40, height: 40),
                  onPressed: () {
                    settingsController.settingsDialog(context: context);
                    settingsController.databaseFiles();
                  },
                  icon: const Icon(FluentIcons.settings_20_regular),
                ),
              ),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints.tightFor(width: 40, height: 40),
                onPressed: () async {
                  await themeController.changeTheme();
                },
                icon: Icon(
                  isDark
                      ? FluentIcons.weather_sunny_20_regular
                      : FluentIcons.weather_moon_20_regular,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 18,
          color: selected ? Colors.lightBlue : null,
        ),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.lightBlue : null,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
