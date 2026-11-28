// language: Dart, file: lib/views/components/statistic/accounting_entry_dialog.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/accounting_data_source.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AccountingEntryDialog extends StatefulWidget {
  const AccountingEntryDialog({
    super.key,
    required this.controller,
    this.entry,
  });

  final StaticsController controller;
  final AccountingRow? entry;

  @override
  State<AccountingEntryDialog> createState() => _AccountingEntryDialogState();
}

class _AccountingEntryDialogState extends State<AccountingEntryDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController dayController;
  late final TextEditingController categoryController;
  late final TextEditingController descriptionController;
  late final TextEditingController amountController;
  late String kind;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    dayController = TextEditingController(
      text: entry == null
          ? DateFormat('yyyy-MM-dd').format(DateTime.now())
          : StaticsController.normalizeDayOrOriginal(entry['day']),
    );
    categoryController =
        TextEditingController(text: entry?['category']?.toString() ?? '');
    descriptionController =
        TextEditingController(text: entry?['description']?.toString() ?? '');
    amountController = TextEditingController(
      text: entry == null
          ? ''
          : StaticsController.toDouble(entry['amount']).toStringAsFixed(2),
    );
    kind = entry?['kind']?.toString().toLowerCase() ?? 'expense';
    if (kind != 'income') kind = 'expense';
  }

  @override
  void dispose() {
    dayController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(
      amountController.text.trim().replaceAll(',', ''),
    );
    if (amount == null) return;

    try {
      if (widget.entry == null) {
        await widget.controller.addAccountingEntry(
          day: dayController.text.trim(),
          kind: kind,
          category: categoryController.text,
          description: descriptionController.text,
          amount: amount,
        );
      } else {
        await widget.controller.updateAccountingEntry(
          id: StaticsController.toInt(widget.entry!['id']),
          day: dayController.text.trim(),
          kind: kind,
          category: categoryController.text,
          description: descriptionController.text,
          amount: amount,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(error.toString()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.entry != null;

    return AlertDialog(
      title: Text(
        editing ? l10n.editAccountingEntry : l10n.addAccountingEntry,
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: <ButtonSegment<String>>[
                  ButtonSegment(
                    value: 'expense',
                    label: Text(l10n.filterExpense),
                  ),
                  ButtonSegment(
                    value: 'income',
                    label: Text(l10n.filterIncome),
                  ),
                ],
                selected: <String>{kind},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    setState(() => kind = selection.first);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: dayController,
                decoration: InputDecoration(
                  labelText: l10n.day,
                  hintText: l10n.dayHint,
                ),
                validator: validateDay,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: categoryController,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.category),
                validator: (value) {
                  if ((value?.trim() ?? '').isEmpty) {
                    return l10n.categoryRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(labelText: l10n.description),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  hintText: '0.00',
                ),
                validator: (value) {
                  final amount = double.tryParse(
                    (value?.trim() ?? '').replaceAll(',', ''),
                  );
                  if (amount == null || !amount.isFinite || amount <= 0) {
                    return l10n.amountPositive;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: save, child: Text(l10n.save)),
      ],
    );
  }

  String? validateDay(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      return l10n.useDateFormat;
    }
    final parsed = DateTime.tryParse(text);
    if (parsed == null || DateFormat('yyyy-MM-dd').format(parsed) != text) {
      return l10n.useValidDate;
    }
    return null;
  }
}

Future<bool?> showAccountingEntryDialog({
  required BuildContext context,
  required StaticsController controller,
  AccountingRow? entry,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AccountingEntryDialog(
      controller: controller,
      entry: entry,
    ),
  );
}
