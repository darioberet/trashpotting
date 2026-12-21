import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user_profile.dart';

/// Ruolo in `users/{uid}.role`: lo cambia solo il superadmin (gli admin) o
/// la console Firebase (il superadmin).
enum UserRole {
  user(null),
  admin('admin'),
  superadmin('superadmin');

  const UserRole(this.value);

  final String? value;

  bool get isAdmin => this != user;

  static UserRole fromValue(Object? raw) => switch (raw) {
    'admin' => admin,
    'superadmin' => superadmin,
    _ => user,
  };
}

typedef AccountState = ({String? username, bool blocked, UserRole role});

class UserProfileRepository {
  UserProfileRepository({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore;

  // Risolto al primo uso: AppSession crea il repository anche quando
  // Firebase non è inizializzato (firebaseReady == false).
  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  Future<void> deleteProfile(String uid) {
    return _firestore.collection('users').doc(uid).delete();
  }

  Future<AppUserProfile?> fetchProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUserProfile.fromDoc(doc);
  }

  /// Upsert chiamato a ogni login e alla registrazione: non deve cancellare
  /// dati già salvati. Lo username si scrive solo se noto (un `null` in merge
  /// cancellerebbe quello esistente), `createdAt` solo alla prima creazione.
  ///
  /// `users/{uid}` è leggibile dagli altri utenti (nome in segnalazioni e
  /// classifica), quindi non contiene mai l'email: quella resta in
  /// Firebase Auth.
  ///
  /// [acceptedTermsVersion] registra quale versione di termini e privacy
  /// l'utente ha accettato e quando (prova del consenso, GDPR).
  Future<void> ensureProfile(
    String uid, {
    String? username,
    int? acceptedTermsVersion,
  }) async {
    final ref = _firestore.collection('users').doc(uid);
    final snap = await ref.get();
    final name = username?.trim();
    return ref.set({
      if (name != null && name.isNotEmpty) 'username': name,
      if (acceptedTermsVersion != null) ...{
        'termsVersion': acceptedTermsVersion,
        'termsAcceptedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
      if (!snap.exists) 'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Username, stato di blocco e ruolo dell'account, aggiornati in tempo
  /// reale: un blocco o una revoca devono arrivare senza riavviare l'app.
  Stream<AccountState> watchAccount(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data() ?? const <String, dynamic>{};
      final username = data['username'];
      return (
        username: username is String ? username : null,
        blocked: data['blocked'] == true,
        role: UserRole.fromValue(data['role']),
      );
    });
  }

  /// Nomina o revoca un admin (solo il superadmin, vedi firestore.rules).
  Future<void> setAdmin({
    required String uid,
    required bool admin,
    required String superadminUid,
  }) {
    return _firestore.collection('users').doc(uid).update({
      'role': admin ? UserRole.admin.value : FieldValue.delete(),
      'roleBy': superadminUid,
    });
  }

  Future<void> setUsername(String uid, String username) {
    return _firestore.collection('users').doc(uid).set({
      'username': username,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Legge il flag di onboarding: assente = account preesistente alla
  /// feature, quindi trattato come già onboardato (non forziamo utenti
  /// esistenti nel flusso). Volutamente non è un campo di [AppUserProfile]:
  /// [ensureProfile] fa un upsert cieco ad ogni login, e se il flag fosse
  /// nella mappa verrebbe resettato a ogni accesso.
  Future<bool> hasCompletedOnboarding(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return (doc.data()?['onboardingComplete'] as bool?) ?? true;
  }

  Future<void> setOnboardingComplete(String uid, bool value) {
    return _firestore.collection('users').doc(uid).set({
      'onboardingComplete': value,
    }, SetOptions(merge: true));
  }
}
