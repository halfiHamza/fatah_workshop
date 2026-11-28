// language: Dart, file: lib/views/components/statistic/monthly_statistic.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MonthlyStatic extends StatelessWidget {
  MonthlyStatic({Key? key, required this.controller}) : super(key: key);

  final StaticsController controller;

  final List<Color> gradientColors = [
    const Color(0xff23b6e6),
    const Color(0xff02d39a),
    const Color(0xff05e3e6),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox(
          height: 195,
          width: 330,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (controller.errorMessage.value.isNotEmpty) {
        return SizedBox(
          height: 195,
          width: 330,
          child: Center(
            child: Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        );
      }
      if (controller.cardData.isEmpty) {
        return SizedBox(
          height: 195,
          width: 330,
          child: Center(child: Text(l10n.noMonthlyData)),
        );
      }

      return Row(
        children: List.generate(controller.cardData.length, (index) {
          final row = controller.cardData[index];
          final total = StaticsController.toDouble(row['total']);
          final net = total - controller.chargeAmount.value;
          final items = StaticsController.toInt(row['items']);

          return SizedBox(
            height: 195,
            width: 330,
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Card(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                        gradient: LinearGradient(
                          colors: gradientColors
                              .map((color) => color.withValues(alpha: 0.1))
                              .toList(),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              StaticsController.formatMonthKey(
                                  row['month_key']),
                              style: TextStyle(
                                color: Colors.teal[600],
                                fontSize: 16.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 18.0,
                        bottom: 18.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Icon(
                                FluentIcons.phone_laptop_20_regular,
                                size: 35,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.items,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '$items',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    l10n.totalAmount,
                                    style:
                                        const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    StaticsController.formatMoney(total),
                                    style: const TextStyle(
                                      color: Colors.deepOrangeAccent,
                                      fontSize: 16.0,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Column(
                                children: [
                                  Text(
                                    l10n.afterCharge,
                                    style:
                                        const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    StaticsController.formatMoney(net),
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 16.0,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      );
    });
  }
}
