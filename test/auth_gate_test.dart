import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/models/auth_user.dart';
import 'package:haushaltsbuch_app/models/household.dart';
import 'package:haushaltsbuch_app/models/user_membership.dart';
import 'package:haushaltsbuch_app/repositories/auth_repository.dart';
import 'package:haushaltsbuch_app/repositories/entry_repository.dart';
import 'package:haushaltsbuch_app/repositories/household_repository.dart';
import 'package:haushaltsbuch_app/repositories/shared_list_repository.dart';
import 'package:haushaltsbuch_app/screens/auth/auth_gate.dart';

void main() {
  testWidgets('shows login when no user is signed in', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authRepository: AuthRepository.test(
            authUserChanges: () => Stream.value(null),
          ),
          householdRepository: HouseholdRepository.test(
            getOrCreatePrivateHouseholdForUser: ({required userId}) async {
              throw StateError('Should not load household without user.');
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Anmelden'), findsWidgets);
    expect(find.widgetWithText(TextField, 'E-Mail'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Passwort'), findsOneWidget);
  });

  testWidgets('shows home when signed in and household loads', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authRepository: AuthRepository.test(
            authUserChanges: () => Stream.value(
              const AuthUser(
                id: 'user-1',
                displayName: 'Robin',
                email: 'robin@example.com',
              ),
            ),
          ),
          entryRepository: EntryRepository.test(),
          sharedListRepository: SharedListRepository.test(),
          householdRepository: HouseholdRepository.test(
            getOrCreatePrivateHouseholdForUser: ({required userId}) async {
              return _householdMembership(userId: userId);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Eingabe'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Betrag'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Person'), findsOneWidget);
  });

  testWidgets('shows retry and sign out when household loading fails', (
    tester,
  ) async {
    var signOutWasCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authRepository: AuthRepository.test(
            authUserChanges: () => Stream.value(const AuthUser(id: 'user-1')),
            signOut: () async {
              signOutWasCalled = true;
            },
          ),
          householdRepository: HouseholdRepository.test(
            getOrCreatePrivateHouseholdForUser: ({required userId}) async {
              throw StateError('Household unavailable');
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Haushalt konnte nicht geladen werden.'), findsOneWidget);
    expect(find.textContaining('Household unavailable'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Erneut versuchen'),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextButton, 'Abmelden'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Abmelden'));
    await tester.pump();

    expect(signOutWasCalled, isTrue);
  });
}

HouseholdMembership _householdMembership({required String userId}) {
  return HouseholdMembership(
    household: const Household(
      id: 'household-1',
      name: 'Privat',
      createdBy: 'user-1',
    ),
    membership: UserMembership(
      id: 'membership-1',
      userId: userId,
      householdId: 'household-1',
      role: 'owner',
      aktiv: true,
    ),
  );
}
