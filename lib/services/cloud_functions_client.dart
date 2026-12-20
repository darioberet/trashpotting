import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

import '../l10n/l10n.dart';

/// Errore restituito da una Cloud Function (es. permesso negato). Il
/// messaggio è quello scritto in functions/index.js, già in italiano.
class CloudFunctionException implements Exception {
  const CloudFunctionException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Chiama le Cloud Functions "callable" (functions/index.js) via HTTPS con
/// il token dell'utente, come fa l'SDK di Firebase. Niente plugin
/// cloud_functions: sul web falliva con "Int64 accessor not supported by
/// dart2js" prima ancora di inviare la richiesta.
class CloudFunctionsClient {
  CloudFunctionsClient({FirebaseAuth? auth, http.Client? httpClient})
    : _authOverride = auth,
      _http = httpClient ?? http.Client();

  /// Stessa regione delle funzioni (setGlobalOptions in functions/index.js).
  static const region = 'europe-west1';

  final FirebaseAuth? _authOverride;
  final http.Client _http;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Invia [data] alla funzione [name] e restituisce il suo `result`.
  /// Con [requireAuth] false si può chiamare anche senza login (es. reset
  /// della password); il token si manda comunque se c'è.
  Future<Object?> call(
    String name,
    Map<String, Object?> data, {
    bool requireAuth = true,
  }) async {
    final user = _auth.currentUser;
    if (user == null && requireAuth) {
      throw StateError('Devi effettuare il login.');
    }
    final token = await user?.getIdToken();
    final project = Firebase.app().options.projectId;

    final res = await _http.post(
      Uri.parse('https://$region-$project.cloudfunctions.net/$name'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'data': data}),
    );

    Object? body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      body = null;
    }
    final json = body is Map ? body : const {};
    if (res.statusCode != 200 || json.containsKey('error')) {
      final error = json['error'] is Map ? json['error'] as Map : const {};
      throw CloudFunctionException(
        error['status'] as String? ?? 'HTTP ${res.statusCode}',
        error['message'] as String? ?? L10n.current.authErrOperationFailed,
      );
    }
    return json['result'];
  }
}
