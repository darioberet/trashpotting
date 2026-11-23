import 'package:flutter/foundation.dart';

import 'install_prompt_stub.dart'
    if (dart.library.js_interop) 'install_prompt_web.dart'
    as platform;

/// Come si può installare l'app dal browser in cui gira.
enum InstallMode {
  /// Già aperta come app installata (o installata adesso).
  installed,

  /// Il browser offre la sua finestra di installazione (Chrome su Android).
  prompt,

  /// iPhone/iPad: si installa a mano da Condividi → "Aggiungi a Home".
  ios,

  /// Altri browser da telefono: si installa a mano dal menu del browser.
  manual,

  /// Computer o app Android nativa: non si propone niente.
  none;

  /// Se ha senso invitare a installare.
  bool get canInstall => this == prompt || this == ios || this == manual;
}

/// Invito a installare l'app web (PWA). Il browser avvisa quando la finestra
/// di installazione diventa disponibile (script in `web/index.html`), quindi
/// [mode] può cambiare mentre l'app è aperta.
class InstallPrompt {
  InstallPrompt._() {
    platform.onChange(_refresh);
    _refresh();
  }

  static final instance = InstallPrompt._();

  final ValueNotifier<InstallMode> mode = ValueNotifier(InstallMode.none);

  void _refresh() => mode.value =
      InstallMode.values.asNameMap()[platform.mode()] ?? InstallMode.none;

  /// Apre la finestra del browser; true se l'utente ha installato.
  Future<bool> prompt() => platform.prompt();
}
