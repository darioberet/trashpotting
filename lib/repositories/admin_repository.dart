import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/report_filter.dart';
import '../models/trashpot_report.dart';

/// Righe per pagina negli elenchi del pannello admin.
const adminPageSize = 20;

/// Filtri dell'elenco "Tutti i trashpot".
enum AdminReportFilter {
  tutte('Tutte'),
  inApprovazione('In approvazione'),
  daPulire('Da pulire'),
  inCorso('In corso'),
  evento('Evento'),
  pulite('Pulite'),
  sparite('Sparite');

  const AdminReportFilter(this.label);

  final String label;
}

/// Una pagina di un elenco: [cursor] va passato alla richiesta successiva.
class AdminPage<T> {
  const AdminPage({required this.items, required this.cursor});

  final List<T> items;
  final Object? cursor;

  /// Pagina piena: probabilmente ce ne sono altre.
  bool get hasMore => cursor != null;
}

/// Utente nell'elenco admin: profilo pubblico più i dati di Firebase Auth
/// (email, verifica, ultimo accesso) letti dalla Cloud Function.
class AdminUser {
  const AdminUser({
    required this.uid,
    required this.username,
    this.email,
    this.emailVerified = false,
    this.createdAt,
    this.lastSignInAt,
    this.blocked = false,
    this.admin = false,
    this.points = 0,
    this.reports = 0,
  });

  final String uid;
  final String username;
  final String? email;
  final bool emailVerified;
  final DateTime? createdAt;
  final DateTime? lastSignInAt;
  final bool blocked;
  final bool admin;
  final int points;
  final int reports;
}

abstract class AdminRepository {
  /// Segnalazioni dalla più recente, [adminPageSize] alla volta.
  Future<AdminPage<TrashpotReport>> fetchReports({
    required AdminReportFilter filter,
    Object? cursor,
  });

  /// Utenti dal più recente iscritto, [adminPageSize] alla volta.
  Future<AdminPage<AdminUser>> fetchUsers({Object? cursor});
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestoreOverride = firestore,
       _functionsOverride = functions;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseFunctions? _functionsOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;
  // Stessa regione delle Cloud Functions (functions/index.js).
  FirebaseFunctions get _functions =>
      _functionsOverride ??
      FirebaseFunctions.instanceFor(region: 'europe-west1');

  @override
  Future<AdminPage<TrashpotReport>> fetchReports({
    required AdminReportFilter filter,
    Object? cursor,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection('reports');
    query = switch (filter) {
      AdminReportFilter.tutte => query,
      AdminReportFilter.inApprovazione => query.where(
        'approval',
        isEqualTo: 'pending',
      ),
      AdminReportFilter.daPulire => _byGroup(query, ReportStatusGroup.daPulire),
      AdminReportFilter.inCorso => _byGroup(query, ReportStatusGroup.inCorso),
      AdminReportFilter.evento => _byGroup(query, ReportStatusGroup.evento),
      AdminReportFilter.pulite => _byGroup(query, ReportStatusGroup.pulite),
      AdminReportFilter.sparite => query.where('status', isEqualTo: 'sparita'),
    };
    query = query.orderBy('createdAt', descending: true).limit(adminPageSize);
    if (cursor is DocumentSnapshot) query = query.startAfterDocument(cursor);

    final snap = await query.get();
    final items = <TrashpotReport>[];
    for (final doc in snap.docs) {
      try {
        items.add(TrashpotReport.fromDoc(doc));
      } catch (_) {
        // Documento senza coordinate: non mostrabile, si salta.
      }
    }
    return AdminPage(
      items: items,
      cursor: snap.docs.length == adminPageSize ? snap.docs.last : null,
    );
  }

  static Query<Map<String, dynamic>> _byGroup(
    Query<Map<String, dynamic>> query,
    ReportStatusGroup group,
  ) => query.where('status', whereIn: group.firestoreStatuses);

  @override
  Future<AdminPage<AdminUser>> fetchUsers({Object? cursor}) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .limit(adminPageSize);
    if (cursor is DocumentSnapshot) query = query.startAfterDocument(cursor);
    final snap = await query.get();
    final uids = [for (final d in snap.docs) d.id];

    // Email & co. dal server; punti e numero di segnalazioni da Firestore.
    final (details, points, reports) = await (
      _userDetails(uids),
      Future.wait([
        for (final uid in uids)
          _firestore.collection('leaderboard').doc(uid).get(),
      ]),
      Future.wait([
        for (final uid in uids)
          _firestore
              .collection('reports')
              .where('uid', isEqualTo: uid)
              .count()
              .get(),
      ]),
    ).wait;

    final users = <AdminUser>[];
    for (final (i, doc) in snap.docs.indexed) {
      final data = doc.data();
      final auth = details[doc.id];
      final created = data['createdAt'];
      final name = (data['username'] as String?)?.trim();
      users.add(
        AdminUser(
          uid: doc.id,
          username: name == null || name.isEmpty ? 'Utente' : name,
          email: auth?['email'] as String?,
          emailVerified: auth?['emailVerified'] == true,
          lastSignInAt: _parseDate(auth?['lastSignInAt']),
          admin: auth?['admin'] == true,
          createdAt: created is Timestamp ? created.toDate() : null,
          blocked: data['blocked'] == true,
          points: (points[i].data()?['points'] as num?)?.toInt() ?? 0,
          reports: reports[i].count ?? 0,
        ),
      );
    }
    return AdminPage(
      items: users,
      cursor: snap.docs.length == adminPageSize ? snap.docs.last : null,
    );
  }

  Future<Map<String, Map<String, dynamic>>> _userDetails(
    List<String> uids,
  ) async {
    if (uids.isEmpty) return const {};
    final res = await _functions
        .httpsCallable('adminUserDetails')
        .call<Object?>({'uids': uids});
    final list = (res.data as Map?)?['users'] as List? ?? const [];
    return {
      for (final u in list.whereType<Map>())
        u['uid'] as String: Map<String, dynamic>.from(u),
    };
  }

  // La Cloud Function manda le date in formato ISO.
  static DateTime? _parseDate(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}
