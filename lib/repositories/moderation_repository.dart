import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/trashpot_report.dart';
import '../services/cloud_functions_client.dart';

/// Motivi proposti quando un utente segnala un contenuto (nella lingua
/// dell'app: il testo scelto viene salvato così com'è nel flag).
List<String> get flagReasons => [
  L10n.current.adminFlagReasonInappropriate,
  L10n.current.adminFlagReasonSpam,
  L10n.current.adminReasonRecognizable,
  L10n.current.adminFlagReasonPersonalData,
  L10n.current.adminFlagReasonOther,
];

/// Contenuto segnalato da un utente (`flags/{reportId}_{uid}`).
class ContentFlag {
  const ContentFlag({
    required this.id,
    required this.reportId,
    required this.reporterUid,
    required this.reason,
    this.reportAuthorUid,
    this.createdAt,
  });

  final String id;
  final String reportId;
  final String reporterUid;
  final String? reportAuthorUid;
  final String reason;
  final DateTime? createdAt;

  factory ContentFlag.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final created = data['createdAt'];
    return ContentFlag(
      id: doc.id,
      reportId: data['reportId'] as String? ?? '',
      reporterUid: data['reporterUid'] as String? ?? '',
      reportAuthorUid: data['reportAuthorUid'] as String?,
      reason: data['reason'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}

class BlockedUser {
  const BlockedUser({required this.uid, this.username, this.blockedAt});

  final String uid;
  final String? username;
  final DateTime? blockedAt;
}

/// Azioni di moderazione. Le operazioni "admin" sono consentite dalle regole
/// Firestore/Storage solo a chi ha la custom claim `admin`.
class ModerationRepository {
  ModerationRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    CloudFunctionsClient? functions,
  }) : _firestoreOverride = firestore,
       _storageOverride = storage,
       _functionsOverride = functions;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;
  final CloudFunctionsClient? _functionsOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;
  CloudFunctionsClient get _functions =>
      _functionsOverride ?? CloudFunctionsClient();

  // ── Utenti ────────────────────────────────────────────────────────────────

  String _flagId(String reportId, String uid) => '${reportId}_$uid';

  Future<bool> hasFlagged({
    required String reportId,
    required String uid,
  }) async {
    final doc = await _firestore
        .collection('flags')
        .doc(_flagId(reportId, uid))
        .get();
    return doc.exists;
  }

  Future<void> flagReport({
    required TrashpotReport report,
    required String reporterUid,
    required String reason,
  }) {
    return _firestore
        .collection('flags')
        .doc(_flagId(report.id, reporterUid))
        .set({
          'reportId': report.id,
          'reporterUid': reporterUid,
          'reportAuthorUid': report.reporterUid,
          'reason': reason,
          'status': 'open',
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // ── Admin ─────────────────────────────────────────────────────────────────

  /// Nuove segnalazioni in attesa di approvazione, le più vecchie prima.
  Stream<List<TrashpotReport>> watchPendingReports() {
    return _firestore
        .collection('reports')
        .where('approval', isEqualTo: 'pending')
        .orderBy('createdAt')
        .limit(100)
        .snapshots()
        .map(_parseReports);
  }

  /// Approva o rifiuta una segnalazione in attesa (Cloud Function
  /// `reviewReport`: sposta la foto, assegna il punto, avvisa l'autore).
  Future<void> reviewReport({
    required String reportId,
    required bool approve,
    String? reason,
  }) async {
    await _functions.call('reviewReport', {
      'reportId': reportId,
      'approve': approve,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }

  static List<TrashpotReport> _parseReports(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) => snap.docs
      .map((doc) {
        try {
          return TrashpotReport.fromDoc(doc);
        } catch (_) {
          return null;
        }
      })
      .whereType<TrashpotReport>()
      .toList();

  Stream<List<ContentFlag>> watchOpenFlags() {
    return _firestore
        .collection('flags')
        .where('status', isEqualTo: 'open')
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs.map(ContentFlag.fromDoc).toList());
  }

  /// Archivia il report in `removedReports` (traccia di cosa è stato tolto,
  /// da chi e perché), lo elimina, chiude le relative segnalazioni e cancella
  /// le foto da Storage.
  Future<void> removeReport({
    required String reportId,
    required String adminUid,
    String? reason,
  }) async {
    final ref = _firestore.collection('reports').doc(reportId);
    final snap = await ref.get();
    if (!snap.exists) return;
    final data = snap.data() ?? const <String, dynamic>{};

    final batch = _firestore.batch()
      ..set(_firestore.collection('removedReports').doc(reportId), {
        ...data,
        'removedBy': adminUid,
        'removedAt': FieldValue.serverTimestamp(),
        'removalReason': ?reason,
      })
      ..delete(ref);
    await _resolveFlags(reportId, status: 'removed', batch: batch);
    await batch.commit();

    for (final key in ['photoUrl', 'cleanupPhotoUrl', 'photoPath']) {
      final value = data[key];
      if (value is! String || value.isEmpty) continue;
      try {
        // photoPath (foto in attesa) è un percorso, le altre sono link.
        final ref = key == 'photoPath'
            ? _storage.ref(value)
            : _storage.refFromURL(value);
        await ref.delete();
      } catch (e) {
        // La foto può essere già stata rimossa: il report è comunque tolto.
        debugPrint('Eliminazione foto $key non riuscita: $e');
      }
    }
  }

  /// Chiude le segnalazioni di un report ritenuto a posto.
  Future<void> dismissFlags(String reportId) async {
    final batch = _firestore.batch();
    await _resolveFlags(reportId, status: 'dismissed', batch: batch);
    await batch.commit();
  }

  Future<void> _resolveFlags(
    String reportId, {
    required String status,
    required WriteBatch batch,
  }) async {
    final flags = await _firestore
        .collection('flags')
        .where('reportId', isEqualTo: reportId)
        .where('status', isEqualTo: 'open')
        .get();
    for (final doc in flags.docs) {
      batch.update(doc.reference, {'status': status});
    }
  }

  /// Segnalazioni che la community ha indicato come "non c'è più".
  Stream<List<TrashpotReport>> watchGoneReports() {
    return _firestore
        .collection('reports')
        .where('status', isEqualTo: 'sparita')
        .limit(200)
        .snapshots()
        .map(_parseReports);
  }

  /// Rimette sulla mappa una segnalazione "sparita" per errore. I voti già
  /// espressi restano: chi aveva votato non può votare di nuovo.
  /// [adminUid] firma l'azione per il registro (obbligatorio per le regole).
  Future<void> restoreReport(
    TrashpotReport report, {
    required String adminUid,
  }) {
    return _firestore.collection('reports').doc(report.id).update({
      'status': report.confirmations > 0 ? 'aperta' : 'segnalata',
      'goneVotes': 0,
      'restoredBy': adminUid,
    });
  }

  Future<void> setBlocked({
    required String uid,
    required bool blocked,
    required String adminUid,
  }) {
    return _firestore.collection('users').doc(uid).update({
      'blocked': blocked,
      'blockedAt': blocked ? FieldValue.serverTimestamp() : null,
      // Anche sbloccando: le regole lo esigono, serve al registro azioni.
      'blockedBy': adminUid,
    });
  }

  Stream<List<BlockedUser>> watchBlockedUsers() {
    return _firestore
        .collection('users')
        .where('blocked', isEqualTo: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final data = doc.data();
            final at = data['blockedAt'];
            return BlockedUser(
              uid: doc.id,
              username: data['username'] as String?,
              blockedAt: at is Timestamp ? at.toDate() : null,
            );
          }).toList(),
        );
  }
}
