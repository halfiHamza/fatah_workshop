// language: Dart, file: lib/views/pages/statistic.dart, target: Flutter desktop
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/views/components/common/banner.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_dashboard.dart';
import 'package:fatah_workshop/views/components/statistic/daily_statistic.dart';
import 'package:fatah_workshop/views/components/statistic/month_line_chart.dart';
import 'package:fatah_workshop/views/components/statistic/monthly_statistic.dart';
import 'package:fatah_workshop/views/components/statistic/statistic_tabs.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatisticPage extends StatefulWidget {
  final SharedPreferences sharedPref;

  const StatisticPage({super.key, required this.sharedPref});

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> {
  late final StaticsController staticsController;

  @override
  void initState() {
    staticsController = Get.isRegistered<StaticsController>()
        ? Get.find<StaticsController>()
        : Get.put(StaticsController(sharedPref: widget.sharedPref));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(
                left: 35,
                top: 30,
                bottom: 12,
                right: 150,
              ),
              child: BannerLogo(),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 35, right: 35),
              child: StatisticTabs(controller: staticsController),
            ),
            const Divider(height: 30),
            Padding(
              padding: const EdgeInsets.only(left: 35, right: 35),
              child: Obx(() {
                if (staticsController.selectedStatisticView.value ==
                    'accounting') {
                  return AccountingDashboard(controller: staticsController);
                }
                return _Overview(controller: staticsController);
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        MonthsLineChart(controller: controller),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: MonthlyStatic(controller: controller),
        ),
        const Divider(height: 50),
        SizedBox(
          height: 430,
          child: DailyStatics(controller: controller),
        ),
      ],
    );
  }
}
