// language: Dart, file: lib/views/components/statistic/accounting_month_cards.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountingMonthCards extends StatelessWidget {
  const AccountingMonthCards({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.monthlyProfit,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 132,
          child: Obx(() {
            if (controller.isAccountingLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.accountingErrorMessage.value.isNotEmpty) {
              return Center(
                child: Text(
                  controller.accountingErrorMessage.value,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              );
            }
            if (controller.accountingCards.isEmpty) {
              return Center(
                  child: Text(l10n.noMonthlyAccountingData));
            }

            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.accountingCards.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final row = controller.accountingCards[index];
                final month = StaticsController.toInt(row['month']);
                final monthKey = row['month_key']?.toString() ?? '';
                final selected = controller.selectedProfitPeriod.value ==
                        'monthly' &&
                    controller.selectedProfitKey.value == monthKey;
                final net = StaticsController.toDouble(row['net']);

                return SizedBox(
                  width: 190,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => monthKey.isEmpty
                        ? controller.selectAccountingMonth(month)
                        : controller.selectAccountingMonthKey(monthKey),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: selected ? Colors.blue : Colors.transparent,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              monthKey.isEmpty
                                  ? StaticsController.formatMonthNumber(month)
                                  : StaticsController.formatMonthKey(monthKey),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color:
                                    selected ? Colors.blue : Colors.teal[700],
                              ),
                            ),
                            Text(
                              StaticsController.formatSignedMoney(net),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: net >= 0 ? Colors.green : Colors.red,
                              ),
                            ),
                            _MonthLine(
                              label: l10n.incomeMinusExpenses,
                              value: StaticsController.toDouble(row['income']) -
                                  StaticsController.toDouble(row['expenses']),
                              color: Colors.teal,
                            ),
                            Tooltip(
                              message: l10n.fixedChargeTooltip,
                              child: _MonthLine(
                                label: l10n.charge,
                                value:
                                    -StaticsController.toDouble(row['charge']),
                                color: Colors.indigo,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

class _MonthLine extends StatelessWidget {
  const _MonthLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10),
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            StaticsController.formatMoney(value),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
