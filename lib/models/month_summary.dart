import 'entry.dart';

class MonthSummary {
  const MonthSummary({
    required this.incomeCent,
    required this.expenseCent,
    required this.expenseCategories,
  });

  final int incomeCent;
  final int expenseCent;
  final List<CategoryExpenseSummary> expenseCategories;

  int get balanceCent => incomeCent - expenseCent;

  factory MonthSummary.fromTransactions(
    List<HouseholdTransaction> transactions,
  ) {
    var incomeCent = 0;
    var expenseCent = 0;
    final categories = <String, _MutableCategoryExpenseSummary>{};

    for (final transaction in transactions) {
      switch (transaction.type) {
        case TransactionType.income:
          incomeCent += transaction.amountCent;
        case TransactionType.expense:
          expenseCent += transaction.amountCent;
          final summary = categories.putIfAbsent(
            transaction.category,
            () => _MutableCategoryExpenseSummary(transaction.category),
          );
          summary.amountCent += transaction.amountCent;
          summary.count += 1;
      }
    }

    final expenseCategories =
        categories.values
            .map(
              (summary) => CategoryExpenseSummary(
                amountCent: summary.amountCent,
                category: summary.category,
                count: summary.count,
              ),
            )
            .toList()
          ..sort((a, b) => b.amountCent.compareTo(a.amountCent));

    return MonthSummary(
      incomeCent: incomeCent,
      expenseCent: expenseCent,
      expenseCategories: expenseCategories,
    );
  }
}

class CategoryExpenseSummary {
  const CategoryExpenseSummary({
    required this.amountCent,
    required this.category,
    required this.count,
  });

  final int amountCent;
  final String category;
  final int count;
}

List<HouseholdTransaction> transactionsForMonth(
  List<HouseholdTransaction> transactions,
  String yearMonth,
) {
  return transactions
      .where((transaction) => transaction.yearMonth == yearMonth)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
}

List<HouseholdTransaction> visibleTransactionsForCategory({
  required List<HouseholdTransaction> transactions,
  required String? selectedExpenseCategory,
}) {
  if (selectedExpenseCategory == null) {
    return transactions;
  }

  return transactions
      .where(
        (transaction) =>
            transaction.type == TransactionType.expense &&
            transaction.category == selectedExpenseCategory,
      )
      .toList();
}

class _MutableCategoryExpenseSummary {
  _MutableCategoryExpenseSummary(this.category);

  final String category;
  int amountCent = 0;
  int count = 0;
}
