// language: Dart, file: lib/controllers/home/index_controller.dart, target: Flutter desktop
// *Navigation is one observable index plus a plain PageController; no transform animation runs.*
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class PagesController extends GetxController {
  final RxInt selectedPage = 0.obs;
  final PageController pageController = PageController();

  void changePage(int index) {
    if (index < 0 || index > 1) return;
    selectedPage.value = index;
    if (pageController.hasClients && pageController.page?.round() != index) {
      pageController.jumpToPage(index);
    }
    if (index == 1) refreshStatisticsIfNeeded();
  }

  void setSelectedPage(int index) {
    if (index < 0 || index > 1) return;
    selectedPage.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
