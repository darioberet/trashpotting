import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/time_format.dart';
import '../l10n/l10n.dart';
import '../repositories/admin_repository.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/paged_list.dart';
import '../widgets/tab_header.dart';

/// Superadmin: registro delle azioni degli admin (approvazioni, rifiuti,
/// rimozioni, ripristini, blocchi, nomine), dalla più recente. Lo scrive solo
/// il server (Cloud Functions), vedi `adminLog` in functions/index.js.
class AdminRegistroScreen extends StatelessWidget {
  AdminRegistroScreen({super.key, AdminRepository? repository})
    : _repository = repository ?? FirestoreAdminRepository();

  final AdminRepository _repository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              BackHeader(title: l10n.adminLog),
              Expanded(
                child: PagedList<AdminLogEntry>(
                  fetch: (cursor) => _repository.fetchLog(cursor: cursor),
                  emptyIcon: AppIcons.adminLog,
                  emptyTitle: l10n.adminLogEmpty,
                  emptyMessage: l10n.adminLogEmptyMessage,
                  itemBuilder: (context, entry) => _LogCard(entry: entry),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({required this.entry});

  final AdminLogEntry entry;

  static (IconData, Color, Color) _style(AdminAction action) =>
      switch (action) {
        AdminAction.approve || AdminAction.restore || AdminAction.unblock => (
          action == AdminAction.unblock ? AppIcons.restore : AppIcons.check,
          AppColors.greenLight,
          AppColors.greenDark,
        ),
        AdminAction.reject || AdminAction.remove || AdminAction.block => (
          action == AdminAction.block ? AppIcons.block : AppIcons.delete,
          AppColors.redLight,
          AppColors.redText,
        ),
        AdminAction.grantAdmin => (
          AppIcons.adminGrant,
          AppColors.purpleLight,
          AppColors.purpleDark,
        ),
        AdminAction.revokeAdmin => (
          AppIcons.adminRevoke,
          AppColors.purpleLight,
          AppColors.purpleDark,
        ),
        AdminAction.unknown => (
          AppIcons.adminLog,
          AppColors.yellowLight,
          AppColors.yellowText,
        ),
      };

  static String _verb(AppLocalizations l10n, AdminAction action) =>
      switch (action) {
        AdminAction.approve => l10n.adminLogApprove,
        AdminAction.reject => l10n.adminLogReject,
        AdminAction.remove => l10n.adminLogRemove,
        AdminAction.restore => l10n.adminLogRestore,
        AdminAction.block => l10n.adminLogBlock,
        AdminAction.unblock => l10n.adminLogUnblock,
        AdminAction.grantAdmin => l10n.adminLogGrantAdmin,
        AdminAction.revokeAdmin => l10n.adminLogRevokeAdmin,
        AdminAction.unknown => l10n.adminLogUnknown,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, bg, fg) = _style(entry.action);
    final actor = entry.actorName ?? l10n.adminLogSomeone;
    final target = entry.targetLabel ?? '';
    // Rimosse e rifiutate non esistono più: niente link.
    final canOpen =
        entry.isReport &&
        entry.targetId.isNotEmpty &&
        entry.action != AdminAction.remove &&
        entry.action != AdminAction.reject;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: canOpen
            ? () => context.push('${AppRoutes.reportDetail}/${entry.targetId}')
            : null,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: AppColors.mintBorder, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: actor,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: ' ${_verb(l10n, entry.action)} '),
                          TextSpan(
                            text: target,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (entry.reason != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.adminLogReason(entry.reason!),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (entry.at != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        relativeTimeLabel(entry.at!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textDisabled,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (canOpen)
                const Padding(
                  padding: EdgeInsets.only(left: 4, top: 8),
                  child: Icon(
                    AppIcons.chevronRight,
                    size: 18,
                    color: AppColors.textDisabled,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
