// language: Dart, file: lib/views/components/statistic/yairly_amount.dart, target: Flutter desktop
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class YearlyAmount extends StatelessWidget {
  const YearlyAmount({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() => Text(
              controller.totalLabel.value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            )),
        const SizedBox(width: 10),
        Obx(() => Text(
              StaticsController.formatMoney(controller.yearlyAmount.value),
              style: TextStyle(
                letterSpacing: 2,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: 'Audiowide',
                color: Colors.grey[500],
              ),
            )),
      ],
    );
  }
}
