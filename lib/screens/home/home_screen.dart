import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/money_utils.dart';
import '../../models/entry.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/entry_repository.dart';
import '../../repositories/household_repository.dart';
import '../entries/entry_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({
    super.key,
    required this.authRepository,
    required this.householdMembership,
    required this.user,
    EntryRepository? entryRepository,
  }) : _entryRepository = entryRepository ?? EntryRepository();

  final AuthRepository authRepository;
  final HouseholdMembership householdMembership;
  final User user;
  final EntryRepository _entryRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedMonth;
  String? _selectedExpenseCategory;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  String get _defaultPerson {
    final displayName = widget.user.displayName;

    if (displayName != null && displayName.trim().isNotEmpty) {
      return displayName.trim();
    }

    final email = widget.user.email;

    if (email != null && email.trim().isNotEmpty) {
      return email.trim();
    }

    return widget.user.uid;
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
      _selectedExpenseCategory = null;
    });
  }

  void _goToNextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
      _selectedExpenseCategory = null;
    });
  }

  void _setExpenseCategoryFilter(String category) {
    setState(() {
      _selectedExpenseCategory = category;
    });
  }

  void _clearExpenseCategoryFilter() {
    setState(() {
      _selectedExpenseCategory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.user.email;
    final household = widget.householdMembership.household;
    final membership = widget.householdMembership.membership;
    final selectedYearMonth = yearMonthFromDate(_selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Haushaltsbuch'),
        actions: [
          TextButton(
            onPressed: widget.authRepository.signOut,
            child: const Text('Abmelden'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddTransactionDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Neue Ausgabe'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Angemeldet', style: Theme.of(context).textTheme.titleLarge),
              if (email != null) Text('E-Mail: $email'),
              Text('Household-ID: ${household.id}'),
              Text('Rolle: ${membership.role}'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _goToPreviousMonth,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Vorheriger Monat',
                  ),
                  Text(
                    selectedYearMonth,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    onPressed: _goToNextMonth,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Naechster Monat',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<List<HouseholdTransaction>>(
                  stream: widget._entryRepository.watchTransactionsForHousehold(
                    household.id,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text(snapshot.error.toString()));
                    }

                    final transactions =
                        snapshot.data ?? const <HouseholdTransaction>[];
                    final monthlyTransactions =
                        transactions
                            .where(
                              (transaction) =>
                                  transaction.yearMonth == selectedYearMonth,
                            )
                            .toList()
                          ..sort((a, b) => b.date.compareTo(a.date));
                    final summary = _MonthSummary.fromTransactions(
                      monthlyTransactions,
                    );
                    final visibleTransactions = _selectedExpenseCategory == null
                        ? monthlyTransactions
                        : monthlyTransactions
                              .where(
                                (transaction) =>
                                    transaction.type ==
                                        TransactionType.expense &&
                                    transaction.category ==
                                        _selectedExpenseCategory,
                              )
                              .toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MonthSummaryView(
                          selectedCategory: _selectedExpenseCategory,
                          summary: summary,
                          onCategorySelected: _setExpenseCategoryFilter,
                          onClearCategory: _clearExpenseCategoryFilter,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: visibleTransactions.isEmpty
                              ? Center(
                                  child: Text(
                                    _selectedExpenseCategory == null
                                        ? 'Keine Buchungen in diesem Monat.'
                                        : 'Keine Ausgaben fuer diese Kategorie.',
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.only(bottom: 88),
                                  itemCount: visibleTransactions.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final transaction =
                                        visibleTransactions[index];

                                    return _TransactionTile(
                                      transaction: transaction,
                                      onEdit: () => _openEditTransactionDialog(
                                        context,
                                        transaction,
                                      ),
                                      onDelete: () => _confirmDeleteTransaction(
                                        context,
                                        transaction,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddTransactionDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => EntryFormDialog(
        entryRepository: widget._entryRepository,
        householdId: widget.householdMembership.household.id,
        userId: widget.user.uid,
        initialDate: DateTime.now(),
        initialPerson: _defaultPerson,
      ),
    );
  }

  Future<void> _openEditTransactionDialog(
    BuildContext context,
    HouseholdTransaction transaction,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => EntryFormDialog(
        entryRepository: widget._entryRepository,
        householdId: widget.householdMembership.household.id,
        userId: widget.user.uid,
        initialDate: transaction.date,
        initialPerson: _defaultPerson,
        transaction: transaction,
      ),
    );
  }

  Future<void> _confirmDeleteTransaction(
    BuildContext context,
    HouseholdTransaction transaction,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buchung loeschen?'),
        content: const Text('Diese Buchung wird dauerhaft geloescht.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: const Text('Loeschen'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) {
      return;
    }

    try {
      await widget._entryRepository.deleteEntry(
        householdId: widget.householdMembership.household.id,
        entryId: transaction.id,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class _MonthSummary {
  const _MonthSummary({
    required this.incomeCent,
    required this.expenseCent,
    required this.expenseCategories,
  });

  final int incomeCent;
  final int expenseCent;
  final List<_CategoryExpenseSummary> expenseCategories;

  int get balanceCent => incomeCent - expenseCent;

  factory _MonthSummary.fromTransactions(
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
              (summary) => _CategoryExpenseSummary(
                amountCent: summary.amountCent,
                category: summary.category,
                count: summary.count,
              ),
            )
            .toList()
          ..sort((a, b) => b.amountCent.compareTo(a.amountCent));

    return _MonthSummary(
      incomeCent: incomeCent,
      expenseCent: expenseCent,
      expenseCategories: expenseCategories,
    );
  }
}

class _MutableCategoryExpenseSummary {
  _MutableCategoryExpenseSummary(this.category);

  final String category;
  int amountCent = 0;
  int count = 0;
}

class _CategoryExpenseSummary {
  const _CategoryExpenseSummary({
    required this.amountCent,
    required this.category,
    required this.count,
  });

  final int amountCent;
  final String category;
  final int count;
}

class _MonthSummaryView extends StatelessWidget {
  const _MonthSummaryView({
    required this.summary,
    required this.onCategorySelected,
    required this.onClearCategory,
    this.selectedCategory,
  });

  final _MonthSummary summary;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onClearCategory;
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
            Text(
              'Monatsausgaben',
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
                constraints: const BoxConstraints(maxHeight: 180),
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

  final _CategoryExpenseSummary category;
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

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  final HouseholdTransaction transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final note = transaction.note;
    final person = transaction.person;
    final hasSubtitle = person.isNotEmpty || (note != null && note.isNotEmpty);

    return ListTile(
      title: Text(
        '${_formatDate(transaction.date)} - ${transaction.type.value} - '
        '${transaction.category}',
      ),
      subtitle: hasSubtitle
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (person.isNotEmpty) Text('Person: $person'),
                if (note != null && note.isNotEmpty) Text(note),
              ],
            )
          : null,
      onTap: onEdit,
      leading: IconButton(
        onPressed: onEdit,
        icon: const Icon(Icons.edit),
        tooltip: 'Bearbeiten',
      ),
      isThreeLine: hasSubtitle,
      trailing: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(formatAmount(transaction.amountCent)),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete),
            tooltip: 'Loeschen',
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
