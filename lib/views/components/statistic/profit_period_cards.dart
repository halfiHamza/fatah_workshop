// language: Dart, file: lib/views/components/statistic/profit_period_cards.dart, target: Flutter desktop
// *Daily/weekly rows are pre-charge; monthly/yearly rows include one charge per active month.*
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfitPeriodCards extends StatelessWidget {
  const ProfitPeriodCards({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final period = controller.selectedProfitPeriod.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                _titleFor(period),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: <ButtonSegment<String>>[
                  ButtonSegment(value: 'daily', label: Text(l10n.periodDaily)),
                  ButtonSegment(value: 'weekly', label: Text(l10n.periodWeekly)),
                  ButtonSegment(
                    value: 'monthly',
                    label: Text(l10n.monthlyProfitPeriod),
                  ),
                  ButtonSegment(value: 'yearly', label: Text(l10n.periodYearly)),
                ],
                selected: <String>{period},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    controller.selectProfitPeriod(selection.first);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 132,
            child: _cardsFor(period),
          ),
        ],
      );
    });
  }

  String _titleFor(String period) => switch (period) {
        'daily' => l10n.dailyProfit,
        'weekly' => l10n.weeklyProfit,
        'yearly' => l10n.yearlyProfit,
        _ => l10n.monthlyProfit,
      };

  Widget _cardsFor(String period) {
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

    final rows = controller.profitRowsForSelectedPeriod;
    if (rows.isEmpty) {
      return Center(child: Text(controller.profitEmptyMessage));
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: rows.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, index) {
        final row = rows[index];
        final key = row['period_key']?.toString() ?? '';
        final selected = controller.selectedProfitKey.value == key;
        final label = controller.formatProfitLabel(period, row);
        final net = StaticsController.toDouble(row['net']);
        final incomeMinusExpenses = StaticsController.toDouble(row['income']) -
            StaticsController.toDouble(row['expenses']);
        final showCharge = period == 'monthly' || period == 'yearly';

        return SizedBox(
          width: 190,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => controller.selectProfitRow(row),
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
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.blue : Colors.teal[700],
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
                    _ProfitLine(
                      label: l10n.incomeMinusExpenses,
                      value: incomeMinusExpenses,
                      color: Colors.teal,
                    ),
                    if (showCharge)
                      Tooltip(
                        message: l10n.fixedChargeTooltip,
                        child: _ProfitLine(
                          label: l10n.charge,
                          value: -StaticsController.toDouble(row['charge']),
                          color: Colors.indigo,
                        ),
                      )
                    else
                      Text(
                        l10n.profitBeforeCharge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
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
  }
}

class _ProfitLine extends StatelessWidget {
  const _ProfitLine({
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
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
        Text(
          StaticsController.formatSignedMoney(value),
          style: TextStyle(fontSize: 11, color: color),
        ),
      ],
    );
  }
}
