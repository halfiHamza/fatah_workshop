// language: Dart, file: lib/views/pages/home.dart, target: Flutter desktop
// *Only the filter chip row observes level flags; a flag flip no longer rebuilds the form and charts.*
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/home/home_list_view_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fatah_workshop/views/components/home/home_list_view.dart';
import 'package:fatah_workshop/views/components/home/input_form.dart';
import 'package:fatah_workshop/views/components/home/level_charts.dart';
import 'package:fatah_workshop/views/components/home/work_state_chart.dart';
import 'package:fatah_workshop/views/components/home/search_input.dart';

class HomePage extends StatefulWidget {
  final SharedPreferences sharedPref;
  const HomePage({super.key, required this.sharedPref});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataController dataController = Get.put(DataController());

  void _toggleLevel(int level, RxBool flag) {
    flag.value = !flag.value;
    if (flag.value) {
      if (!dataController.levels.contains(level)) {
        dataController.levels.add(level);
      }
    } else {
      dataController.levels.remove(level);
    }
    dataController.getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(
            child: Row(
              children: <Widget>[
                InputForm(sharedPref: widget.sharedPref),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[SearchInput()],
                      ),
                      const Row(
                        children: <Widget>[
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: <Widget>[
                                  LevelPieChart(),
                                  WorkLineChart(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Obx(
                        () => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 25,
                          ),
                          child: Row(
                            children: <Widget>[
                              FilterChip(
                                label: Text(l10n.filterHard),
                                selected: dataController.hard.value,
                                onSelected: (_) =>
                                    _toggleLevel(2, dataController.hard),
                              ),
                              const SizedBox(width: 20),
                              FilterChip(
                                label: Text(l10n.filterMedium),
                                selected: dataController.medium.value,
                                onSelected: (_) =>
                                    _toggleLevel(1, dataController.medium),
                              ),
                              const SizedBox(width: 20),
                              FilterChip(
                                label: Text(l10n.filterNormal),
                                selected: dataController.normal.value,
                                onSelected: (_) =>
                                    _toggleLevel(0, dataController.normal),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GetBuilder<DataController>(
                          builder: (_) => const DataGridView(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
