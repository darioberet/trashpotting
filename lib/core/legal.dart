import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';

/// Pagine legali pubblicate su Firebase Hosting (cartella `hosting/`).
/// Gli stessi link vanno nella scheda dello store (Google Play).
abstract final class LegalLinks {
  static const _base = 'https://trashpotting.com';
  static final privacy = Uri.parse('$_base/privacy');
  static final terms = Uri.parse('$_base/termini');
  static final accountDeletion = Uri.parse('$_base/eliminazione-account');

  /// Landing page: cos'è e come funziona (hosting/scopri.html), nella lingua
  /// dell'app.
  /// Pagina pubblica di un trashpot condiviso (functions/share_page.js):
  /// si vede anche senza account.
  static Uri report(String id) => Uri.parse('$_base/t/$id');

  static Uri get about => Uri.parse('$_base/scopri?lang=${L10n.languageCode}');

  /// Versione di privacy e termini accettata in registrazione: va aumentata
  /// quando i testi cambiano in modo rilevante.
  static const version = 1;

  static Future<bool> open(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.inAppBrowserView);
}
