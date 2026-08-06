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
    expect(find.text('Uebersicht'), findsOneWidget);
    expect(find.text('Verlauf'), findsOneWidget);
    expect(find.text('Neue Buchung'), findsOneWidget);
    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.text('Neue Buchung'));
    await tester.pump();

    expect(selectedIndex, 2);
  });
}
