import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../models/trashpot_report.dart';
import '../repositories/moderation_repository.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/menu_card.dart';
import '../widgets/tab_header.dart';

/// Area admin: approvazione delle nuove segnalazioni e moderazione.
/// Raggiungibile solo con la custom claim `admin` (vedi redirect in app.dart).
class AmministrazioneScreen extends StatefulWidget {
  AmministrazioneScreen({super.key, ModerationRepository? moderationRepository})
    : _moderation = moderationRepository ?? ModerationRepository();

  final ModerationRepository _moderation;

  @override
  State<AmministrazioneScreen> createState() => _AmministrazioneScreenState();
}

class _AmministrazioneScreenState extends State<AmministrazioneScreen> {
  // Memorizzato: ricrearlo a ogni build riaprirebbe l'ascolto su Firestore.
  late final Stream<List<TrashpotReport>> _pending = widget._moderation
      .watchPendingReports();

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
              const BackHeader(title: 'Amministrazione'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    const SectionLabel('Nuove segnalazioni'),
                    MenuCard(
                      children: [
                        StreamBuilder<List<TrashpotReport>>(
                          stream: _pending,
                          builder: (context, snap) {
                            final count = snap.data?.length;
                            return MenuTile(
                              icon: AppIcons.pending,
                              label: 'Da approvare',
                              subtitle: switch (count) {
                                null => 'Foto e dettagli da controllare',
                                0 => 'Nessuna in attesa',
                                1 => '1 in attesa',
                                _ => '$count in attesa',
                              },
                              bg: AppColors.purpleLight,
                              fg: AppColors.purpleDark,
                              trailing: (count ?? 0) > 0
                                  ? _CountBadge(count: count!)
                                  : null,
                              onTap: () => context.push(AppRoutes.approvazioni),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const SectionLabel('Elenchi'),
                    MenuCard(
                      children: [
                        MenuTile(
                          icon: AppIcons.place,
                          label: 'Tutti i trashpot',
                          subtitle: 'Dal più recente, con filtri per stato',
                          bg: AppColors.greenLight,
                          fg: AppColors.greenDark,
                          onTap: () => context.push(AppRoutes.adminTrashpot),
                        ),
                        MenuTile(
                          icon: AppIcons.users,
                          label: 'Utenti',
                          subtitle: 'Email, punti, segnalazioni, blocco',
                          bg: AppColors.yellowLight,
                          fg: AppColors.yellowText,
                          onTap: () => context.push(AppRoutes.adminUtenti),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const SectionLabel('Moderazione'),
                    MenuCard(
                      children: [
                        MenuTile(
                          icon: AppIcons.shield,
                          label: 'Contenuti e utenti bloccati',
                          subtitle: 'Segnalati dagli utenti, spariti, bloccati',
                          bg: AppColors.blueLight,
                          fg: AppColors.blueText,
                          onTap: () => context.push(AppRoutes.moderazione),
                        ),
                      ],
                    ),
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

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 28),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.purple,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
