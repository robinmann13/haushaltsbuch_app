import 'package:flutter/material.dart';

import '../../models/entry.dart';
import '../../repositories/entry_repository.dart';
import 'widgets/entry_form.dart';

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
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.all(16),
      title: Text(
        widget.transaction == null ? 'Neue Ausgabe' : 'Buchung bearbeiten',
      ),
      content: SafeArea(
        child: EntryForm(
          entryRepository: widget.entryRepository,
          householdId: widget.householdId,
          userId: widget.userId,
          initialDate: widget.initialDate,
          initialPerson: widget.initialPerson,
          transaction: widget.transaction,
          onCancel: () => Navigator.of(context).pop(),
          onSaved: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
