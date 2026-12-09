import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:trashpotting_v3/app.dart';
import 'package:trashpotting_v3/l10n/l10n.dart';

/// Avvia l'app con la lingua del telefono [locale] e controlla i testi del
/// Login.
Future<void> _expectLogin(
  WidgetTester tester, {
  required Locale locale,
  required String welcome,
  required String logIn,
  required String signUp,
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final previous = debugDefaultTargetPlatformOverride;
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  try {
    await tester.pumpWidget(
      const TrashpottingApp(firebaseReady: false, firebaseError: 'test skip'),
    );
    await tester.pump();

    expect(find.text(welcome), findsOneWidget);
    expect(find.text(logIn), findsOneWidget);
    // Il link è in fondo alla pagina: va portato a schermo.
    await tester.scrollUntilVisible(
      find.text(signUp),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(signUp), findsOneWidget);
  } finally {
    debugDefaultTargetPlatformOverride = previous;
  }
}

void main() {
  // ThemeController usa SharedPreferencesAsync: nei test serve un backend.
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  // L'app aggiorna la lingua dei testi fuori dai widget: si torna
  // all'italiano per gli altri test.
  tearDown(() => L10n.current = lookupAppLocalizations(const Locale('it')));

  testWidgets('Login is the first screen on app startup', (
    WidgetTester tester,
  ) async {
    await _expectLogin(
      tester,
      locale: const Locale('it'),
      welcome: 'Bentornato',
      logIn: 'Accedi',
      signUp: 'Registrati',
    );
  });

  testWidgets('Login is in English on a non-Italian phone', (
    WidgetTester tester,
  ) async {
    await _expectLogin(
      tester,
      locale: const Locale('en', 'US'),
      welcome: 'Welcome back',
      logIn: 'Log in',
      signUp: 'Sign up',
    );
  });
}
