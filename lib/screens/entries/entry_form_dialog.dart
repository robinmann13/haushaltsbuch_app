import 'package:flutter/material.dart';

import '../../core/utils/money_utils.dart';
import '../../models/entry.dart';
import '../../models/entry_category.dart';
import '../../repositories/entry_repository.dart';

class EntryFormDialog extends StatefulWidget {
  const EntryFormDialog({
    super.key,
    required this.entryRepository,
    required this.householdId,
    required this.userId,
    required this.initialDate,
    required this.initialPerson,
    this.transaction,
  });

  final EntryRepository entryRepository;
  final String householdId;
  final String userId;
  final DateTime initialDate;
  final String initialPerson;
  final HouseholdTransaction? transaction;

  @override
  State<EntryFormDialog> createState() => _EntryFormDialogState();
}

class _EntryFormDialogState extends State<EntryFormDialog> {
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  final _noteController = TextEditingController();
  final _personController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  late String _category;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;

    if (transaction == null) {
      _category = defaultCategoryForTransactionType(_type);
      _dateController.text = _formatDate(widget.initialDate);
      _personController.text = widget.initialPerson;
    } else {
      _type = transaction.type;
      _category = transaction.category.isEmpty
          ? defaultCategoryForTransactionType(_type)
          : transaction.category;
      _amountController.text = formatAmountForInput(transaction.amountCent);
      _dateController.text = _formatDate(transaction.date);
      _noteController.text = transaction.note ?? '';
      _personController.text = transaction.person.isEmpty
          ? widget.initialPerson
          : transaction.person;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    _personController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amountCent = parseAmountCent(_amountController.text);
    final date = DateTime.tryParse(_dateController.text.trim());
    final person = _personController.text.trim();

    if (amountCent == null || amountCent <= 0) {
      _showError('Bitte einen gueltigen Betrag eingeben.');
      return;
    }

    if (_category.isEmpty) {
      _showError('Bitte eine Kategorie eingeben.');
      return;
    }

    if (person.isEmpty) {
      _showError('Bitte eine Person eingeben.');
      return;
    }

    if (date == null) {
      _showError('Bitte ein Datum im Format JJJJ-MM-TT eingeben.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final transaction = widget.transaction;

      if (transaction == null) {
        await widget.entryRepository.createTransaction(
          householdId: widget.householdId,
          userId: widget.userId,
          type: _type,
          amountCent: amountCent,
          category: _category,
          person: person,
          date: date,
          note: _noteController.text,
        );
      } else {
        await widget.entryRepository.updateEntry(
          householdId: widget.householdId,
          entryId: transaction.id,
          type: _type,
          amountCent: amountCent,
          category: _category,
          person: person,
          date: date,
          note: _noteController.text,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  List<String> get _availableCategories {
    final categories = List<String>.of(categoriesForTransactionType(_type));

    if (_category.isNotEmpty && !categories.contains(_category)) {
      categories.add(_category);
    }

    return categories;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDate() async {
    final initialDate =
        DateTime.tryParse(_dateController.text.trim()) ?? DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      _dateController.text = _formatDate(pickedDate);
    }
  }

  void _applyNoteSuggestion(String suggestion) {
    _noteController.text = suggestion;
  }

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      _category = defaultCategoryForTransactionType(type);
    });
  }

  @override
  Widget build(BuildContext context) {
    final noteSuggestions = noteSuggestionsForCategory(_category);

    return AlertDialog(
      insetPadding: const EdgeInsets.all(16),
      title: Text(_isEditing ? 'Buchung bearbeiten' : 'Neue Ausgabe'),
      content: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  autofocus: true,
                  controller: _amountController,
                  enabled: !_isSaving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Betrag',
                    hintText: '12,50',
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Ausgabe'),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Einnahme'),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: _isSaving
                      ? null
                      : (selection) => _changeType(selection.first),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kategorie',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableCategories
                      .map(
                        (category) => ChoiceChip(
                          label: Text(category),
                          selected: _category == category,
                          onSelected: _isSaving
                              ? null
                              : (selected) {
                                  if (selected) {
                                    setState(() {
                                      _category = category;
                                    });
                                  }
                                },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _personController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'Person'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dateController,
                  enabled: !_isSaving,
                  decoration: InputDecoration(
                    labelText: 'Datum',
                    hintText: '2026-06-17',
                    suffixIcon: IconButton(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (noteSuggestions.isNotEmpty) ...[
                  Text(
                    'Notizvorschlaege',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: noteSuggestions
                        .map(
                          (suggestion) => ActionChip(
                            label: Text(suggestion),
                            onPressed: _isSaving
                                ? null
                                : () => _applyNoteSuggestion(suggestion),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _noteController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Notiz optional',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
                  Navigator.of(context).pop();
                },
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Speichern'),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
