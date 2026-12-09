import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/time_format.dart';
import '../l10n/l10n.dart';
import '../models/trashpot_report.dart';
import '../repositories/moderation_repository.dart';
import '../repositories/user_profile_repository.dart';
import '../routes.dart';
import '../services/photo_upload_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/app_button.dart';
import '../widgets/moderation_actions.dart';
import '../widgets/state_message.dart';
import '../widgets/tab_header.dart';

/// Coda delle nuove segnalazioni in attesa di approvazione, le più vecchie
/// in cima: foto, dettagli e i pulsanti Rifiuta/Approva.
class ApprovazioniScreen extends StatefulWidget {
  ApprovazioniScreen({
    super.key,
    ModerationRepository? moderationRepository,
    PhotoUploadService? photoUploadService,
  }) : _moderation = moderationRepository ?? ModerationRepository(),
       _photos = photoUploadService ?? PhotoUploadService();

  final ModerationRepository _moderation;
  final PhotoUploadService _photos;

  @override
  State<ApprovazioniScreen> createState() => _ApprovazioniScreenState();
}

class _ApprovazioniScreenState extends State<ApprovazioniScreen> {
  late Stream<List<TrashpotReport>> _pending = widget._moderation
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
              BackHeader(title: context.l10n.adminToApprove),
              Expanded(
                child: StreamBuilder<List<TrashpotReport>>(
                  stream: _pending,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return StateMessage(
                        icon: AppIcons.offline,
                        title: context.l10n.adminQueueUnavailable,
                        message: context.l10n.profileCheckConnection,
                        actionLabel: context.l10n.commonRetry,
                        actionIcon: AppIcons.refresh,
                        onAction: () => setState(
                          () => _pending = widget._moderation
                              .watchPendingReports(),
                        ),
                      );
                    }
                    final reports = snap.data;
                    if (reports == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (reports.isEmpty) {
                      return StateMessage(
                        icon: AppIcons.shieldOk,
                        title: context.l10n.adminNothingToApprove,
                        message: context.l10n.adminNothingToApproveMessage,
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: reports.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, i) => _PendingCard(
                        key: ValueKey(reports[i].id),
                        report: reports[i],
                        moderation: widget._moderation,
                        photos: widget._photos,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingCard extends StatefulWidget {
  const _PendingCard({
    super.key,
    required this.report,
    required this.moderation,
    required this.photos,
  });

  final TrashpotReport report;
  final ModerationRepository moderation;
  final PhotoUploadService photos;

  @override
  State<_PendingCard> createState() => _PendingCardState();
}

class _PendingCardState extends State<_PendingCard> {
  late final Future<String?> _photoUrl = _loadPhoto();
  late final Future<String?> _author = _loadAuthor();
  bool _busy = false;

  Future<String?> _loadPhoto() async {
    final path = widget.report.pendingPhotoPath;
    if (path == null) return null;
    try {
      return await widget.photos.pendingPhotoUrl(path);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _loadAuthor() async {
    final uid = widget.report.reporterUid;
    if (uid == null) return L10n.current.adminDeletedAccount;
    try {
      return (await UserProfileRepository().fetchProfile(uid))?.label;
    } catch (_) {
      return null;
    }
  }

  Future<void> _run(Future<bool> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      // Riuscita: la card sparisce dalla coda da sola.
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final created = r.createdAt;
    final meta = [
      if (r.typeLabel != null) wasteTypeLabel(r.typeLabel!),
      if (created != null) relativeTimeLabel(created),
    ].join(' · ');

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: AppColors.mintBorder, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: FutureBuilder<String?>(
              future: _photoUrl,
              builder: (context, snap) {
                final url = snap.data;
                if (url == null) {
                  return ColoredBox(
                    color: AppColors.greyLight,
                    child: snap.connectionState == ConnectionState.done
                        ? const Icon(
                            AppIcons.imageBroken,
                            size: 40,
                            color: AppColors.textDisabled,
                          )
                        : const Center(child: CircularProgressIndicator()),
                  );
                }
                return GestureDetector(
                  onTap: () =>
                      context.push('${AppRoutes.reportDetail}/${r.id}'),
                  child: CachedNetworkImage(imageUrl: url, fit: BoxFit.cover),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  r.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                FutureBuilder<String?>(
                  future: _author,
                  builder: (context, snap) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.l10n.adminAuthor(snap.data ?? '…'),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    AppButton(
                      label: context.l10n.adminReject,
                      icon: AppIcons.reject,
                      variant: AppButtonVariant.secondary,
                      height: 48,
                      expand: false,
                      // Senza _run: mentre si sceglie il motivo "Approva"
                      // non deve girare.
                      onPressed: _busy
                          ? null
                          : () => confirmRejectReport(
                              context,
                              moderation: widget.moderation,
                              reportId: r.id,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: context.l10n.adminApprove,
                        icon: AppIcons.approve,
                        variant: AppButtonVariant.green,
                        height: 48,
                        loading: _busy,
                        onPressed: () => _run(
                          () => approveReport(
                            context,
                            moderation: widget.moderation,
                            reportId: r.id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
