import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/install_prompt.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_button.dart';

/// Installa l'app web: la finestra del browser se c'è, altrimenti le
/// istruzioni per farlo a mano (iPhone e altri browser).
Future<void> installApp(
  BuildContext context, {
  InstallMode? mode,
  Future<bool> Function()? prompt,
}) async {
  final current = mode ?? InstallPrompt.instance.mode.value;
  if (current == InstallMode.prompt) {
    await (prompt ?? InstallPrompt.instance.prompt)();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _InstallHelpSheet(ios: current == InstallMode.ios),
  );
}

/// Striscia "Installa Trashpotting" sopra la barra in basso. Compare solo nel
/// browser del telefono, finché l'app non è installata o la si chiude con la X
/// (scelta ricordata).
class InstallBanner extends StatefulWidget {
  const InstallBanner({super.key, this.mode, this.prompt});

  /// Per i test; di norma [InstallPrompt.instance].
  final ValueListenable<InstallMode>? mode;
  final Future<bool> Function()? prompt;

  static const dismissedKey = 'installBannerDismissed';

  @override
  State<InstallBanner> createState() => _InstallBannerState();
}

class _InstallBannerState extends State<InstallBanner> {
  final _preferences = SharedPreferencesAsync();

  // Nascosta finché non si sa se era già stata chiusa.
  bool _dismissed = true;

  ValueListenable<InstallMode> get _mode =>
      widget.mode ?? InstallPrompt.instance.mode;

  @override
  void initState() {
    super.initState();
    _loadDismissed();
  }

  Future<void> _loadDismissed() async {
    var dismissed = false;
    try {
      dismissed =
          await _preferences.getBool(InstallBanner.dismissedKey) ?? false;
    } catch (_) {}
    if (mounted) setState(() => _dismissed = dismissed);
  }

  void _dismiss() {
    setState(() => _dismissed = true);
    _preferences.setBool(InstallBanner.dismissedKey, true).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InstallMode>(
      valueListenable: _mode,
      builder: (context, mode, _) {
        if (_dismissed || !mode.canInstall) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: AppColors.mintBorder, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 40,
                  height: 40,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Installa Trashpotting',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Aprila dalla schermata Home, come un\'app.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Installa',
                // Verde: il giallo resta solo per "Segnala", subito sopra.
                variant: AppButtonVariant.green,
                height: 40,
                expand: false,
                onPressed: () =>
                    installApp(context, mode: mode, prompt: widget.prompt),
              ),
              IconButton(
                tooltip: 'Non ora',
                onPressed: _dismiss,
                icon: const Icon(
                  AppIcons.close,
                  size: 18,
                  color: AppColors.textDisabled,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InstallHelpSheet extends StatelessWidget {
  const _InstallHelpSheet({required this.ios});

  final bool ios;

  @override
  Widget build(BuildContext context) {
    final steps = ios
        ? const [
            (AppIcons.share, 'Tocca Condividi nella barra del browser.'),
            (AppIcons.addToHome, 'Scegli "Aggiungi alla schermata Home".'),
            (AppIcons.check, 'Tocca "Aggiungi": l\'icona compare tra le app.'),
          ]
        : const [
            (AppIcons.more, 'Apri il menu del browser (in alto a destra).'),
            (
              AppIcons.addToHome,
              'Scegli "Installa app" o "Aggiungi a schermata Home".',
            ),
            (AppIcons.check, 'Conferma: l\'icona compare tra le app.'),
          ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Installa Trashpotting',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tre passi e la trovi sulla schermata Home, come le altre app.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            for (final (i, (icon, text)) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.greenLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 20, color: AppColors.greenDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${i + 1}. $text',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 20 / 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Ho capito',
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
