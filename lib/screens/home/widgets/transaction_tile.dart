import 'package:flutter/material.dart';

import '../../../core/utils/money_utils.dart';
import '../../../models/entry.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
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
