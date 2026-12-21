import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../models/trashpot_report.dart';
import '../repositories/moderation_repository.dart';
import '../routes.dart';
import '../services/push_service.dart';
import '../state/app_session.dart';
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
    final l10n = context.l10n;
    final session = AppSessionScope.of(context);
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
              BackHeader(title: l10n.adminTitle),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    SectionLabel(l10n.adminNewReports),
                    MenuCard(
                      children: [
                        StreamBuilder<List<TrashpotReport>>(
                          stream: _pending,
                          builder: (context, snap) {
                            final count = snap.data?.length;
                            return MenuTile(
                              icon: AppIcons.pending,
                              label: l10n.adminToApprove,
                              subtitle: count == null
                                  ? l10n.adminToApproveSubtitle
                                  : l10n.adminPendingCount(count),
                              bg: AppColors.purpleLight,
                              fg: AppColors.purpleDark,
                              trailing: (count ?? 0) > 0
                                  ? _CountBadge(count: count!)
                                  : null,
                              onTap: () => context.push(AppRoutes.approvazioni),
                            );
                          },
                        ),
                        if (PushService.webSupported) const _PushTile(),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(l10n.adminLists),
                    MenuCard(
                      children: [
                        MenuTile(
                          icon: AppIcons.place,
                          label: l10n.adminAllTrashpots,
                          subtitle: l10n.adminAllTrashpotsSubtitle,
                          bg: AppColors.greenLight,
                          fg: AppColors.greenDark,
                          onTap: () => context.push(AppRoutes.adminTrashpot),
                        ),
                        MenuTile(
                          icon: AppIcons.users,
                          label: l10n.adminUsers,
                          subtitle: session.isSuperadmin
                              ? l10n.adminUsersSubtitleSuper
                              : l10n.adminUsersSubtitleAdmin,
                          bg: AppColors.yellowLight,
                          fg: AppColors.yellowText,
                          onTap: () => context.push(AppRoutes.adminUtenti),
                        ),
                        if (session.isSuperadmin)
                          MenuTile(
                            icon: AppIcons.adminLog,
                            label: l10n.adminLog,
                            subtitle: l10n.adminLogSubtitle,
                            bg: AppColors.purpleLight,
                            fg: AppColors.purpleDark,
                            onTap: () => context.push(AppRoutes.adminRegistro),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(l10n.adminModeration),
                    MenuCard(
                      children: [
                        MenuTile(
                          icon: AppIcons.shield,
                          label: l10n.adminModerationTile,
                          subtitle: l10n.adminModerationTileSubtitle,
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

/// Web: avviso sul dispositivo a ogni nuova segnalazione da approvare. Il
/// browser chiede il permesso solo dopo un tocco, per questo si attiva qui.
class _PushTile extends StatefulWidget {
  const _PushTile();

  @override
  State<_PushTile> createState() => _PushTileState();
}

class _PushTileState extends State<_PushTile> {
  PushStatus? _status;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    PushService.instance.status().then((s) {
      if (mounted) setState(() => _status = s);
    });
  }

  Future<void> _enable() async {
    final session = AppSessionScope.of(context);
    final uid = session.currentUserId;
    if (uid == null || _busy) return;
    setState(() => _busy = true);
    final status = await PushService.instance.enable(uid);
    if (!mounted) return;
    setState(() {
      _status = status;
      _busy = false;
    });
    switch (status) {
      case PushStatus.on:
        session.publishInfo(L10n.current.adminPushOn);
      case PushStatus.blocked:
        session.publishInfo(L10n.current.adminPushBlocked);
      case PushStatus.off || PushStatus.unsupported:
        session.publishInfo(L10n.current.adminPushUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final on = status == PushStatus.on;
    final l10n = context.l10n;
    return MenuTile(
      icon: on ? AppIcons.notifications : AppIcons.notificationsOff,
      label: l10n.adminPushTile,
      subtitle: switch (status) {
        null => l10n.adminPushChecking,
        PushStatus.on => l10n.adminPushTileOn,
        PushStatus.blocked => l10n.adminPushTileBlocked,
        PushStatus.off => l10n.adminPushTileOff,
        PushStatus.unsupported => l10n.adminPushTileUnsupported,
      },
      bg: on ? AppColors.greenLight : AppColors.yellowLight,
      fg: on ? AppColors.greenDark : AppColors.yellowText,
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : on
          ? const Icon(AppIcons.approve, color: AppColors.greenBrand)
          : null,
      onTap: on || status == null ? null : _enable,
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
