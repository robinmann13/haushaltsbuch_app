import 'package:flutter/material.dart';

import '../../models/entry.dart';
import '../../models/month_summary.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/entry_repository.dart';
import '../../repositories/household_repository.dart';
import '../entries/entry_form_dialog.dart';
import 'widgets/month_summary_card.dart';
import 'widgets/transaction_tile.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({
    super.key,
    required this.authRepository,
    required this.householdMembership,
    required this.userId,
    this.userDisplayName,
    this.userEmail,
    EntryRepository? entryRepository,
  }) : _entryRepository = entryRepository ?? EntryRepository();

  final AuthRepository authRepository;
  final HouseholdMembership householdMembership;
  final String userId;
  final String? userDisplayName;
  final String? userEmail;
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
    final displayName = widget.userDisplayName;

    if (displayName != null && displayName.trim().isNotEmpty) {
      return displayName.trim();
    }

    final email = widget.userEmail;

    if (email != null && email.trim().isNotEmpty) {
      return email.trim();
    }

    return widget.userId;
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
    final email = widget.userEmail;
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
                    final monthlyTransactions = transactionsForMonth(
                      transactions,
                      selectedYearMonth,
                    );
                    final summary = MonthSummary.fromTransactions(
                      monthlyTransactions,
                    );
                    final visibleTransactions = visibleTransactionsForCategory(
                      transactions: monthlyTransactions,
                      selectedExpenseCategory: _selectedExpenseCategory,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MonthSummaryCard(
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

                                    return TransactionTile(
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
        userId: widget.userId,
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
        userId: widget.userId,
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
