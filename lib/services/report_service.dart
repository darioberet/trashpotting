import '../models/report_draft.dart';
import '../repositories/report_repository.dart';
import 'photo_upload_service.dart';

class ReportService {
  ReportService({
    ReportRepository? repository,
    PhotoUploadService? photoUploadService,
  }) : _repository = repository ?? FirestoreReportRepository(),
       _photoUploadService = photoUploadService;

  final ReportRepository _repository;
  final PhotoUploadService? _photoUploadService;

  Future<void> submit({
    required String note,
    String? uid,
    // Non più usato: punti e nome in classifica li assegna la Cloud
    // Function `pointsOnReportCreated`. Resta per compatibilità.
    String? username,
    String? photoPath,
    double? latitude,
    double? longitude,
    String? type,
    String? address,
  }) async {
    // Foto, posizione e tipo sono obbligatori; la descrizione no (senza,
    // il titolo della segnalazione è il tipo di rifiuto).
    final cleaned = note.trim();
    if (photoPath == null || photoPath.trim().isEmpty) {
      throw ArgumentError.value(
        photoPath,
        'photoPath',
        'Aggiungi una foto dei rifiuti.',
      );
    }
    if (latitude == null || longitude == null) {
      throw ArgumentError.value(
        latitude,
        'latitude',
        'Posizione non disponibile: attiva il GPS e riprova.',
      );
    }
    if (type == null || type.trim().isEmpty) {
      throw ArgumentError.value(type, 'type', 'Scegli il tipo di rifiuto.');
    }
    // Prima della foto: se il limite giornaliero è raggiunto, la foto
    // resterebbe caricata ma orfana. Il controllo vincolante è comunque
    // quello delle regole Firestore al momento dell'invio.
    if (uid != null && await _repository.remainingReportsToday(uid) <= 0) {
      throw const ReportQuotaExceededException();
    }

    final storedPath = await (_photoUploadService ?? PhotoUploadService())
        .uploadPendingReportPhoto(
          localPath: photoPath,
          ownerId: uid ?? 'guest',
        );

    final draft = ReportDraft(
      note: cleaned,
      photoPath: storedPath,
      latitude: latitude,
      longitude: longitude,
      type: type,
      address: address,
    );
    await _repository.submitReport(draft: draft, uid: uid);
  }
}
