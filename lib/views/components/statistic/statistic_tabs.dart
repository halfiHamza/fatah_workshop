// language: Dart, file: lib/views/components/statistic/statistic_tabs.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatisticTabs extends StatelessWidget {
  const StatisticTabs({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Obx(() => SegmentedButton<String>(
              showSelectedIcon: false,
              segments: <ButtonSegment<String>>[
                ButtonSegment(
                  value: 'overview',
                  label: Text(l10n.tabOverview),
                ),
                ButtonSegment(
                  value: 'accounting',
                  label: Text(l10n.tabAccounting),
                ),
              ],
              selected: <String>{controller.selectedStatisticView.value},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  controller.selectStatisticView(selection.first);
                }
              },
            )),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.30)),
              ),
              child: Text(
                controller.accountingPeriodLabel.value,
                style: const TextStyle(
                  color: Colors.blue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            )),
        IconButton(
          tooltip: l10n.refreshStatistics,
          onPressed: () => controller.refresh(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }
}
