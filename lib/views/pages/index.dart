// language: Dart, file: lib/views/pages/index.dart, target: Flutter desktop
// *One lazily built page at a time: no full-page opacity or scale layer is composited.*
import 'dart:ui';

import 'package:fatah_workshop/controllers/home/index_controller.dart';
import 'package:fatah_workshop/views/components/common/navigation_bar.dart';
import 'package:fatah_workshop/views/components/common/titlebar.dart';
import 'package:fatah_workshop/views/pages/home.dart';
import 'package:fatah_workshop/views/pages/statistic.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Index extends StatefulWidget {
  final SharedPreferences sharedPref;
  const Index({super.key, required this.sharedPref});

  @override
  State<Index> createState() => _IndexState();
}

class _IndexState extends State<Index> {
  final PagesController pagesController = Get.put(PagesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: const <PointerDeviceKind>{
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
          },
        ),
        child: Column(
          children: <Widget>[
            const CustomTitleBar(),
            Expanded(
              child: Stack(
                children: <Widget>[
                  PageView.builder(
                    controller: pagesController.pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 2,
                    onPageChanged: pagesController.setSelectedPage,
                    itemBuilder: (BuildContext context, int index) {
                      return index == 0
                          ? HomePage(sharedPref: widget.sharedPref)
                          : StatisticPage(sharedPref: widget.sharedPref);
                    },
                  ),
                  Positioned(
                    right: 24,
                    top: 18,
                    child: NavBar(sharedPref: widget.sharedPref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
