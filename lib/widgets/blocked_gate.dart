import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_button.dart';
import 'illustration.dart';

/// Schermata mostrata sopra l'app a un utente bloccato da un admin. Le
/// regole Firestore impediscono comunque le scritture: questa schermata
/// spiega perché, invece di lasciare errori di permesso a ogni azione.
class BlockedGate extends StatelessWidget {
  const BlockedGate({
    super.key,
    required this.blocked,
    required this.onSignOut,
    required this.child,
  });

  final bool blocked;
  final Future<void> Function() onSignOut;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!blocked) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: Material(
            color: AppColors.bgAlt,
            child: IllustratedMessage(
              illustration: const Center(
                child: Icon(AppIcons.block, size: 96, color: AppColors.redPin),
              ),
              badge: (
                icon: AppIcons.shield,
                label: context.l10n.authBlockedBadge,
                bg: AppColors.redLight,
                fg: AppColors.redText,
              ),
              title: context.l10n.authBlockedTitle,
              message: context.l10n.authBlockedBody,
              note: IllustratedNote(
                icon: AppIcons.email,
                boldLead: context.l10n.authBlockedMistake,
                text: context.l10n.authBlockedContact(
                  'dario.berettini.eco@gmail.com',
                ),
                bg: AppColors.purpleLight,
                fg: AppColors.purpleDark,
              ),
              primary: AppButton(
                label: context.l10n.authSignOut,
                icon: AppIcons.logout,
                variant: AppButtonVariant.secondary,
                onPressed: onSignOut,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
