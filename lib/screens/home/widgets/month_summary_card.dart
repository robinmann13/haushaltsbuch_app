import 'package:flutter/material.dart';

import '../../../core/utils/money_utils.dart';
import '../../../models/month_summary.dart';

class MonthSummaryCard extends StatelessWidget {
  const MonthSummaryCard({
    super.key,
    required this.summary,
    required this.onCategorySelected,
    required this.onClearCategory,
    this.title = 'Monatsausgaben',
    this.selectedCategory,
  });

  final MonthSummary summary;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onClearCategory;
  final String title;
  final String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final categories = summary.expenseCategories;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              formatAmount(summary.expenseCent),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text('Einnahmen: ${formatAmount(summary.incomeCent)}'),
                Text('Saldo: ${formatAmount(summary.balanceCent)}'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ausgaben je Kategorie',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (selectedCategory != null)
                  TextButton(
                    onPressed: onClearCategory,
                    child: const Text('Filter aus'),
                  ),
              ],
            ),
            if (categories.isEmpty)
              const Text('Keine Ausgaben in diesem Monat.')
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 120),
                child: SingleChildScrollView(
                  child: Column(
                    children: categories
                        .map(
                          (category) => _CategoryExpenseRow(
                            category: category,
                            isSelected: category.category == selectedCategory,
                            onTap: () => onCategorySelected(category.category),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryExpenseRow extends StatelessWidget {
  const _CategoryExpenseRow({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryExpenseSummary category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : null,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(child: Text('${category.category} (${category.count})')),
            Text(formatAmount(category.amountCent)),
          ],
        ),
      ),
    );
  }
}
