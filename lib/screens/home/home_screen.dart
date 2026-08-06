import 'package:flutter/material.dart';

import '../../models/entry.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/entry_repository.dart';
import '../../repositories/household_repository.dart';
import '../../repositories/shared_list_repository.dart';
import '../../widgets/app_shell.dart';
import '../entries/history_screen.dart';
import '../entries/entry_form_dialog.dart';
import '../entries/new_entry_screen.dart';
import '../lists/lists_screen.dart';
import '../reports/monthly_overview_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({
    super.key,
    required this.authRepository,
    required this.householdMembership,
    required this.userId,
    this.userDisplayName,
    this.userEmail,
    this.initialSelectedIndex = 0,
    EntryRepository? entryRepository,
    SharedListRepository? sharedListRepository,
  }) : _entryRepository = entryRepository ?? EntryRepository(),
       _sharedListRepository = sharedListRepository ?? SharedListRepository();

  final AuthRepository authRepository;
  final HouseholdMembership householdMembership;
  final String userId;
  final String? userDisplayName;
  final String? userEmail;
  final int initialSelectedIndex;
  final EntryRepository _entryRepository;
  final SharedListRepository _sharedListRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedMonth;
  late int _selectedIndex;
  String? _selectedExpenseCategory;
  HistoryFilter _historyFilter = HistoryFilter.all;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _selectedIndex = widget.initialSelectedIndex;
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

  void _goToPreviousYear() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year - 1, _selectedMonth.month);
      _selectedExpenseCategory = null;
    });
  }

  void _goToNextYear() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year + 1, _selectedMonth.month);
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

  void _setHistoryFilter(HistoryFilter filter) {
    setState(() {
      _historyFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: _titleForSelectedIndex,
      selectedIndex: _selectedIndex,
      onDestinationSelected: _handleDestinationSelected,
      body: _buildSelectedBody(context),
    );
  }

  void _handleDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  String get _titleForSelectedIndex {
    return switch (_selectedIndex) {
      0 => 'Eingabe',
      1 => 'Auswertung',
      2 => 'Verlauf',
      3 => 'Listen',
      4 => 'Settings',
      _ => 'Haushaltsbuch',
    };
  }

  Widget _buildSelectedBody(BuildContext context) {
    final household = widget.householdMembership.household;

    if (_selectedIndex == 0) {
      return NewEntryScreen(
        entryRepository: widget._entryRepository,
        householdId: household.id,
        userId: widget.userId,
        initialPerson: _defaultPerson,
      );
    }

    if (_selectedIndex == 3) {
      return ListsScreen(
        householdId: household.id,
        sharedListRepository: widget._sharedListRepository,
        people: [_defaultPerson],
      );
    }

    if (_selectedIndex == 4) {
      return SettingsScreen(
        authRepository: widget.authRepository,
        householdMembership: widget.householdMembership,
        userId: widget.userId,
        userDisplayName: widget.userDisplayName,
        userEmail: widget.userEmail,
      );
    }

    return StreamBuilder<List<HouseholdTransaction>>(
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

        final transactions = snapshot.data ?? const <HouseholdTransaction>[];

        if (_selectedIndex == 1) {
          return MonthlyOverviewScreen(
            transactions: transactions,
            selectedMonth: _selectedMonth,
            selectedExpenseCategory: _selectedExpenseCategory,
            onPreviousMonth: _goToPreviousMonth,
            onNextMonth: _goToNextMonth,
            onPreviousYear: _goToPreviousYear,
            onNextYear: _goToNextYear,
            onCategorySelected: _setExpenseCategoryFilter,
            onClearCategory: _clearExpenseCategoryFilter,
          );
        }

        return HistoryScreen(
          transactions: transactions,
          selectedMonth: _selectedMonth,
          filter: _historyFilter,
          onPreviousMonth: _goToPreviousMonth,
          onNextMonth: _goToNextMonth,
          onFilterChanged: _setHistoryFilter,
          onEdit: (transaction) =>
              _openEditTransactionDialog(context, transaction),
          onDelete: (transaction) =>
              _confirmDeleteTransaction(context, transaction),
        );
      },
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
