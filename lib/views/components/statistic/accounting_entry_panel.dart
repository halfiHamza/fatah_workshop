// language: Dart, file: lib/views/components/statistic/accounting_entry_panel.dart, target: Flutter desktop
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/statistic/accounting_data_source.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/views/components/statistic/accounting_entry_dialog.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AccountingEntryPanel extends StatelessWidget {
  const AccountingEntryPanel({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.accountingEntries,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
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
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AccountingSearchField(controller: controller),
            Obx(() => DropdownButton<String>(
                  value: controller.accountingTypeFilter.value,
                  items: <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'all', child: Text(l10n.filterAllTypes)),
                    DropdownMenuItem(value: 'expense', child: Text(l10n.filterExpense)),
                    DropdownMenuItem(value: 'income', child: Text(l10n.filterIncome)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      controller.setAccountingTypeFilter(value);
                    }
                  },
                )),
            Obx(() => DropdownButton<int>(
                  value: controller.selectedAccountingMonth.value,
                  items: [
                    DropdownMenuItem<int>(
                        value: 0, child: Text(l10n.filterAllMonths)),
                    for (var month = 1; month <= 12; month++)
                      DropdownMenuItem<int>(
                        value: month,
                        child: Text(StaticsController.formatMonthNumber(month)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.selectAccountingMonth(value);
                  },
                )),
            Obx(() => IconButton(
                  tooltip: controller.accountingSortOrder.value == 'desc'
                      ? l10n.sortOldestFirst
                      : l10n.sortNewestFirst,
                  icon: Icon(
                    controller.accountingSortOrder.value == 'desc'
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                  ),
                  onPressed: controller.toggleAccountingSort,
                )),
            Obx(() => IconButton(
                  tooltip: controller.accountingGroupByDay.value
                      ? l10n.groupShowFlat
                      : l10n.groupByDay,
                  icon: Icon(
                    controller.accountingGroupByDay.value
                        ? Icons.view_agenda_outlined
                        : Icons.list_alt,
                  ),
                  onPressed: controller.toggleAccountingGrouping,
                )),
            TextButton(
              onPressed: controller.clearAccountingFilters,
              child: Text(l10n.clearFilters),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Obx(() {
            if (controller.isAccountingLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.accountingErrorMessage.value.isNotEmpty) {
              return _ErrorState(controller: controller);
            }

            final rows = controller.visibleAccountingRows;
            if (rows.isEmpty) {
              return _EmptyState(controller: controller);
            }

            return controller.accountingGroupByDay.value
                ? _GroupedEntries(controller: controller)
                : _FlatEntries(controller: controller);
          }),
        ),
      ],
    );
  }
}

class AccountingSearchField extends StatefulWidget {
  const AccountingSearchField({super.key, required this.controller});

  final StaticsController controller;

  @override
  State<AccountingSearchField> createState() => _AccountingSearchFieldState();
}

class _AccountingSearchFieldState extends State<AccountingSearchField> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.accountingSearchQuery.value,
    );
  }

  @override
  void didUpdateWidget(covariant AccountingSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.controller.accountingSearchQuery.value;
    if (_textController.text != value) {
      _textController.value = _textController.value.copyWith(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: TextField(
        controller: _textController,
        decoration: InputDecoration(
          labelText: l10n.searchEntries,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
        ),
        onChanged: widget.controller.setAccountingSearchQuery,
      ),
    );
  }
}

class AccountingDateRangeField extends StatelessWidget {
  const AccountingDateRangeField({super.key, required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final from = controller.accountingDateFrom.value;
      final to = controller.accountingDateTo.value;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 160,
            child: _DateRangeButton(
              label: from.isEmpty
                  ? l10n.fromDate
                  : StaticsController.formatDay(from),
              onPressed: () => _pickDate(context, isStart: true),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward, size: 16),
          const SizedBox(width: 6),
          SizedBox(
            width: 160,
            child: _DateRangeButton(
              label: to.isEmpty
                  ? l10n.toDate
                  : StaticsController.formatDay(to),
              onPressed: () => _pickDate(context, isStart: false),
            ),
          ),
          IconButton(
            tooltip: l10n.clearDateRange,
            icon: const Icon(Icons.event_busy, size: 18),
            onPressed: from.isEmpty && to.isEmpty
                ? null
                : controller.clearAccountingDateRange,
          ),
        ],
      );
    });
  }

  Future<void> _pickDate(BuildContext context, {required bool isStart}) async {
    final from = controller.accountingDateFrom.value;
    final to = controller.accountingDateTo.value;
    final startBound =
        from.isEmpty ? DateTime(1990) : DateTime.tryParse(from) ?? DateTime(1990);
    final endBound =
        to.isEmpty ? DateTime(9999) : DateTime.tryParse(to) ?? DateTime(9999);
    final first = isStart ? DateTime(1990) : startBound;
    final last = isStart ? endBound : DateTime(9999);
    final current = DateTime.tryParse(isStart ? from : to);
    final initial = _clampDate(current ?? DateTime.now(), first, last);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null) return;

    final value = DateFormat('yyyy-MM-dd').format(picked);
    if (isStart) {
      await controller.setAccountingDateFrom(value);
    } else {
      await controller.setAccountingDateTo(value);
    }
  }

  static DateTime _clampDate(DateTime value, DateTime first, DateTime last) {
    if (value.isBefore(first)) return first;
    if (value.isAfter(last)) return last;
    return value;
  }
}

