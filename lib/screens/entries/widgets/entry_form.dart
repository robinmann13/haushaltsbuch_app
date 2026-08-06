import 'package:flutter/material.dart';

import '../../../core/utils/money_utils.dart';
import '../../../models/entry.dart';
import '../../../models/entry_category.dart';
import '../../../repositories/entry_repository.dart';

class EntryForm extends StatefulWidget {
  const EntryForm({
    super.key,
    required this.entryRepository,
    required this.householdId,
    required this.userId,
    required this.initialDate,
    required this.initialPerson,
    this.transaction,
    this.onCancel,
    this.onSaved,
    this.resetAfterSave = false,
  });

  final EntryRepository entryRepository;
  final String householdId;
  final String userId;
  final DateTime initialDate;
  final String initialPerson;
  final HouseholdTransaction? transaction;
  final VoidCallback? onCancel;
  final VoidCallback? onSaved;
  final bool resetAfterSave;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  final _noteController = TextEditingController();
  final _personController = TextEditingController();
  final _amountFocusNode = FocusNode();
  TransactionType _type = TransactionType.expense;
  late String _category;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    _noteController.addListener(_handleNoteChanged);
    _fillInitialValues();
  }

  @override
  void dispose() {
    _noteController.removeListener(_handleNoteChanged);
    _amountController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    _personController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  void _fillInitialValues() {
    final transaction = widget.transaction;

    if (transaction == null) {
      _type = TransactionType.expense;
      _category = defaultCategoryForTransactionType(_type);
      _amountController.clear();
      _dateController.text = _formatDate(widget.initialDate);
      _personController.text = widget.initialPerson;
      _applyDefaultNoteForCategory();
      return;
    }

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
      widget.onSaved?.call();

      if (widget.resetAfterSave) {
        setState(_fillInitialValues);
        _amountFocusNode.requestFocus();
      }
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

  void _applyDefaultNoteForCategory() {
    final suggestions = noteSuggestionsForCategory(_category);
    _noteController.text = suggestions.isEmpty ? '' : suggestions.first;
  }

  void _resetNoteToDefault() {
    setState(_applyDefaultNoteForCategory);
  }

  void _setToday() {
    _dateController.text = _formatDate(DateTime.now());
  }

  void _handleNoteChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      _category = defaultCategoryForTransactionType(type);
      _applyDefaultNoteForCategory();
    });
  }

  void _changeCategory(String category) {
    setState(() {
      _category = category;
      _applyDefaultNoteForCategory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final noteSuggestions = noteSuggestionsForCategory(_category);

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofocus: true,
              focusNode: _amountFocusNode,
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
            Text('Kategorie', style: Theme.of(context).textTheme.labelLarge),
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
                                _changeCategory(category);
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
                prefixIcon: IconButton(
                  onPressed: _isSaving ? null : _setToday,
                  icon: const Icon(Icons.today),
                  tooltip: 'Heute',
                ),
                suffixIcon: IconButton(
                  onPressed: _isSaving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  tooltip: 'Datum waehlen',
                ),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Align(
                key: ValueKey(_category),
                alignment: Alignment.centerLeft,
                child: InputChip(
                  avatar: const Icon(Icons.notes),
                  label: Text(
                    _noteController.text.trim().isEmpty
                        ? 'Keine Notiz'
                        : _noteController.text.trim(),
                  ),
                  onPressed: _isSaving ? null : _resetNoteToDefault,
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
              decoration: const InputDecoration(labelText: 'Notiz optional'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.onCancel != null)
                  TextButton(
                    onPressed: _isSaving ? null : widget.onCancel,
                    child: const Text('Abbrechen'),
                  ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Speichern' : 'Speichern'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
