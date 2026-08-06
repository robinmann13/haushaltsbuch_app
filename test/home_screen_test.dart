import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/models/entry.dart';
import 'package:haushaltsbuch_app/models/household.dart';
import 'package:haushaltsbuch_app/models/user_membership.dart';
import 'package:haushaltsbuch_app/repositories/auth_repository.dart';
import 'package:haushaltsbuch_app/repositories/entry_repository.dart';
import 'package:haushaltsbuch_app/repositories/household_repository.dart';
import 'package:haushaltsbuch_app/screens/home/home_screen.dart';

void main() {
  testWidgets('shows month summary and filters by category', (tester) async {
    final transactions = [
      _transaction(
        id: 'grocery',
        amountCent: 1200,
        category: '01_Lebensmittel',
        note: 'Supermarkt',
        date: DateTime.now(),
      ),
      _transaction(
        id: 'auto',
        amountCent: 2500,
        category: '02_Auto',
        note: 'Tanken',
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      _transaction(
        id: 'income',
        type: TransactionType.income,
        amountCent: 5000,
        category: 'Gehalt',
        note: 'Lohn',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
      _transaction(
        id: 'other-month',
        amountCent: 9999,
        category: '01_Lebensmittel',
        note: 'Alter Monat',
        date: DateTime(2026, 1, 1),
        yearMonth: '2026-01',
      ),
    ];

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(transactions),
      ),
    );
    await tester.pump();

    expect(find.text('Monatsausgaben'), findsOneWidget);
    expect(find.text('37,00'), findsOneWidget);
    expect(find.text('Einnahmen: 50,00'), findsOneWidget);
    expect(find.text('Saldo: 13,00'), findsOneWidget);
    expect(find.text('02_Auto (1)'), findsOneWidget);
    expect(find.text('01_Lebensmittel (1)'), findsOneWidget);
    expect(find.textContaining('02_Auto'), findsWidgets);
    expect(find.text('Supermarkt'), findsOneWidget);
    expect(find.text('Alter Monat'), findsNothing);

    await tester.tap(find.text('02_Auto (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Tanken'), findsOneWidget);
    expect(find.text('Supermarkt'), findsNothing);
    expect(find.text('Filter aus'), findsOneWidget);

    await tester.tap(find.text('Filter aus'));
    await tester.pumpAndSettle();

    expect(find.text('Filter aus'), findsNothing);
    expect(find.text('Supermarkt'), findsOneWidget);
  });

  testWidgets('shows loading while transactions are waiting', (tester) async {
    final controller = StreamController<List<HouseholdTransaction>>();

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => controller.stream,
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await controller.close();
  });

  testWidgets('shows empty state when selected month has no transactions', (
    tester,
  ) async {
    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(const []),
      ),
    );
    await tester.pump();

    expect(find.text('Keine Buchungen in diesem Monat.'), findsOneWidget);
  });

  testWidgets('shows app shell navigation with placeholder destinations', (
    tester,
  ) async {
    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(const []),
      ),
    );
    await tester.pump();

    expect(find.text('Uebersicht'), findsOneWidget);
    expect(find.text('Verlauf'), findsOneWidget);
    expect(find.text('Neue Buchung'), findsOneWidget);
    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.text('Verlauf'));
    await tester.pump();

    expect(find.text('Bereich ist noch nicht verbunden.'), findsOneWidget);
  });

  testWidgets('shows stream errors', (tester) async {
    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) =>
            Stream.error(StateError('Transactions unavailable')),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Transactions unavailable'), findsOneWidget);
  });

  testWidgets('confirms and deletes a transaction from the list', (
    tester,
  ) async {
    String? deletedHouseholdId;
    String? deletedEntryId;
    final transaction = _transaction(
      id: 'entry-to-delete',
      amountCent: 1200,
      category: '01_Lebensmittel',
      note: 'Supermarkt',
      date: DateTime.now(),
    );

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value([transaction]),
        deleteEntry: ({required householdId, required entryId}) async {
          deletedHouseholdId = householdId;
          deletedEntryId = entryId;
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Loeschen'));
    await tester.pumpAndSettle();

    expect(find.text('Buchung loeschen?'), findsOneWidget);
    expect(
      find.text('Diese Buchung wird dauerhaft geloescht.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Loeschen'));
    await tester.pumpAndSettle();

    expect(deletedHouseholdId, 'household-1');
    expect(deletedEntryId, 'entry-to-delete');
    expect(find.text('Buchung loeschen?'), findsNothing);
  });

  testWidgets('opens edit dialog and updates a transaction from the list', (
    tester,
  ) async {
    _UpdatedTransaction? updatedTransaction;
    final transaction = _transaction(
      id: 'entry-to-edit',
      amountCent: 1200,
      category: '01_Lebensmittel',
      note: 'Supermarkt',
      date: DateTime(2026, 8, 6),
    );

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value([transaction]),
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
    await tester.pump();

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();

    expect(find.text('Buchung bearbeiten'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '14,20');
    await tester.enterText(find.widgetWithText(TextField, 'Person'), 'Alex');
    await tester.enterText(
      find.widgetWithText(TextField, 'Notiz optional'),
      'Baecker',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pumpAndSettle();

    expect(updatedTransaction, isNotNull);
    expect(updatedTransaction!.householdId, 'household-1');
    expect(updatedTransaction!.entryId, 'entry-to-edit');
    expect(updatedTransaction!.type, TransactionType.expense);
    expect(updatedTransaction!.amountCent, 1420);
    expect(updatedTransaction!.category, '01_Lebensmittel');
    expect(updatedTransaction!.person, 'Alex');
    expect(updatedTransaction!.date, DateTime(2026, 8, 6));
    expect(updatedTransaction!.note, 'Baecker');
    expect(find.text('Buchung bearbeiten'), findsNothing);
  });
}

Future<void> _pumpHomeScreen(
  WidgetTester tester, {
  required EntryRepository entryRepository,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        authRepository: AuthRepository.test(),
        entryRepository: entryRepository,
        householdMembership: const HouseholdMembership(
          household: Household(
            id: 'household-1',
            name: 'Privat',
            createdBy: 'user-1',
          ),
          membership: UserMembership(
            id: 'membership-1',
            userId: 'user-1',
            householdId: 'household-1',
            role: 'owner',
            aktiv: true,
          ),
        ),
        userId: 'user-1',
        userEmail: 'robin@example.com',
        userDisplayName: 'Robin',
      ),
    ),
  );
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

HouseholdTransaction _transaction({
  required String id,
  TransactionType type = TransactionType.expense,
  required int amountCent,
  required String category,
  required DateTime date,
  required String note,
  String? yearMonth,
}) {
  return HouseholdTransaction(
    id: id,
    householdId: 'household-1',
    userId: 'user-1',
    type: type,
    amountCent: amountCent,
    category: category,
    person: 'Robin',
    date: date,
    yearMonth: yearMonth ?? yearMonthFromDate(date),
    note: note,
  );
}
