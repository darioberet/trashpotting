import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lingua scelta dall'utente (Impostazioni → Lingua), salvata sul
/// dispositivo. `null` = automatica, cioè quella del telefono.
class LocaleController extends ChangeNotifier {
  LocaleController({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _prefsKey = 'app_locale';

  final SharedPreferencesAsync _preferences;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> load() async {
    final stored = await _preferences.getString(_prefsKey);
    final parsed = _parse(stored);
    if (parsed != _locale) {
      _locale = parsed;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _preferences.remove(_prefsKey);
    } else {
      await _preferences.setString(_prefsKey, locale.languageCode);
    }
  }

  Locale? _parse(String? value) => switch (value) {
    'it' => const Locale('it'),
    'en' => const Locale('en'),
    _ => null,
  };
}

class LocaleControllerScope extends InheritedNotifier<LocaleController> {
  const LocaleControllerScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController watch(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<LocaleControllerScope>();
    assert(scope != null, 'LocaleControllerScope non trovato nel widget tree.');
    return scope!.notifier!;
  }
}
