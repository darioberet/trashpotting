import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Lingue dell'app. L'italiano è la lingua di riferimento (app_it.arb).
const kAppLocales = [Locale('it'), Locale('en')];

/// Lingua da usare per una lingua del telefono: italiano se il telefono è in
/// italiano, inglese per tutte le altre.
Locale resolveAppLocale(Locale? device) =>
    device?.languageCode == 'it' ? const Locale('it') : const Locale('en');

/// Testi tradotti fuori dai widget (view model, servizi, messaggi d'errore):
/// segue la lingua attiva dell'app, aggiornata da [TrashpottingApp].
/// Nei widget usare `context.l10n`, che li ridisegna al cambio di lingua.
abstract final class L10n {
  static AppLocalizations current = lookupAppLocalizations(const Locale('it'));

  static String get languageCode => current.localeName;
}

extension L10nContext on BuildContext {
  /// Testi tradotti. Senza traduzioni nell'albero (alcuni test) usa quelli
  /// della lingua attiva.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? L10n.current;
}
