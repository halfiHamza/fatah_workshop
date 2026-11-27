// language: Dart, file: lib/views/components/statistic/daily_statistic.dart, target: Flutter desktop
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class DailyStatics extends StatelessWidget {
  DailyStatics({Key? key, required this.controller}) : super(key: key);

  final StaticsController controller;
  final NumberFormat money = NumberFormat('#,##0.00', 'en_US');

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            'DAILY AMOUNT',
            style: TextStyle(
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
              return const Center(child: Text('NO DAILY DATA YET!'));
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
                      '${money.format(total)} DZD',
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
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text('NO ITEMS FOR THIS DAY'),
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
                                item['item']?.toString() ?? 'Unknown item',
                              ),
                              trailing: Text(
                                '${money.format(StaticsController.toDouble(item['price']))} DZD',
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
