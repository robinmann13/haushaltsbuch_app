import 'package:flutter/material.dart';

import '../../repositories/entry_repository.dart';
import 'widgets/entry_form.dart';

class NewEntryScreen extends StatelessWidget {
  const NewEntryScreen({
    super.key,
    required this.entryRepository,
    required this.householdId,
    required this.userId,
    required this.initialPerson,
  });

  final EntryRepository entryRepository;
  final String householdId;
  final String userId;
  final String initialPerson;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: EntryForm(
          entryRepository: entryRepository,
          householdId: householdId,
          userId: userId,
          initialDate: DateTime.now(),
          initialPerson: initialPerson,
          resetAfterSave: true,
          onSaved: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buchung gespeichert.')),
            );
          },
        ),
      ),
    );
  }
}
