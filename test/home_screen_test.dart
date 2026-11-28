import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/models/entry.dart';
import 'package:haushaltsbuch_app/models/household.dart';
import 'package:haushaltsbuch_app/models/shared_list_item.dart';
import 'package:haushaltsbuch_app/models/user_membership.dart';
import 'package:haushaltsbuch_app/repositories/auth_repository.dart';
import 'package:haushaltsbuch_app/repositories/entry_repository.dart';
import 'package:haushaltsbuch_app/repositories/household_repository.dart';
import 'package:haushaltsbuch_app/repositories/shared_list_repository.dart';
import 'package:haushaltsbuch_app/screens/home/home_screen.dart';

void main() {
  testWidgets('shows month summary and filters by category', (tester) async {
    final transactions = [
      _transaction(
        id: 'grocery',
        amountCent: 1200,
        category: '01_Lebensmittel',
        note: 'Supermarkt',
        date: _currentMonthDate(day: 3),
      ),
      _transaction(
        id: 'auto',
        amountCent: 2500,
        category: '02_Auto',
        note: 'Tanken',
        date: _currentMonthDate(day: 2),
      ),
      _transaction(
        id: 'income',
        type: TransactionType.income,
        amountCent: 5000,
        category: 'Gehalt',
        note: 'Lohn',
        date: _currentMonthDate(day: 1),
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
      initialSelectedIndex: 1,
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
    expect(find.text('Alter Monat'), findsNothing);

    await tester.tap(find.text('02_Auto (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Filter aus'), findsOneWidget);

    await tester.tap(find.text('Filter aus'));
    await tester.pumpAndSettle();

    expect(find.text('Filter aus'), findsNothing);

    await tester.tap(find.text('Jahr'));
    await tester.pumpAndSettle();

    expect(find.text('Jahresausgaben'), findsOneWidget);
    expect(find.text('136,99'), findsOneWidget);
  });

  testWidgets('starts on entry tab and saves with default person and note', (
    tester,
  ) async {
    _CreatedTransaction? createdTransaction;

    await _pumpHomeScreen(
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
    await tester.pump();

    expect(find.text('Eingabe'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Person'), findsOneWidget);
    expect(find.text('Supermarkt'), findsWidgets);

    await tester.enterText(find.widgetWithText(TextField, 'Betrag'), '12,50');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(createdTransaction, isNotNull);
    expect(createdTransaction!.householdId, 'household-1');
    expect(createdTransaction!.userId, 'user-1');
    expect(createdTransaction!.type, TransactionType.expense);
    expect(createdTransaction!.amountCent, 1250);
    expect(createdTransaction!.category, '01_Lebensmittel');
    expect(createdTransaction!.person, 'Robin');
    expect(createdTransaction!.note, 'Supermarkt');
    expect(find.text('Buchung gespeichert.'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Betrag'))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('entry tab can reset date to today', (tester) async {
    await _pumpHomeScreen(tester, entryRepository: EntryRepository.test());
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextField, 'Datum'),
      '2026-01-01',
    );
    await tester.ensureVisible(find.byTooltip('Heute'));
    await tester.tap(find.byTooltip('Heute'));
    await tester.pump();

    final today = DateTime.now();
    final expectedDate =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Datum'))
          .controller!
          .text,
      expectedDate,
    );
  });

  testWidgets('shows loading while transactions are waiting', (tester) async {
    final controller = StreamController<List<HouseholdTransaction>>();

    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 1,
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
      initialSelectedIndex: 2,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(const []),
      ),
    );
    await tester.pump();

    expect(find.text('Keine Buchungen in diesem Monat.'), findsOneWidget);
  });

  testWidgets('starts on entry tab and switches to history', (tester) async {
    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(const []),
      ),
    );
    await tester.pump();

    expect(find.text('Eingabe'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Betrag'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Person'), findsOneWidget);
    expect(find.text('Auswertung'), findsOneWidget);
    expect(find.text('Verlauf'), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Verlauf'));
    await tester.pumpAndSettle();

    expect(find.text('Keine Buchungen in diesem Monat.'), findsOneWidget);
  });

  testWidgets('lists tab shows shopping and todo list sections', (
    tester,
  ) async {
    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(),
      sharedListRepository: SharedListRepository.test(
        watchItemsForHousehold: (_) => Stream.value([
          _listItem(
            id: 'milk',
            type: SharedListType.shopping,
            group: 'Supermarkt',
            title: 'Milch',
            quantity: '2 Liter',
          ),
        ]),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(find.text('Einkaufslisten'), findsOneWidget);
    expect(find.text('Supermarkt'), findsOneWidget);
    expect(find.text('Online Shopping'), findsOneWidget);
    expect(find.text('Drogerie'), findsOneWidget);
    expect(find.text('Milch'), findsWidgets);
    expect(find.text('2 Liter'), findsWidgets);

    await tester.tap(find.text('To-do'));
    await tester.pumpAndSettle();

    expect(find.text('To-do-Listen'), findsOneWidget);
    expect(find.text('Gemeinsam'), findsOneWidget);
    expect(find.text('Robin'), findsOneWidget);
  });

  testWidgets('todo lists add grouped tasks and toggle completion', (
    tester,
  ) async {
    final controller = StreamController<List<SharedListItem>>();
    var items = [
      _listItem(
        id: 'kitchen',
        type: SharedListType.todo,
        group: 'Gemeinsam',
        topic: 'Haushalt',
        title: 'Kueche aufraeumen',
      ),
    ];
    String? createdHouseholdId;
    SharedListType? createdType;
    String? createdGroup;
    String? createdTopic;
    String? createdTitle;
    String? updatedHouseholdId;
    String? updatedItemId;
    bool? updatedDone;
    String? deletedHouseholdId;
    String? deletedItemId;

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(),
      sharedListRepository: SharedListRepository.test(
        watchItemsForHousehold: (_) => controller.stream,
        createItem:
            ({
              required householdId,
              required type,
              required group,
              required title,
              required sortOrder,
              quantity,
              topic,
            }) async {
              createdHouseholdId = householdId;
              createdType = type;
              createdGroup = group;
              createdTopic = topic;
              createdTitle = title;
              items = [
                ...items,
                _listItem(
                  id: 'tires',
                  type: type,
                  group: group,
                  topic: topic,
                  title: title,
                  sortOrder: sortOrder,
                ),
              ];
              controller.add(items);
              return 'tires';
            },
        updateDone:
            ({required householdId, required itemId, required isDone}) async {
              updatedHouseholdId = householdId;
              updatedItemId = itemId;
              updatedDone = isDone;
              items = [
                for (final item in items)
                  if (item.id == itemId)
                    _listItem(
                      id: item.id,
                      type: item.type,
                      group: item.group,
                      topic: item.topic,
                      title: item.title,
                      isDone: isDone,
                      sortOrder: item.sortOrder,
                    )
                  else
                    item,
              ];
              controller.add(items);
            },
        deleteItem: ({required householdId, required itemId}) async {
          deletedHouseholdId = householdId;
          deletedItemId = itemId;
          items = [
            for (final item in items)
              if (item.id != itemId) item,
          ];
          controller.add(items);
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Listen'));
    controller.add(items);
    await tester.pumpAndSettle();
    await tester.tap(find.text('To-do'));
    await tester.pumpAndSettle();

    expect(find.text('Haushalt'), findsWidgets);
    expect(find.text('Kueche aufraeumen'), findsWidgets);

    await tester.enterText(find.widgetWithText(TextField, 'Oberthema'), 'Auto');
    await tester.enterText(
      find.widgetWithText(TextField, 'Aufgabe'),
      'Reifen pruefen',
    );
    await tester.tap(find.byTooltip('Aufgabe hinzufuegen'));
    await tester.pumpAndSettle();

    expect(find.text('Auto'), findsWidgets);
    expect(find.text('Reifen pruefen'), findsOneWidget);
    expect(createdHouseholdId, 'household-1');
    expect(createdType, SharedListType.todo);
    expect(createdGroup, 'Gemeinsam');
    expect(createdTopic, 'Auto');
    expect(createdTitle, 'Reifen pruefen');

    final checkbox = find.widgetWithText(CheckboxListTile, 'Reifen pruefen');
    expect(tester.widget<CheckboxListTile>(checkbox).value, isFalse);

    await tester.ensureVisible(checkbox);
    await tester.drag(find.byType(ListView), const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
    expect(updatedHouseholdId, 'household-1');
    expect(updatedItemId, 'tires');
    expect(updatedDone, isTrue);

    final doneSwitch = find.widgetWithText(
      SwitchListTile,
      'Erledigte anzeigen',
    );
    await tester.ensureVisible(doneSwitch);
    await tester.tap(doneSwitch);
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(CheckboxListTile, 'Reifen pruefen'),
      findsNothing,
    );
    expect(
      find.widgetWithText(CheckboxListTile, 'Kueche aufraeumen'),
      findsOneWidget,
    );

    final deleteButton = find.byTooltip('Listenpunkt loeschen').first;
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(deletedHouseholdId, 'household-1');
    expect(deletedItemId, 'kitchen');

    await tester.tap(find.text('Robin'));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Aufgaben.'), findsOneWidget);

    await controller.close();
  });

  testWidgets('shopping lists add shared items and toggle completion', (
    tester,
  ) async {
    final controller = StreamController<List<SharedListItem>>();
    var items = <SharedListItem>[];
    String? createdGroup;
    String? createdTitle;
    String? createdQuantity;
    String? updatedItemId;
    String? deletedItemId;
    List<String>? updatedOrder;

    await _pumpHomeScreen(
      tester,
      entryRepository: EntryRepository.test(),
      sharedListRepository: SharedListRepository.test(
        watchItemsForHousehold: (_) => controller.stream,
        createItem:
            ({
              required householdId,
              required type,
              required group,
              required title,
              required sortOrder,
              quantity,
              topic,
            }) async {
              createdGroup = group;
              createdTitle = title;
              createdQuantity = quantity;
              items = [
                ...items,
                _listItem(
                  id: 'milk',
                  type: type,
                  group: group,
                  title: title,
                  quantity: quantity,
                  sortOrder: sortOrder,
                ),
              ];
              controller.add(items);
              return 'milk';
            },
        updateDone:
            ({required householdId, required itemId, required isDone}) async {
              updatedItemId = itemId;
              items = [
                for (final item in items)
                  if (item.id == itemId)
                    _listItem(
                      id: item.id,
                      type: item.type,
                      group: item.group,
                      title: item.title,
                      isDone: isDone,
                      quantity: item.quantity,
                      sortOrder: item.sortOrder,
                    )
                  else
                    item,
              ];
              controller.add(items);
            },
        deleteItem: ({required householdId, required itemId}) async {
          deletedItemId = itemId;
          items = [
            for (final item in items)
              if (item.id != itemId) item,
          ];
          controller.add(items);
        },
        updateOrder: ({required householdId, required itemIds}) async {
          updatedOrder = itemIds;
          items = [
            for (final itemId in itemIds)
              items.firstWhere((item) => item.id == itemId),
          ];
          controller.add(items);
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Listen'));
    items = [
      _listItem(
        id: 'bread',
        type: SharedListType.shopping,
        group: 'Supermarkt',
        title: 'Brot',
        quantity: '1 Laib',
      ),
    ];
    controller.add(items);
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Menge'), '2 Liter');
    await tester.enterText(find.widgetWithText(TextField, 'Artikel'), 'Milch');
    await tester.tap(find.byTooltip('Artikel hinzufuegen'));
    await tester.pumpAndSettle();

    expect(createdGroup, 'Supermarkt');
    expect(createdTitle, 'Milch');
    expect(createdQuantity, '2 Liter');
    expect(find.text('Milch'), findsWidgets);
    expect(find.text('2 Liter'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.byIcon(Icons.drag_handle).last,
      const Offset(0, -180),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();

    expect(updatedOrder, ['milk', 'bread']);

    final checkbox = find.widgetWithText(CheckboxListTile, 'Milch');
    expect(tester.widget<CheckboxListTile>(checkbox).value, isFalse);

    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
    expect(updatedItemId, 'milk');

    final doneSwitch = find.widgetWithText(
      SwitchListTile,
      'Erledigte anzeigen',
    );
    await tester.ensureVisible(doneSwitch);
    await tester.tap(doneSwitch);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(CheckboxListTile, 'Milch'), findsNothing);

    await tester.ensureVisible(doneSwitch);
    await tester.tap(doneSwitch);
    await tester.pumpAndSettle();
    final deleteButton = find.byTooltip('Listenpunkt loeschen').first;
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(deletedItemId, 'milk');

    await tester.tap(find.text('Drogerie'));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Eintraege.'), findsOneWidget);

    await controller.close();
  });

  testWidgets('history shows month totals and filters by transaction type', (
    tester,
  ) async {
    final transactions = [
      _transaction(
        id: 'grocery',
        amountCent: 1200,
        category: '01_Lebensmittel',
        note: 'Supermarkt',
        date: _currentMonthDate(day: 2),
      ),
      _transaction(
        id: 'income',
        type: TransactionType.income,
        amountCent: 5000,
        category: 'Gehalt',
        note: 'Lohn',
        date: _currentMonthDate(day: 1),
      ),
    ];

    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 2,
      entryRepository: EntryRepository.test(
        watchTransactionsForHousehold: (_) => Stream.value(transactions),
      ),
    );
    await tester.pump();

    expect(find.text('2 Buchungen'), findsOneWidget);
    expect(find.text('Ausgaben: 12,00'), findsOneWidget);
    expect(find.text('Einnahmen: 50,00'), findsOneWidget);
    expect(find.text('Supermarkt'), findsOneWidget);
    expect(find.text('Lohn'), findsOneWidget);

    await tester.tap(find.text('Einnahmen'));
    await tester.pumpAndSettle();

    expect(find.text('Lohn'), findsOneWidget);
    expect(find.text('Supermarkt'), findsNothing);
  });

  testWidgets('shows stream errors', (tester) async {
    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 1,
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
      initialSelectedIndex: 2,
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
    final editDate = _currentMonthDate(day: 6);
    final transaction = _transaction(
      id: 'entry-to-edit',
      amountCent: 1200,
      category: '01_Lebensmittel',
      note: 'Supermarkt',
      date: editDate,
    );

    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 2,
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
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(updatedTransaction, isNotNull);
    expect(updatedTransaction!.householdId, 'household-1');
    expect(updatedTransaction!.entryId, 'entry-to-edit');
    expect(updatedTransaction!.type, TransactionType.expense);
    expect(updatedTransaction!.amountCent, 1420);
    expect(updatedTransaction!.category, '01_Lebensmittel');
    expect(updatedTransaction!.person, 'Alex');
    expect(updatedTransaction!.date, editDate);
    expect(updatedTransaction!.note, 'Baecker');
    expect(find.text('Buchung bearbeiten'), findsNothing);
  });
}

DateTime _currentMonthDate({required int day}) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, day);
}

Future<void> _tapSave(WidgetTester tester) async {
  final saveButton = find.widgetWithText(FilledButton, 'Speichern');
  await tester.ensureVisible(saveButton);
  await tester.tap(saveButton);
}

Future<void> _pumpHomeScreen(
  WidgetTester tester, {
  required EntryRepository entryRepository,
  SharedListRepository? sharedListRepository,
  int initialSelectedIndex = 0,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        authRepository: AuthRepository.test(),
        entryRepository: entryRepository,
        sharedListRepository:
            sharedListRepository ?? SharedListRepository.test(),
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
        initialSelectedIndex: initialSelectedIndex,
      ),
    ),
  );
}

SharedListItem _listItem({
  required String id,
  required SharedListType type,
  required String group,
  required String title,
  String? topic,
  String? quantity,
  bool isDone = false,
  int sortOrder = 0,
}) {
  return SharedListItem(
    id: id,
    householdId: 'household-1',
    type: type,
    group: group,
    title: title,
    topic: topic,
    quantity: quantity,
    isDone: isDone,
    sortOrder: sortOrder,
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
