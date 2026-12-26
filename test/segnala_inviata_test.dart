import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashpotting_v3/screens/segnala_screen.dart';

void main() {
  testWidgets('riepilogo dopo l\'invio: in attesa di approvazione', (
    tester,
  ) async {
    var another = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SegnalaInviata(onAnother: () => another++)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Segnalazione inviata!'), findsOneWidget);
    expect(find.text('In attesa di approvazione'), findsOneWidget);
    expect(find.text('Torna alla mappa'), findsOneWidget);
    expect(find.text('Le mie segnalazioni'), findsOneWidget);

    await tester.ensureVisible(find.text('Segnala un altro trashpot'));
    await tester.tap(find.text('Segnala un altro trashpot'));
    expect(another, 1);
  });
}
