import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../repositories/leaderboard_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/user_profile_repository.dart';
import '../services/auth_service.dart';
import '../services/push_service.dart';
import '../l10n/l10n.dart';
import '../state/app_session.dart';
import '../state/locale_controller.dart';
import '../state/theme_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_card.dart';
import '../widgets/tab_header.dart';

class ImpostazioniScreen extends StatelessWidget {
  const ImpostazioniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BackHeader(title: 'Impostazioni'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    24 + MediaQuery.of(context).padding.bottom,
                  ),
                  children: const [
                    _NotificationsSection(),
                    // Il tema scuro va rifatto per il redesign: finché è
                    // bloccato la scelta non compare.
                    if (kDarkThemeEnabled) ...[
                      SizedBox(height: 24),
                      _ThemeSection(),
                    ],
                    SizedBox(height: 24),
                    _LanguageSection(),
                    SizedBox(height: 24),
                    _AccountSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Preferenze notifiche. Le notifiche personali (zona ripulita, promemoria
/// eventi) sono sempre attive finché Android le consente; quella "vicino a
/// me" si può disattivare.
class _NotificationsSection extends StatelessWidget {
  const _NotificationsSection();

  @override
  Widget build(BuildContext context) {
    final uid = AppSessionScope.watch(context).currentUserId;
    if (uid == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Notifiche'),
        MenuCard(
          children: [
            StreamBuilder<bool>(
              stream: PushService.instance.watchNearbyEnabled(uid),
              builder: (context, snap) {
                final enabled = snap.data ?? true;
                void toggle() =>
                    PushService.instance.setNearbyEnabled(uid, !enabled);
                return MergeSemantics(
                  child: MenuTile(
                    icon: AppIcons.nearMe,
                    label: 'Segnalazioni vicino a me',
                    subtitle:
                        'Al massimo una al giorno, entro 5 km dall\'ultima '
                        'posizione in cui hai aperto l\'app.',
                    bg: AppColors.greenLight,
                    fg: AppColors.greenDark,
                    onTap: snap.hasData ? toggle : null,
                    trailing: Switch(
                      value: enabled,
                      onChanged: snap.hasData ? (_) => toggle() : null,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Ricevi sempre le notifiche quando una tua segnalazione viene '
            'ripulita e il giorno prima degli eventi a cui partecipi. Puoi '
            'disattivare tutte le notifiche dalle impostazioni di Android.',
            style: TextStyle(
              fontSize: 13,
              height: 19 / 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeSection extends StatelessWidget {
  const _ThemeSection();

  static const _options = [
    (mode: ThemeMode.light, label: 'Chiaro', icon: AppIcons.themeLight),
    (mode: ThemeMode.dark, label: 'Scuro', icon: AppIcons.themeDark),
    (
      mode: ThemeMode.system,
      label: 'Automatico (di sistema)',
      icon: AppIcons.themeAuto,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = ThemeControllerScope.watch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Aspetto'),
        MenuCard(
          children: [
            for (final option in _options)
              MenuTile(
                icon: option.icon,
                label: option.label,
                bg: AppColors.yellowLight,
                fg: AppColors.yellowText,
                onTap: () => controller.setMode(option.mode),
                trailing: Icon(
                  controller.mode == option.mode
                      ? AppIcons.radioOn
                      : AppIcons.radioOff,
                  size: 20,
                  color: controller.mode == option.mode
                      ? AppColors.greenBrand
                      : AppColors.textDisabled,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Lingua dell'app: automatica (quella del telefono), italiano o inglese.
class _LanguageSection extends StatelessWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context) {
    final controller = LocaleControllerScope.watch(context);
    final l10n = context.l10n;
    final options = [
      (locale: null, label: l10n.langAuto),
      (locale: const Locale('it'), label: l10n.langItalian),
      (locale: const Locale('en'), label: l10n.langEnglish),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.settingsLanguage),
        MenuCard(
          children: [
            for (final option in options)
              MenuTile(
                icon: AppIcons.language,
                label: option.label,
                bg: AppColors.greenLight,
                fg: AppColors.greenDark,
                onTap: () => controller.setLocale(option.locale),
                trailing: Icon(
                  controller.locale == option.locale
                      ? AppIcons.radioOn
                      : AppIcons.radioOff,
                  size: 20,
                  color: controller.locale == option.locale
                      ? AppColors.greenBrand
                      : AppColors.textDisabled,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Elimina account": qui e non nel Profilo, lontano dal Logout, per non
/// toccarlo per sbaglio. Obbligatoria per gli store: un'app che permette di
/// creare un account deve permettere di eliminarlo.
class _AccountSection extends StatefulWidget {
  const _AccountSection();

  @override
  State<_AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<_AccountSection> {
  final _auth = AuthService();
  final ReportRepository _reports = FirestoreReportRepository();
  final _profiles = UserProfileRepository();
  final LeaderboardRepository _leaderboard = FirestoreLeaderboardRepository();
  bool _deleting = false;

  Future<void> _confirmDeleteAccount() async {
    // Presa subito: a eliminazione riuscita si torna al login e questa
    // schermata si chiude, ma il messaggio deve comparire lo stesso.
    final session = AppSessionScope.of(context);
    final uid = session.currentUserId;
    if (uid == null) return;

    // La password serve per il ri-login che Firebase esige prima di
    // eliminare un account: chiederla subito evita di cancellare i dati e
    // poi fallire su `requires-recent-login` lasciando l'account a metà.
    final password = await showDialog<String>(
      context: context,
      builder: (ctx) => const _DeleteAccountDialog(),
    );
    if (password == null || !mounted) return;

    setState(() => _deleting = true);
    try {
      await _auth.reauthenticateWithPassword(password);
      await _reports.anonymizeUserReports(uid);
      await PushService.instance.deleteUserData(uid);
      await _profiles.deleteProfile(uid);
      try {
        await _leaderboard.deleteEntry(uid);
      } catch (e) {
        debugPrint('Rimozione dalla classifica non riuscita: $e');
      }
      await _auth.deleteAccount();
      session.publishInfo('Account eliminato.');
    } catch (e) {
      session.publishError(e, fallback: 'Eliminazione account non riuscita.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = AppSessionScope.watch(context).currentUserId;
    if (uid == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Account'),
        MenuCard(
          children: [
            MenuTile(
              icon: AppIcons.delete,
              label: 'Elimina account',
              subtitle: 'Elimina definitivamente il tuo account',
              bg: AppColors.redLight,
              fg: AppColors.redText,
              labelColor: AppColors.redText,
              trailing: _deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onTap: _deleting ? null : _confirmDeleteAccount,
            ),
          ],
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _password.text;
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Elimina account'),
      // Scorrevole: con la tastiera aperta il dialog si accorcia e il
      // contenuto altrimenti sfora sopra i pulsanti.
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Questa azione è irreversibile.\n\nIl tuo account e il tuo posto in '
            'classifica verranno eliminati. Le tue segnalazioni rimarranno '
            'sulla mappa in forma anonima.\n\nInserisci la password per '
            'confermare.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: _obscure,
            autofocus: true,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Mostra password' : 'Nascondi password',
                icon: Icon(_obscure ? AppIcons.hidden : AppIcons.visible),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annulla'),
        ),
        ListenableBuilder(
          listenable: _password,
          builder: (context, _) => FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
              minimumSize: const Size(88, 40),
            ),
            onPressed: _password.text.isEmpty ? null : _submit,
            child: const Text('Elimina'),
          ),
        ),
      ],
    );
  }
}
