import 'package:flutter/material.dart';

import '../../models/entry.dart';
import '../../models/month_summary.dart';
import '../home/widgets/transaction_tile.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.transactions,
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onEdit,
    required this.onDelete,
  });

  final List<HouseholdTransaction> transactions;
  final DateTime selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<HouseholdTransaction> onEdit;
  final ValueChanged<HouseholdTransaction> onDelete;

  @override
  Widget build(BuildContext context) {
    final selectedYearMonth = yearMonthFromDate(selectedMonth);
    final monthlyTransactions = transactionsForMonth(
      transactions,
      selectedYearMonth,
    );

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
        Expanded(
          child: monthlyTransactions.isEmpty
              ? const Center(child: Text('Keine Buchungen in diesem Monat.'))
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: monthlyTransactions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final transaction = monthlyTransactions[index];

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
}
