import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashpotting_v3/theme/app_icons.dart';
import 'package:trashpotting_v3/widgets/state_message.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('senza azione non mostra pulsanti', (tester) async {
    await tester.pumpWidget(
      _host(
        const StateMessage(
          icon: AppIcons.place,
          title: 'Niente da queste parti',
          message: 'Prova ad allargare il raggio.',
        ),
      ),
    );

    expect(find.text('Niente da queste parti'), findsOneWidget);
    expect(find.text('Riprova'), findsNothing);
  });

  testWidgets('in poco spazio toglie l\'icona', (tester) async {
    Widget sized(double height) => _host(
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: height,
          child: const StateMessage(
            icon: AppIcons.place,
            title: 'Niente da queste parti',
            message: 'Prova ad allargare il raggio.',
          ),
        ),
      ),
    );

    await tester.pumpWidget(sized(600));
    expect(find.byIcon(AppIcons.place), findsOneWidget);

    await tester.pumpWidget(sized(300));
    expect(find.byIcon(AppIcons.place), findsNothing);
    expect(find.text('Niente da queste parti'), findsOneWidget);
  });

  testWidgets('senza icona mostra solo i testi', (tester) async {
    await tester.pumpWidget(
      _host(
        const StateMessage(
          title: 'Niente da queste parti',
          message: 'Prova ad allargare il raggio.',
        ),
      ),
    );

    expect(find.byType(Icon), findsNothing);
    expect(find.text('Niente da queste parti'), findsOneWidget);
  });

  testWidgets('resta centrato anche con un testo corto', (tester) async {
    await tester.pumpWidget(
      _host(
        const StateMessage(
          icon: AppIcons.leaderboard,
          title: 'Sii il primo a segnalare!',
          message: 'Corto.',
        ),
      ),
    );

    final screen = tester.getRect(find.byType(Scaffold));
    final icon = tester.getCenter(find.byIcon(AppIcons.leaderboard));
    final title = tester.getCenter(find.text('Sii il primo a segnalare!'));
    expect(icon.dx, closeTo(screen.center.dx, 0.5));
    expect(title.dx, closeTo(screen.center.dx, 0.5));
  });

  testWidgets('il pulsante chiama l\'azione', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      _host(
        StateMessage(
          icon: AppIcons.offline,
          title: 'Classifica non disponibile',
          message: 'Controlla la connessione e riprova.',
          actionLabel: 'Riprova',
          onAction: () => retried++,
        ),
      ),
    );

    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });
}
