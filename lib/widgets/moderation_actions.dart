import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/trashpot_report.dart';
import '../repositories/moderation_repository.dart';
import '../state/app_session.dart';

/// Esegue un'azione di moderazione mostrando l'esito nello snackbar comune.
Future<bool> runModerationAction(
  BuildContext context,
  Future<void> Function() action, {
  required String success,
}) async {
  final session = AppSessionScope.of(context);
  try {
    await action();
    session.publishInfo(success);
    return true;
  } catch (e) {
    session.publishError(e, fallback: L10n.current.profileOperationFailed);
    return false;
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final cs = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Admin: rimuove una segnalazione (archiviata in `removedReports`, foto
/// cancellate). Restituisce true se rimossa.
Future<bool> confirmRemoveReport(
  BuildContext context, {
  required ModerationRepository moderation,
  required String reportId,
}) async {
  final adminUid = AppSessionScope.of(context).currentUserId;
  if (adminUid == null) return false;
  final ok = await _confirm(
    context,
    title: context.l10n.adminRemoveReportTitle,
    message: context.l10n.adminRemoveReportMessage,
    action: context.l10n.adminRemove,
  );
  if (!ok || !context.mounted) return false;
  return runModerationAction(
    context,
    () => moderation.removeReport(reportId: reportId, adminUid: adminUid),
    success: context.l10n.adminReportRemoved,
  );
}

/// Admin: blocca un utente (non potrà più pubblicare né partecipare).
Future<bool> confirmBlockUser(
  BuildContext context, {
  required ModerationRepository moderation,
  required String uid,
}) async {
  final session = AppSessionScope.of(context);
  final adminUid = session.currentUserId;
  if (adminUid == null) return false;
  if (uid == adminUid) {
    session.publishInfo(context.l10n.adminCantBlockSelf);
    return false;
  }
  final ok = await _confirm(
    context,
    title: context.l10n.adminBlockAuthorTitle,
    message: context.l10n.adminBlockAuthorMessage,
    action: context.l10n.adminBlock,
  );
  if (!ok || !context.mounted) return false;
  return runModerationAction(
    context,
    () => moderation.setBlocked(uid: uid, blocked: true, adminUid: adminUid),
    success: context.l10n.adminUserBlocked,
  );
}

/// Utente: segnala un contenuto inappropriato ai moderatori.
Future<void> showFlagReportDialog(
  BuildContext context, {
  required ModerationRepository moderation,
  required TrashpotReport report,
}) async {
  final session = AppSessionScope.of(context);
  final uid = session.currentUserId;
  if (uid == null) return;

  try {
    if (await moderation.hasFlagged(reportId: report.id, uid: uid)) {
      session.publishInfo(L10n.current.adminAlreadyFlagged);
      return;
    }
  } catch (_) {
    // Verifica non riuscita: si prova comunque, le regole evitano doppioni.
  }
  if (!context.mounted) return;

  final reason = await showDialog<String>(
    context: context,
    builder: (ctx) => const _FlagDialog(),
  );
  if (reason == null || !context.mounted) return;
  await runModerationAction(
    context,
    () =>
        moderation.flagReport(report: report, reporterUid: uid, reason: reason),
    success: context.l10n.adminFlagSent,
  );
}

class _FlagDialog extends StatefulWidget {
  const _FlagDialog();

  @override
  State<_FlagDialog> createState() => _FlagDialogState();
}

class _FlagDialogState extends State<_FlagDialog> {
  String _reason = flagReasons.first;
  final _details = TextEditingController();

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.adminFlagTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioGroup<String>(
            groupValue: _reason,
            onChanged: (v) => setState(() => _reason = v ?? _reason),
            child: Column(
              children: [
                for (final r in flagReasons)
                  RadioListTile<String>(
                    value: r,
                    title: Text(r),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              ],
            ),
          ),
          TextField(
            controller: _details,
            maxLength: 200,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: context.l10n.adminFlagDetails,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final details = _details.text.trim();
            Navigator.of(
              context,
            ).pop(details.isEmpty ? _reason : '$_reason: $details');
          },
          child: Text(context.l10n.adminSend),
        ),
      ],
    );
  }
}

/// Motivi proposti quando l'admin rifiuta una nuova segnalazione: arrivano
/// all'autore nella notifica (nella lingua dell'app dell'admin).
List<String> get rejectReasons => [
  L10n.current.adminRejectReasonNoTrash,
  L10n.current.adminRejectReasonUnsuitable,
  L10n.current.adminReasonRecognizable,
  L10n.current.adminRejectReasonDuplicate,
];

/// Admin: approva una segnalazione in attesa. Restituisce true se riuscita.
Future<bool> approveReport(
  BuildContext context, {
  required ModerationRepository moderation,
  required String reportId,
}) {
  return runModerationAction(
    context,
    () => moderation.reviewReport(reportId: reportId, approve: true),
    success: context.l10n.adminReportApproved,
  );
}

/// Admin: rifiuta una segnalazione in attesa scegliendo il motivo. La
/// segnalazione e la foto vengono eliminate, l'autore riceve una notifica.
Future<bool> confirmRejectReport(
  BuildContext context, {
  required ModerationRepository moderation,
  required String reportId,
}) async {
  final reason = await showDialog<String>(
    context: context,
    builder: (ctx) => const _RejectDialog(),
  );
  if (reason == null || !context.mounted) return false;
  return runModerationAction(
    context,
    () => moderation.reviewReport(
      reportId: reportId,
      approve: false,
      reason: reason,
    ),
    success: context.l10n.adminReportRejected,
  );
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  String _reason = rejectReasons.first;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(context.l10n.adminRejectTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.adminRejectMessage),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: _reason,
            onChanged: (v) => setState(() => _reason = v ?? _reason),
            child: Column(
              children: [
                for (final r in rejectReasons)
                  RadioListTile<String>(
                    value: r,
                    title: Text(r),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: () => Navigator.of(context).pop(_reason),
          child: Text(context.l10n.adminReject),
        ),
      ],
    );
  }
}
