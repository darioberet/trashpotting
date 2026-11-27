import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../repositories/admin_repository.dart';
import '../repositories/moderation_repository.dart';
import '../state/app_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/moderation_actions.dart';
import '../widgets/paged_list.dart';
import '../widgets/tab_header.dart';
import '../widgets/user_avatar.dart';

/// Admin: utenti dal più recente iscritto, 20 alla volta, con email, punti,
/// segnalazioni e blocco/sblocco.
class AdminUtentiScreen extends StatelessWidget {
  AdminUtentiScreen({
    super.key,
    AdminRepository? repository,
    ModerationRepository? moderationRepository,
  }) : _repository = repository ?? FirestoreAdminRepository(),
       _moderation = moderationRepository ?? ModerationRepository();

  final AdminRepository _repository;
  final ModerationRepository _moderation;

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
              const BackHeader(title: 'Utenti'),
              Expanded(
                child: PagedList<AdminUser>(
                  fetch: (cursor) => _repository.fetchUsers(cursor: cursor),
                  emptyIcon: AppIcons.users,
                  emptyTitle: 'Nessun utente',
                  emptyMessage: 'Gli iscritti compaiono qui.',
                  itemBuilder: (context, user) =>
                      _UserCard(user: user, moderation: _moderation),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatefulWidget {
  const _UserCard({required this.user, required this.moderation});

  final AdminUser user;
  final ModerationRepository moderation;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  // Aggiornato qui dopo blocco/sblocco: l'elenco non si ricarica.
  late bool _blocked = widget.user.blocked;

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _toggleBlock() async {
    final u = widget.user;
    if (_blocked) {
      final adminUid = AppSessionScope.of(context).currentUserId;
      if (adminUid == null) return;
      final ok = await runModerationAction(
        context,
        () => widget.moderation.setBlocked(
          uid: u.uid,
          blocked: false,
          adminUid: adminUid,
        ),
        success: '${u.username} sbloccato.',
      );
      if (ok && mounted) setState(() => _blocked = false);
    } else {
      final ok = await confirmBlockUser(
        context,
        moderation: widget.moderation,
        uid: u.uid,
      );
      if (ok && mounted) setState(() => _blocked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final lines = [
      if (u.createdAt != null) 'Iscritto il ${_date(u.createdAt!)}',
      if (u.lastSignInAt != null) 'ultimo accesso ${_date(u.lastSignInAt!)}',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.mintBorder, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(name: u.username, seed: u.uid, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  u.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (u.email != null)
                  Text(
                    u.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (lines.isNotEmpty)
                  Text(
                    lines,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textDisabled,
                    ),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Tag(
                      text: '${u.points} pt',
                      bg: AppColors.yellowLight,
                      fg: AppColors.yellowText,
                    ),
                    _Tag(
                      text: u.reports == 1
                          ? '1 segnalazione'
                          : '${u.reports} segnalazioni',
                      bg: AppColors.greenLight,
                      fg: AppColors.greenDark,
                    ),
                    if (u.admin)
                      const _Tag(
                        text: 'Admin',
                        bg: AppColors.purpleLight,
                        fg: AppColors.purpleDark,
                      ),
                    if (!u.emailVerified)
                      const _Tag(
                        text: 'Email da verificare',
                        bg: AppColors.amberLight,
                        fg: AppColors.amberText,
                      ),
                    if (_blocked)
                      const _Tag(
                        text: 'Bloccato',
                        bg: AppColors.redLight,
                        fg: AppColors.redText,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!u.admin)
            IconButton(
              tooltip: _blocked ? 'Sblocca' : 'Blocca',
              onPressed: _toggleBlock,
              icon: Icon(
                _blocked ? AppIcons.restore : AppIcons.block,
                size: 20,
                color: _blocked ? AppColors.greenBrand : AppColors.redText,
              ),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}
