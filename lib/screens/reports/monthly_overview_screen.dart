import 'package:flutter/material.dart';

import '../../models/entry.dart';
import '../../models/month_summary.dart';
import '../../screens/home/widgets/month_summary_card.dart';

enum OverviewMode { month, year }

class MonthlyOverviewScreen extends StatefulWidget {
  const MonthlyOverviewScreen({
    super.key,
    required this.transactions,
    required this.selectedMonth,
    required this.selectedExpenseCategory,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onPreviousYear,
    required this.onNextYear,
    required this.onCategorySelected,
    required this.onClearCategory,
  });

  final List<HouseholdTransaction> transactions;
  final DateTime selectedMonth;
  final String? selectedExpenseCategory;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPreviousYear;
  final VoidCallback onNextYear;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onClearCategory;

  @override
  State<MonthlyOverviewScreen> createState() => _MonthlyOverviewScreenState();
}

class _MonthlyOverviewScreenState extends State<MonthlyOverviewScreen> {
  OverviewMode _mode = OverviewMode.month;

  @override
  Widget build(BuildContext context) {
    final selectedYearMonth = yearMonthFromDate(widget.selectedMonth);
    final monthlyTransactions = transactionsForMonth(
      widget.transactions,
      selectedYearMonth,
    );
    final yearlyTransactions = widget.transactions
        .where(
          (transaction) => transaction.date.year == widget.selectedMonth.year,
        )
        .toList();
    final summary = MonthSummary.fromTransactions(
      _mode == OverviewMode.month ? monthlyTransactions : yearlyTransactions,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        SegmentedButton<OverviewMode>(
          segments: const [
            ButtonSegment(value: OverviewMode.month, label: Text('Monat')),
            ButtonSegment(value: OverviewMode.year, label: Text('Jahr')),
          ],
          selected: {_mode},
          onSelectionChanged: (selection) {
            setState(() {
              _mode = selection.first;
            });
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _mode == OverviewMode.month
                  ? widget.onPreviousMonth
                  : widget.onPreviousYear,
              icon: const Icon(Icons.chevron_left),
              tooltip: _mode == OverviewMode.month
                  ? 'Vorheriger Monat'
                  : 'Vorheriges Jahr',
            ),
            Text(
              _mode == OverviewMode.month
                  ? selectedYearMonth
                  : widget.selectedMonth.year.toString(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            IconButton(
              onPressed: _mode == OverviewMode.month
                  ? widget.onNextMonth
                  : widget.onNextYear,
              icon: const Icon(Icons.chevron_right),
              tooltip: _mode == OverviewMode.month
                  ? 'Naechster Monat'
                  : 'Naechstes Jahr',
            ),
          ],
        ),
        const SizedBox(height: 12),
        MonthSummaryCard(
          title: _mode == OverviewMode.month
              ? 'Monatsausgaben'
              : 'Jahresausgaben',
          summary: summary,
          selectedCategory: _mode == OverviewMode.month
              ? widget.selectedExpenseCategory
              : null,
          onCategorySelected: widget.onCategorySelected,
          onClearCategory: widget.onClearCategory,
        ),
      ],
    );
  }
}
