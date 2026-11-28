// language: Dart, file: lib/views/components/statistic/daily_statistic.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class DailyStatics extends StatelessWidget {
  const DailyStatics({Key? key, required this.controller}) : super(key: key);

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            l10n.dailyAmount,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.blue,
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.errorMessage.value.isNotEmpty) {
              return Center(
                child: Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            if (controller.dailyData.isEmpty) {
              return Center(child: Text(l10n.noDailyData));
            }

            return ResponsiveGridList(
              horizontalGridMargin: 20,
              verticalGridMargin: 20,
              minItemWidth: 500,
              minItemsPerRow: 1,
              children: List.generate(controller.dailyData.length, (index) {
                final row = controller.dailyData[index];
                final day = row['day']?.toString() ?? '';
                final total = StaticsController.toDouble(row['total']);

                return Card(
                  child: ExpansionTile(
                    key: ValueKey(day),
                    onExpansionChanged: (expanded) {
                      controller.toggleDay(day, expanded);
                    },
                    title: Text(
                      StaticsController.formatDay(day),
                      style: const TextStyle(
                        fontSize: 16,
                        letterSpacing: 1.0,
                      ),
                    ),
                    trailing: Text(
                      StaticsController.formatMoney(total),
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.green[500],
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    children: [
                      Obx(() {
                        final details = controller.dailyDetails[day] ??
                            const <StatisticRow>[];
                        if (details.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(l10n.noItemsForThisDay),
                          );
                        }
                        return Column(
                          children: List.generate(details.length, (itemIndex) {
                            final item = details[itemIndex];
                            return ListTile(
                              leading: const Icon(
                                FluentIcons.phone_laptop_20_regular,
                              ),
                              title: Text(
                                item['item']?.toString() ?? l10n.unknownItem,
                              ),
                              trailing: Text(
                                StaticsController.formatMoney(item['price']),
                                style: const TextStyle(fontSize: 16.0),
                              ),
                            );
                          }),
                        );
                      }),
                    ],
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }
}