class _DateRangeButton extends StatelessWidget {
  const _DateRangeButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_month, size: 16),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            controller.accountingErrorMessage.value,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => controller.getAccounting(),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    final filtered = controller.accountingRows.isNotEmpty;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            filtered
                ? l10n.noEntriesMatchFilter
                : l10n.noAccountingEntries,
            style: const TextStyle(color: Colors.grey),
          ),
          if (filtered)
            TextButton(
              onPressed: controller.clearAccountingFilters,
              child: Text(l10n.clearFilters),
            ),
        ],
      ),
    );
  }
}

class _GroupedEntries extends StatelessWidget {
  const _GroupedEntries({required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    final groups = controller.accountingDayGroups;

    return ListView.builder(
      itemCount: groups.length,
      itemBuilder: (_, index) {
        final entry = groups.entries.elementAt(index);
        final day = entry.key;
        final rows = entry.value;
        final dayIncome = rows.fold<double>(
          0,
          (sum, row) => row['kind']?.toString().toLowerCase() == 'income'
              ? sum + StaticsController.toDouble(row['amount'])
              : sum,
        );
        final dayExpense = rows.fold<double>(
          0,
          (sum, row) => row['kind']?.toString().toLowerCase() == 'expense'
              ? sum + StaticsController.toDouble(row['amount'])
              : sum,
        );
        final dayNet = dayIncome - dayExpense;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ExpansionTile(
            key: ValueKey(day),
            initiallyExpanded:
                !controller.collapsedAccountingDays.contains(day),
            onExpansionChanged: (expanded) {
              controller.toggleAccountingDayCollapse(day, expanded);
            },
            title: Text(
              StaticsController.formatDay(day),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              l10n.entriesCount(
                rows.length,
                StaticsController.formatSignedMoney(dayNet),
              ),
              style: TextStyle(
                color: dayNet >= 0 ? Colors.green : Colors.red,
              ),
            ),
            children: rows
                .map(
                  (row) => _AccountingEntryRow(
                    row: row,
                    controller: controller,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

class _FlatEntries extends StatelessWidget {
  const _FlatEntries({required this.controller});

  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    final rows = controller.visibleAccountingRows;

    return ListView.separated(
      itemCount: rows.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) => _AccountingEntryRow(
        row: rows[index],
        controller: controller,
      ),
    );
  }
}

class _AccountingEntryRow extends StatelessWidget {
  const _AccountingEntryRow({
    required this.row,
    required this.controller,
  });

  final AccountingRow row;
  final StaticsController controller;

  @override
  Widget build(BuildContext context) {
    final isIncome = row['kind']?.toString().toLowerCase() == 'income';
    final amount = StaticsController.toDouble(row['amount']);
    final category = row['category']?.toString() ?? l10n.unknownCategory;
    final description = row['description']?.toString().trim() ?? '';

    return ListTile(
      dense: true,
      leading: Icon(
        isIncome ? Icons.south_east : Icons.north_east,
        color: isIncome ? Colors.green : Colors.red,
      ),
      title: Text(
        category,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${StaticsController.normalizeDayOrOriginal(row['day'])}'
        '${description.isEmpty ? '' : ' • $description'}',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: SizedBox(
        width: 190,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                StaticsController.formatSignedMoney(
                    isIncome ? amount : -amount),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isIncome ? Colors.green : Colors.red,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.editEntry,
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () => showAccountingEntryDialog(
                context: context,
                controller: controller,
                entry: row,
              ),
            ),
            IconButton(
              tooltip: l10n.deleteEntry,
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: () => _confirmDelete(context, row),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AccountingRow row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteAccountingEntryTitle),
        content: Text(
          l10n.deleteEntryConfirm(
            row['category']?.toString() ?? l10n.unknownCategory,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await controller
          .deleteAccountingEntry(StaticsController.toInt(row['id']));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(error.toString()),
          ),
        );
      }
    }
  }
}
