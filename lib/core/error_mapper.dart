import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../repositories/report_repository.dart';
import '../services/cloud_functions_client.dart';
import '../services/image_processing_service.dart';

String mapAppError(Object error, {String? fallback}) {
  final t = L10n.current;
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return t.authErrWrongCredentials;
      case 'wrong-password':
        return t.authErrWrongPassword;
      case 'email-already-in-use':
        return t.authErrEmailInUse;
      case 'invalid-email':
        return t.authErrInvalidEmail;
      case 'weak-password':
        return t.authErrWeakPassword;
      case 'user-disabled':
        return t.authErrUserDisabled;
      case 'operation-not-allowed':
        return t.authErrOperationNotAllowed;
      case 'network-request-failed':
        return t.authErrNetwork;
      case 'too-many-requests':
        return t.authErrTooManyRequests;
      default:
        return t.authErrAuthGeneric;
    }
  }

  if (error is FirebaseException) {
    if (error.plugin == 'firebase_storage') {
      switch (error.code) {
        case 'object-not-found':
          return t.authErrStorageNotFound;
        case 'unauthenticated':
          return t.authErrStorageUnauthenticated;
        case 'unauthorized':
        case 'permission-denied':
          return t.authErrStoragePermission;
        case 'retry-limit-exceeded':
          return t.authErrStorageRetry;
        default:
          return t.authErrStorageGeneric;
      }
    }

    switch (error.code) {
      case 'permission-denied':
        return t.authErrPermissionDenied;
      case 'unavailable':
        return t.authErrUnavailable;
      case 'failed-precondition':
        return t.authErrFailedPrecondition;
      default:
        return t.authErrFirebaseGeneric;
    }
  }

  // Errori di validazione lanciati dai servizi (es. nota troppo corta): il
  // messaggio è già scritto per l'utente.
  // Messaggi scritti in functions/index.js, già in italiano.
  if (error is CloudFunctionException) return error.message;

  if (error is ArgumentError && error.message is String) {
    return error.message as String;
  }

  if (error is ImageProcessingException ||
      error is ReportQuotaExceededException) {
    return error.toString();
  }

  if (error is TimeoutException) {
    return t.authErrTimeout(fallback ?? t.authErrGeneric);
  }

  if (kDebugMode) {
    debugPrint('mapAppError: $error');
  }
  return fallback ?? t.authErrGeneric;
}
