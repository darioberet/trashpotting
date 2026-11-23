import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:trashpotting_v3/services/install_prompt.dart';
import 'package:trashpotting_v3/widgets/install_banner.dart';

Widget _host(
  ValueNotifier<InstallMode> mode, {
  Future<bool> Function()? prompt,
}) => MaterialApp(
  home: Scaffold(
    bottomNavigationBar: InstallBanner(mode: mode, prompt: prompt),
  ),
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('nascosta se già installata o fuori dal telefono', (
    tester,
  ) async {
    final mode = ValueNotifier(InstallMode.installed);
    await tester.pumpWidget(_host(mode));
    await tester.pumpAndSettle();
    expect(find.text('Installa Trashpotting'), findsNothing);

    mode.value = InstallMode.none;
    await tester.pump();
    expect(find.text('Installa Trashpotting'), findsNothing);
  });

  testWidgets('su Android apre la finestra del browser', (tester) async {
    var prompted = 0;
    final mode = ValueNotifier(InstallMode.prompt);
    await tester.pumpWidget(
      _host(
        mode,
        prompt: () async {
          prompted++;
          return true;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Installa'));
    await tester.pumpAndSettle();
    expect(prompted, 1);
  });

  testWidgets('su iPhone mostra i passi da fare a mano', (tester) async {
    await tester.pumpWidget(_host(ValueNotifier(InstallMode.ios)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Installa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aggiungi alla schermata Home'), findsOneWidget);
  });

  testWidgets('chiusa con la X non torna più', (tester) async {
    final mode = ValueNotifier(InstallMode.manual);
    await tester.pumpWidget(_host(mode));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Non ora'));
    await tester.pumpAndSettle();
    expect(find.text('Installa Trashpotting'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_host(mode));
    await tester.pumpAndSettle();
    expect(find.text('Installa Trashpotting'), findsNothing);
  });
}
