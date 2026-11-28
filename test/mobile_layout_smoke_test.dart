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
  testWidgets('entry tab fits a narrow Android viewport', (tester) async {
    await _setNarrowPhoneViewport(tester);

    await _pumpHomeScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('Eingabe'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Betrag'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Person'), findsOneWidget);
    expect(find.text('Speichern'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history tab scrolls on a narrow Android viewport', (
    tester,
  ) async {
    await _setNarrowPhoneViewport(tester);

    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 2,
      transactions: [
        _transaction(
          id: 'rent',
          amountCent: 86500,
          category: '04_Wohnen',
          note: 'Miete Hauptwohnung',
          date: _currentMonthDate(day: 2),
        ),
        _transaction(
          id: 'groceries',
          amountCent: 4389,
          category: '01_Lebensmittel',
          note: 'Wocheneinkauf',
          date: _currentMonthDate(day: 1),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Verlauf'), findsWidgets);
    expect(find.text('2 Buchungen'), findsOneWidget);
    expect(find.text('Miete Hauptwohnung'), findsOneWidget);
    expect(find.byTooltip('Bearbeiten'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists tab handles long entries on a narrow Android viewport', (
    tester,
  ) async {
    await _setNarrowPhoneViewport(tester);

    await _pumpHomeScreen(
      tester,
      initialSelectedIndex: 3,
      listItems: [
        _listItem(
          id: 'detergent',
          type: SharedListType.shopping,
          group: 'Drogerie',
          title: 'Waschmittel sensitiv Familienpackung',
          quantity: '2 Packungen',
        ),
        _listItem(
          id: 'balcony',
          type: SharedListType.todo,
          group: 'Gemeinsam',
          topic: 'Wohnung',
          title: 'Balkonpflanzen umtopfen und Erde kaufen',
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Listen'), findsWidgets);
    expect(find.text('Einkaufslisten'), findsOneWidget);

    await tester.tap(find.text('Drogerie'));
    await tester.pumpAndSettle();

    expect(find.text('Waschmittel sensitiv Familienpackung'), findsOneWidget);
    expect(find.text('2 Packungen'), findsOneWidget);

    await tester.tap(find.text('To-do'));
    await tester.pumpAndSettle();

    expect(
      find.text('Balkonpflanzen umtopfen und Erde kaufen'),
      findsOneWidget,
    );
    expect(find.text('Wohnung'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

DateTime _currentMonthDate({required int day}) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, day);
}

Future<void> _setNarrowPhoneViewport(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(360, 640));
  tester.view.devicePixelRatio = 1;
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _pumpHomeScreen(
  WidgetTester tester, {
  int initialSelectedIndex = 0,
  List<HouseholdTransaction> transactions = const [],
  List<SharedListItem> listItems = const [],
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        authRepository: AuthRepository.test(),
        entryRepository: EntryRepository.test(
          watchTransactionsForHousehold: (_) => Stream.value(transactions),
        ),
        sharedListRepository: SharedListRepository.test(
          watchItemsForHousehold: (_) => Stream.value(listItems),
        ),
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

HouseholdTransaction _transaction({
  required String id,
  required int amountCent,
  required String category,
  required DateTime date,
  required String note,
}) {
  return HouseholdTransaction(
    id: id,
    householdId: 'household-1',
    userId: 'user-1',
    type: TransactionType.expense,
    amountCent: amountCent,
    category: category,
    person: 'Robin',
    date: date,
    yearMonth: yearMonthFromDate(date),
    note: note,
  );
}

SharedListItem _listItem({
  required String id,
  required SharedListType type,
  required String group,
  required String title,
  String? topic,
  String? quantity,
}) {
  return SharedListItem(
    id: id,
    householdId: 'household-1',
    type: type,
    group: group,
    title: title,
    topic: topic,
    quantity: quantity,
    isDone: false,
    sortOrder: 0,
  );
}
