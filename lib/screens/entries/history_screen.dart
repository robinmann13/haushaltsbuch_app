import 'package:flutter/material.dart';

import '../../core/utils/money_utils.dart';
import '../../models/entry.dart';
import '../../models/month_summary.dart';
import '../home/widgets/transaction_tile.dart';

enum HistoryFilter { all, expenses, income }

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.transactions,
    required this.selectedMonth,
    required this.filter,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onFilterChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final List<HouseholdTransaction> transactions;
  final DateTime selectedMonth;
  final HistoryFilter filter;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<HistoryFilter> onFilterChanged;
  final ValueChanged<HouseholdTransaction> onEdit;
  final ValueChanged<HouseholdTransaction> onDelete;

  @override
  Widget build(BuildContext context) {
    final selectedYearMonth = yearMonthFromDate(selectedMonth);
    final monthlyTransactions = transactionsForMonth(
      transactions,
      selectedYearMonth,
    );
    final visibleTransactions = _visibleTransactions(monthlyTransactions);
    final summary = MonthSummary.fromTransactions(monthlyTransactions);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Vorheriger Monat',
              ),
              Text(
                selectedYearMonth,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Naechster Monat',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Text('${monthlyTransactions.length} Buchungen'),
              Text('Ausgaben: ${formatAmount(summary.expenseCent)}'),
              Text('Einnahmen: ${formatAmount(summary.incomeCent)}'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<HistoryFilter>(
              segments: const [
                ButtonSegment(value: HistoryFilter.all, label: Text('Alle')),
                ButtonSegment(
                  value: HistoryFilter.expenses,
                  label: Text('Ausgaben'),
                ),
                ButtonSegment(
                  value: HistoryFilter.income,
                  label: Text('Einnahmen'),
                ),
              ],
              selected: {filter},
              onSelectionChanged: (selection) =>
                  onFilterChanged(selection.first),
            ),
          ),
        ),
        Expanded(
          child: visibleTransactions.isEmpty
              ? Center(child: Text(_emptyMessage))
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: visibleTransactions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final transaction = visibleTransactions[index];

                    return TransactionTile(
                      transaction: transaction,
                      onEdit: () => onEdit(transaction),
                      onDelete: () => onDelete(transaction),
                    );
                  },
                ),
        ),
      ],
    );
  }

  List<HouseholdTransaction> _visibleTransactions(
    List<HouseholdTransaction> monthlyTransactions,
  ) {
    return switch (filter) {
      HistoryFilter.all => monthlyTransactions,
      HistoryFilter.expenses =>
        monthlyTransactions
            .where((transaction) => transaction.type == TransactionType.expense)
            .toList(),
      HistoryFilter.income =>
        monthlyTransactions
            .where((transaction) => transaction.type == TransactionType.income)
            .toList(),
    };
  }

  String get _emptyMessage {
    return switch (filter) {
      HistoryFilter.all => 'Keine Buchungen in diesem Monat.',
      HistoryFilter.expenses => 'Keine Ausgaben in diesem Monat.',
      HistoryFilter.income => 'Keine Einnahmen in diesem Monat.',
    };
  }
}
