import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/models/entry.dart';
import 'package:haushaltsbuch_app/repositories/entry_repository.dart';
import 'package:haushaltsbuch_app/screens/entries/entry_form_dialog.dart';

void main() {
  testWidgets('creates an expense with amount, person, date and note', (
    tester,
  ) async {
    _CreatedTransaction? createdTransaction;

    await _pumpDialogHarness(
      tester,
      entryRepository: EntryRepository.test(
        createTransaction:
            ({
              required householdId,
              required userId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              createdTransaction = _CreatedTransaction(
                householdId: householdId,
                userId: userId,
                type: type,
                amountCent: amountCent,
                category: category,
                person: person,
                date: date,
                note: note,
              );

              return 'created-entry-id';
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '12,50');
    await tester.enterText(find.widgetWithText(TextField, 'Person'), 'Robin');
    await tester.enterText(
      find.widgetWithText(TextField, 'Datum'),
      '2026-08-06',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Notiz optional'),
      'Supermarkt',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pumpAndSettle();

    expect(createdTransaction, isNotNull);
    expect(createdTransaction!.householdId, 'household-1');
    expect(createdTransaction!.userId, 'user-1');
    expect(createdTransaction!.type, TransactionType.expense);
    expect(createdTransaction!.amountCent, 1250);
    expect(createdTransaction!.category, '01_Lebensmittel');
    expect(createdTransaction!.person, 'Robin');
    expect(createdTransaction!.date, DateTime(2026, 8, 6));
    expect(createdTransaction!.note, 'Supermarkt');
    expect(find.text('Neue Ausgabe'), findsNothing);
  });

  testWidgets('validates empty person before saving', (tester) async {
    var createWasCalled = false;

    await _pumpDialogHarness(
      tester,
      entryRepository: EntryRepository.test(
        createTransaction:
            ({
              required householdId,
              required userId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              createWasCalled = true;
              return 'created-entry-id';
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '12,50');
    await tester.enterText(find.widgetWithText(TextField, 'Person'), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pump();

    expect(createWasCalled, isFalse);
    expect(find.text('Bitte eine Person eingeben.'), findsOneWidget);
  });

  testWidgets('validates invalid amount before saving', (tester) async {
    var createWasCalled = false;

    await _pumpDialogHarness(
      tester,
      entryRepository: EntryRepository.test(
        createTransaction:
            ({
              required householdId,
              required userId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              createWasCalled = true;
              return 'created-entry-id';
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), 'abc');
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pump();

    expect(createWasCalled, isFalse);
    expect(find.text('Bitte einen gueltigen Betrag eingeben.'), findsOneWidget);
  });

  testWidgets('validates invalid date before saving', (tester) async {
    var createWasCalled = false;

    await _pumpDialogHarness(
      tester,
      entryRepository: EntryRepository.test(
        createTransaction:
            ({
              required householdId,
              required userId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              createWasCalled = true;
              return 'created-entry-id';
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '12,50');
    await tester.enterText(find.widgetWithText(TextField, 'Datum'), 'morgen');
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pump();

    expect(createWasCalled, isFalse);
    expect(
      find.text('Bitte ein Datum im Format JJJJ-MM-TT eingeben.'),
      findsOneWidget,
    );
  });

  testWidgets('creates an income with income category', (tester) async {
    _CreatedTransaction? createdTransaction;

    await _pumpDialogHarness(
      tester,
      entryRepository: EntryRepository.test(
        createTransaction:
            ({
              required householdId,
              required userId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              createdTransaction = _CreatedTransaction(
                householdId: householdId,
                userId: userId,
                type: type,
                amountCent: amountCent,
                category: category,
                person: person,
                date: date,
                note: note,
              );

              return 'created-entry-id';
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '50');
    await tester.tap(find.text('Einnahme'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pumpAndSettle();

    expect(createdTransaction, isNotNull);
    expect(createdTransaction!.type, TransactionType.income);
    expect(createdTransaction!.amountCent, 5000);
    expect(createdTransaction!.category, 'Gehalt');
    expect(createdTransaction!.person, 'Robin');
  });

  testWidgets('updates an existing transaction', (tester) async {
    _UpdatedTransaction? updatedTransaction;
    final transaction = HouseholdTransaction(
      id: 'entry-1',
      householdId: 'household-1',
      userId: 'user-1',
      type: TransactionType.expense,
      amountCent: 999,
      category: '02_Auto',
      person: 'Robin',
      date: DateTime(2026, 8, 1),
      yearMonth: '2026-08',
      note: 'Alt',
    );

    await _pumpDialogHarness(
      tester,
      transaction: transaction,
      entryRepository: EntryRepository.test(
        updateEntry:
            ({
              required householdId,
              required entryId,
              required type,
              required amountCent,
              required category,
              required person,
              required date,
              note,
            }) async {
              updatedTransaction = _UpdatedTransaction(
                householdId: householdId,
                entryId: entryId,
                type: type,
                amountCent: amountCent,
                category: category,
                person: person,
                date: date,
                note: note,
              );
            },
      ),
    );

    await _openDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '14,20');
    await tester.enterText(find.widgetWithText(TextField, 'Person'), 'Alex');
    await tester.enterText(
      find.widgetWithText(TextField, 'Notiz optional'),
      'Neu',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pumpAndSettle();

    expect(updatedTransaction, isNotNull);
    expect(updatedTransaction!.householdId, 'household-1');
    expect(updatedTransaction!.entryId, 'entry-1');
    expect(updatedTransaction!.type, TransactionType.expense);
    expect(updatedTransaction!.amountCent, 1420);
    expect(updatedTransaction!.category, '02_Auto');
    expect(updatedTransaction!.person, 'Alex');
    expect(updatedTransaction!.date, DateTime(2026, 8, 1));
    expect(updatedTransaction!.note, 'Neu');
    expect(find.text('Buchung bearbeiten'), findsNothing);
  });
}

Future<void> _pumpDialogHarness(
  WidgetTester tester, {
  required EntryRepository entryRepository,
  HouseholdTransaction? transaction,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return FilledButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => EntryFormDialog(
                    entryRepository: entryRepository,
                    householdId: 'household-1',
                    userId: 'user-1',
                    initialDate: DateTime(2026, 8, 6),
                    initialPerson: 'Robin',
                    transaction: transaction,
                  ),
                );
              },
              child: const Text('Open dialog'),
            );
          },
        ),
      ),
    ),
  );
}

Future<void> _openDialog(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Open dialog'));
  await tester.pumpAndSettle();
}

class _CreatedTransaction {
  const _CreatedTransaction({
    required this.householdId,
    required this.userId,
    required this.type,
    required this.amountCent,
    required this.category,
    required this.person,
    required this.date,
    this.note,
  });

  final String householdId;
  final String userId;
  final TransactionType type;
  final int amountCent;
  final String category;
  final String person;
  final DateTime date;
  final String? note;
}

class _UpdatedTransaction {
  const _UpdatedTransaction({
    required this.householdId,
    required this.entryId,
    required this.type,
    required this.amountCent,
    required this.category,
    required this.person,
    required this.date,
    this.note,
  });

  final String householdId;
  final String entryId;
  final TransactionType type;
  final int amountCent;
  final String category;
  final String person;
  final DateTime date;
  final String? note;
}
