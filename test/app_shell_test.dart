import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/widgets/app_shell.dart';

void main() {
  testWidgets('shows title, body and navigation destinations', (tester) async {
    int? selectedIndex;

    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          title: 'Haushalt',
          selectedIndex: 1,
          onDestinationSelected: (index) => selectedIndex = index,
          body: const Text('Systembereit'),
        ),
      ),
    );

    expect(find.text('Haushalt'), findsOneWidget);
    expect(find.text('Systembereit'), findsOneWidget);
    expect(find.text('Eingabe'), findsOneWidget);
    expect(find.text('Auswertung'), findsOneWidget);
    expect(find.text('Verlauf'), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Verlauf'));
    await tester.pump();

    expect(selectedIndex, 2);
  });
}
