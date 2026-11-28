// language: Dart, file: lib/views/components/statistic/accounting_dashboard.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_entry_dialog.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_entry_panel.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_kpi_strip.dart';
import 'package:fatah_workshop/views/components/statistic/profit_period_cards.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountingDashboard extends StatelessWidget {
  const AccountingDashboard({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Obx(() => Text(
                  l10n.accountingWithPeriod(
                      controller.accountingPeriodLabel.value),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                )),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => showAccountingEntryDialog(
                context: context,
                controller: controller,
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addEntry),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AccountingDateRangeField(controller: controller),
        const SizedBox(height: 12),
        Obx(() {
          final error = controller.accountingErrorMessage.value;
          if (error.isNotEmpty && !controller.isAccountingLoading.value) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      error,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => controller.getAccounting(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final net = controller.netAmount.value;
          final updated = controller.accountingUpdatedAt.value;

          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.withValues(alpha: 0.10),
                  Colors.teal.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.20)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.netProfit,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.isAccountingLoading.value
                            ? '...'
                            : StaticsController.formatSignedMoney(net),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: net >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.netFormula,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (updated.isNotEmpty)
                  Text(
                    l10n.updatedAt(updated),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        AccountingKpiStrip(controller: controller),
        const Divider(height: 36),
        ProfitPeriodCards(controller: controller),
        const SizedBox(height: 16),
        SizedBox(
          height: 340,
          child: AccountingEntryPanel(controller: controller),
        ),
      ],
    );
  }
}
