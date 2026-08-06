import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/models/entry.dart';
import 'package:haushaltsbuch_app/models/month_summary.dart';

void main() {
  test('summarizes income, expenses, balance and expense categories', () {
    final transactions = [
      _transaction(
        id: '1',
        type: TransactionType.expense,
        amountCent: 1200,
        category: '01_Lebensmittel',
      ),
      _transaction(
        id: '2',
        type: TransactionType.expense,
        amountCent: 800,
        category: '01_Lebensmittel',
      ),
      _transaction(
        id: '3',
        type: TransactionType.expense,
        amountCent: 2500,
        category: '02_Auto',
      ),
      _transaction(
        id: '4',
        type: TransactionType.income,
        amountCent: 5000,
        category: 'Gehalt',
      ),
    ];

    final summary = MonthSummary.fromTransactions(transactions);

    expect(summary.incomeCent, 5000);
    expect(summary.expenseCent, 4500);
    expect(summary.balanceCent, 500);
    expect(summary.expenseCategories, hasLength(2));
    expect(summary.expenseCategories.first.category, '02_Auto');
    expect(summary.expenseCategories.first.amountCent, 2500);
    expect(summary.expenseCategories.first.count, 1);
    expect(summary.expenseCategories.last.category, '01_Lebensmittel');
    expect(summary.expenseCategories.last.amountCent, 2000);
    expect(summary.expenseCategories.last.count, 2);
  });

  test('filters transactions by month and sorts newest first', () {
    final older = _transaction(
      id: 'older',
      date: DateTime(2026, 8, 1),
      yearMonth: '2026-08',
    );
    final newer = _transaction(
      id: 'newer',
      date: DateTime(2026, 8, 20),
      yearMonth: '2026-08',
    );
    final otherMonth = _transaction(
      id: 'other',
      date: DateTime(2026, 7, 31),
      yearMonth: '2026-07',
    );

    final result = transactionsForMonth([older, otherMonth, newer], '2026-08');

    expect(result.map((transaction) => transaction.id), ['newer', 'older']);
  });

  test('filters visible transactions by selected expense category', () {
    final groceryExpense = _transaction(
      id: 'grocery',
      type: TransactionType.expense,
      category: '01_Lebensmittel',
    );
    final autoExpense = _transaction(
      id: 'auto',
      type: TransactionType.expense,
      category: '02_Auto',
    );
    final groceryIncome = _transaction(
      id: 'income',
      type: TransactionType.income,
      category: '01_Lebensmittel',
    );
    final transactions = [groceryExpense, autoExpense, groceryIncome];

    final all = visibleTransactionsForCategory(
      transactions: transactions,
      selectedExpenseCategory: null,
    );
    final filtered = visibleTransactionsForCategory(
      transactions: transactions,
      selectedExpenseCategory: '01_Lebensmittel',
    );

    expect(all, transactions);
    expect(filtered, [groceryExpense]);
  });
}

HouseholdTransaction _transaction({
  required String id,
  TransactionType type = TransactionType.expense,
  int amountCent = 100,
  String category = '01_Lebensmittel',
  DateTime? date,
  String yearMonth = '2026-08',
}) {
  return HouseholdTransaction(
    id: id,
    householdId: 'household-1',
    userId: 'user-1',
    type: type,
    amountCent: amountCent,
    category: category,
    person: 'Robin',
    date: date ?? DateTime(2026, 8, 6),
    yearMonth: yearMonth,
  );
}
