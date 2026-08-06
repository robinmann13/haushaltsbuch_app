import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/repositories/auth_repository.dart';
import 'package:haushaltsbuch_app/screens/auth/login_screen.dart';

void main() {
  testWidgets('shows login form actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: AuthRepository.test())),
    );

    expect(find.widgetWithText(TextField, 'E-Mail'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Passwort'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Konto erstellen'), findsOneWidget);
  });

  testWidgets('submits trimmed email and password', (tester) async {
    String? submittedEmail;
    String? submittedPassword;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authRepository: AuthRepository.test(
            signIn: ({required email, required password}) async {
              submittedEmail = email;
              submittedPassword = password;
            },
          ),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'E-Mail'),
      ' robin@example.com ',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Passwort'),
      'secret-password',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Anmelden'));
    await tester.pump();

    expect(submittedEmail, 'robin@example.com');
    expect(submittedPassword, 'secret-password');
  });

  testWidgets('opens register screen with the same fake repository', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: AuthRepository.test())),
    );

    await tester.tap(find.widgetWithText(TextButton, 'Konto erstellen'));
    await tester.pumpAndSettle();

    expect(find.text('Registrieren'), findsWidgets);
    expect(
      find.widgetWithText(TextButton, 'Zurueck zur Anmeldung'),
      findsOneWidget,
    );
  });
}
