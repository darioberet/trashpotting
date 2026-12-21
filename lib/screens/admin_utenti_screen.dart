import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../repositories/admin_repository.dart';
import '../repositories/moderation_repository.dart';
import '../repositories/user_profile_repository.dart';
import '../state/app_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/moderation_actions.dart';
import '../widgets/paged_list.dart';
import '../widgets/tab_header.dart';
import '../widgets/user_avatar.dart';

/// Admin: utenti dal più recente iscritto, 20 alla volta, con punti,
/// segnalazioni e blocco/sblocco. Il superadmin vede anche email e ultimo
/// accesso e può nominare o revocare gli admin.
class AdminUtentiScreen extends StatelessWidget {
  AdminUtentiScreen({
    super.key,
    AdminRepository? repository,
    ModerationRepository? moderationRepository,
    UserProfileRepository? profileRepository,
  }) : _repository = repository ?? FirestoreAdminRepository(),
       _moderation = moderationRepository ?? ModerationRepository(),
       _profiles = profileRepository ?? UserProfileRepository();

  final AdminRepository _repository;
  final ModerationRepository _moderation;
  final UserProfileRepository _profiles;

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
              BackHeader(title: context.l10n.adminUsers),
              Expanded(
                child: PagedList<AdminUser>(
                  fetch: (cursor) => _repository.fetchUsers(cursor: cursor),
                  emptyIcon: AppIcons.users,
                  emptyTitle: context.l10n.adminNoUsers,
                  emptyMessage: context.l10n.adminNoUsersMessage,
                  itemBuilder: (context, user) => _UserCard(
                    user: user,
                    moderation: _moderation,
                    profiles: _profiles,
                  ),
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
  const _UserCard({
    required this.user,
    required this.moderation,
    required this.profiles,
  });

  final AdminUser user;
  final ModerationRepository moderation;
  final UserProfileRepository profiles;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  // Aggiornati qui dopo blocco/sblocco e cambi di ruolo: l'elenco non si
  // ricarica.
  late bool _blocked = widget.user.blocked;
  late UserRole _role = widget.user.role;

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
        success: context.l10n.adminUserUnblocked(u.username),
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

  Future<void> _toggleAdmin() async {
    final u = widget.user;
    final l10n = context.l10n;
    final superUid = AppSessionScope.of(context).currentUserId;
    if (superUid == null) return;
    final grant = !_role.isAdmin;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          grant
              ? l10n.adminMakeAdminTitle(u.username)
              : l10n.adminRevokeAdminTitle(u.username),
        ),
        content: Text(
          grant ? l10n.adminMakeAdminMessage : l10n.adminRevokeAdminMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(grant ? l10n.adminMakeAdmin : l10n.adminRevokeAdmin),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final done = await runModerationAction(
      context,
      () => widget.profiles.setAdmin(
        uid: u.uid,
        admin: grant,
        superadminUid: superUid,
      ),
      success: grant
          ? l10n.adminRoleGranted(u.username)
          : l10n.adminRoleRevoked(u.username),
    );
    if (done && mounted) {
      setState(() => _role = grant ? UserRole.admin : UserRole.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final l10n = context.l10n;
    final session = AppSessionScope.of(context);
    final isSelf = u.uid == session.currentUserId;
    // Il superadmin gestisce i ruoli (non il proprio né di altri superadmin).
    final canChangeRole =
        session.isSuperadmin && !isSelf && _role != UserRole.superadmin;
    // Gli admin si bloccano solo dopo aver revocato il ruolo.
    final canBlock = !isSelf && !_role.isAdmin;
    final lines = [
      if (u.createdAt != null) l10n.adminUserJoined(_date(u.createdAt!)),
      if (u.lastSignInAt != null)
        l10n.adminUserLastSignIn(_date(u.lastSignInAt!)),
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
                      text: l10n.profilePointsShort(u.points),
                      bg: AppColors.yellowLight,
                      fg: AppColors.yellowText,
                    ),
                    _Tag(
                      text: l10n.profileLbReports(u.reports),
                      bg: AppColors.greenLight,
                      fg: AppColors.greenDark,
                    ),
                    if (_role.isAdmin)
                      _Tag(
                        text: _role == UserRole.superadmin
                            ? l10n.adminSuperadminTag
                            : l10n.profileAdminBadge,
                        bg: AppColors.purpleLight,
                        fg: AppColors.purpleDark,
                      ),
                    if (!u.emailVerified)
                      _Tag(
                        text: l10n.adminEmailToVerify,
                        bg: AppColors.amberLight,
                        fg: AppColors.amberText,
                      ),
                    if (_blocked)
                      _Tag(
                        text: l10n.adminBlocked,
                        bg: AppColors.redLight,
                        fg: AppColors.redText,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (canChangeRole)
            IconButton(
              tooltip: _role.isAdmin
                  ? l10n.adminRevokeAdmin
                  : l10n.adminMakeAdmin,
              onPressed: _toggleAdmin,
              icon: Icon(
                _role.isAdmin ? AppIcons.adminRevoke : AppIcons.adminGrant,
                size: 20,
                color: AppColors.purpleDark,
              ),
            ),
          if (canBlock)
            IconButton(
              tooltip: _blocked ? l10n.adminUnblock : l10n.adminBlock,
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
