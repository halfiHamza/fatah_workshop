// language: Dart, file: lib/views/components/statistic/accounting_kpi_strip.dart, target: Flutter desktop
import 'package:fatah_workshop/controllers/settings_controller.dart';
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountingKpiStrip extends StatelessWidget {
  const AccountingKpiStrip({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.isAccountingLoading.value;

      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          AccountingKpiTile(
            label: l10n.kpiRevenue,
            value: loading
                ? '...'
                : StaticsController.formatMoney(
                    controller.accountingRevenueAmount.value),
            color: Colors.deepOrangeAccent,
            icon: Icons.build_outlined,
            tooltip: l10n.tooltipRevenue,
          ),
          AccountingKpiTile(
            label: l10n.kpiExtraIncome,
            value: loading
                ? '...'
                : StaticsController.formatMoney(
                    controller.accountingIncomeAmount.value),
            color: Colors.teal,
            icon: Icons.south_east,
            tooltip: l10n.tooltipExtraIncome,
          ),
          AccountingKpiTile(
            label: l10n.kpiExpenses,
            value: loading
                ? '...'
                : StaticsController.formatMoney(
                    controller.accountingExpenseAmount.value),
            color: Colors.red,
            icon: Icons.north_east,
            tooltip: l10n.tooltipExpenses,
          ),
          AccountingKpiTile(
            label: l10n.kpiFixedCharge,
            value: loading
                ? '...'
                : StaticsController.formatMoney(
                    controller.accountingChargeAmount.value),
            color: Colors.indigo,
            icon: Icons.calendar_month_outlined,
            tooltip: l10n.tooltipFixedCharge,
            actionLabel: l10n.settingsAction,
            onAction: () {
              if (Get.isRegistered<SettingsController>()) {
                Get.find<SettingsController>().settingsDialog(context: context);
              }
            },
          ),
          AccountingKpiTile(
            label: l10n.kpiNet,
            value: loading
                ? '...'
                : StaticsController.formatSignedMoney(
                    controller.netAmount.value),
            color: controller.netAmount.value >= 0 ? Colors.green : Colors.red,
            icon: Icons.account_balance_wallet_outlined,
            tooltip: l10n.tooltipNet,
          ),
        ],
      );
    });
  }
}

class AccountingKpiTile extends StatelessWidget {
  const AccountingKpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.tooltip,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final String? tooltip;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tile = SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              if (actionLabel != null && onAction != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 24),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      actionLabel!,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (tooltip == null) return tile;
    return Tooltip(message: tooltip!, child: tile);
  }
}
