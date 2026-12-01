import 'package:flutter/foundation.dart';

import '../models/report_details.dart';
import '../services/report_service.dart';
import 'notifier_message_mixin.dart';

class SegnalaViewModel extends ChangeNotifier with NotifierMessageMixin {
  /// Esito dell'invio: la segnalazione aspetta l'approvazione di un admin.
  static const submittedMessage =
      'Segnalazione inviata! Sarà visibile a tutti dopo un breve controllo.';

  SegnalaViewModel({required ReportService reportService})
    : _reportService = reportService;

  final ReportService _reportService;

  bool _sending = false;
  String? _photoPath;
  double? _latitude;
  double? _longitude;
  double? _accuracy;
  String? _reportType;
  String? _address;
  ReportSize? _size;
  ReportAccess? _access;
  bool? _parking;

  @override
  String get lastErrorFallback => 'Invio segnalazione non riuscito.';

  bool get sending => _sending;
  String? get photoPath => _photoPath;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  double? get accuracy => _accuracy;
  String? get reportType => _reportType;
  String? get address => _address;
  ReportSize? get size => _size;
  ReportAccess? get access => _access;
  bool? get parking => _parking;

  void setPhotoPath(String? path) {
    _photoPath = path;
    notifyListeners();
  }

  void setLocation({
    required double latitude,
    required double longitude,
    String? address,
    double? accuracy,
  }) {
    _latitude = latitude;
    _longitude = longitude;
    _address = address;
    _accuracy = accuracy;
    notifyListeners();
  }

  void clearPhoto() {
    _photoPath = null;
    notifyListeners();
  }

  void clearLocation() {
    _latitude = null;
    _longitude = null;
    _address = null;
    _accuracy = null;
    notifyListeners();
  }

  void setReportType(String? type) {
    _reportType = type;
    notifyListeners();
  }

  void setSize(ReportSize? size) {
    _size = size;
    notifyListeners();
  }

  void setAccess(ReportAccess? access) {
    _access = access;
    notifyListeners();
  }

  void setParking(bool? parking) {
    _parking = parking;
    notifyListeners();
  }

  void clearDraftExtras() {
    _photoPath = null;
    _latitude = null;
    _longitude = null;
    _accuracy = null;
    _reportType = null;
    _address = null;
    _size = null;
    _access = null;
    _parking = null;
    notifyListeners();
  }

  Future<void> submit({
    required bool firebaseReady,
    required String note,
    String? uid,
    String? username,
  }) async {
    if (_sending) return;

    if (!firebaseReady) {
      setInfo('Backend non disponibile: verifica Firebase e riprova.');
      notifyListeners();
      return;
    }

    _sending = true;
    notifyListeners();

    try {
      await _reportService.submit(
        note: note,
        uid: uid,
        username: username,
        photoPath: _photoPath,
        latitude: _latitude,
        longitude: _longitude,
        type: _reportType,
        address: _address,
        size: _size,
        access: _access,
        parking: _parking,
      );
      setInfo(submittedMessage);
    } catch (e) {
      setError(e);
    } finally {
      _sending = false;
      notifyListeners();
    }
  }
}
