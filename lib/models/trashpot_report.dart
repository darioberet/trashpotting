import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/l10n.dart';
import 'app_user_profile.dart';
import 'report_details.dart';

export 'report_details.dart';

/// Stato segnalazione (allineato al prototipo web).
enum TrashpotStatus {
  aperta,
  inLavorazione,
  pulita,
  segnalata,
  eventoCreato,
  puliziaInCorso,
  ripulita,

  /// Almeno 2 utenti sul posto hanno indicato che il rifiuto non c'è più: la
  /// segnalazione esce dalla mappa, gli admin possono ripristinarla.
  sparita,
}

class CleanupEvent {
  const CleanupEvent({
    required this.creator,
    required this.scheduledAt,
    required this.participants,
  });

  final AppUserProfile creator;
  final DateTime scheduledAt;
  final List<AppUserProfile> participants;

  Map<String, dynamic> toMap() {
    return {
      'creator': creator.toMap(),
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'participants': participants
          .map((participant) => participant.toMap())
          .toList(),
    };
  }

  factory CleanupEvent.fromMap(Map<String, dynamic> data) {
    final scheduledAtRaw = data['scheduledAt'];
    DateTime scheduledAt = DateTime.now();
    if (scheduledAtRaw is Timestamp) {
      scheduledAt = scheduledAtRaw.toDate();
    }

    final participantsRaw = data['participants'] as List<dynamic>? ?? const [];

    return CleanupEvent(
      creator: AppUserProfile.fromMap(
        Map<String, dynamic>.from(data['creator'] as Map? ?? const {}),
      ),
      scheduledAt: scheduledAt,
      participants: participantsRaw
          .whereType<Map>()
          .map(
            (entry) => AppUserProfile.fromMap(Map<String, dynamic>.from(entry)),
          )
          .toList(),
    );
  }
}

/// Punto “trashpot” sulla mappa — segnalazione rifiuti.
class TrashpotReport {
  const TrashpotReport({
    required this.id,
    required this.title,
    required this.address,
    required this.status,
    required this.lat,
    required this.lng,
    this.note,
    this.photoUrl,
    this.cleanupPhotoUrl,
    this.reporterUid,
    this.cleaningOwner,
    this.event,
    this.createdAt,
    this.cleaningStartedAt,
    this.cleanedAt,
    this.distanceLabel,
    this.dateLabel,
    this.typeLabel,
    this.confirmations = 0,
    this.goneVotes = 0,
    this.pendingApproval = false,
    this.pendingPhotoPath,
    this.size,
    this.place,
    this.parking,
  });

  final String id;
  final String title;
  final String address;
  final TrashpotStatus status;
  final double lat;
  final double lng;
  final String? note;
  final String? photoUrl;
  final String? cleanupPhotoUrl;
  final String? reporterUid;
  final AppUserProfile? cleaningOwner;
  final CleanupEvent? event;
  final DateTime? createdAt;

  /// Quando qualcuno ha preso in carico la pulizia ("Voglio pulire").
  final DateTime? cleaningStartedAt;

  /// Quando la pulizia è stata completata con la foto finale.
  final DateTime? cleanedAt;
  final String? distanceLabel;
  final String? dateLabel;
  final String? typeLabel;

  /// Voti della community "C'è ancora" / "Non c'è più" (reports/{id}/votes).
  final int confirmations;
  final int goneVotes;

  /// Nuova segnalazione non ancora approvata da un admin: sulla mappa si
  /// vede, ma foto e azioni no (le vecchie, senza il campo, sono approvate).
  final bool pendingApproval;

  /// Foto in attesa (`pending_photos/…`): la possono aprire solo l'autore e
  /// gli admin. Dopo l'approvazione c'è [photoUrl].
  final String? pendingPhotoPath;

  /// Quanti rifiuti ci sono (e persone necessarie); null nelle vecchie.
  final ReportSize? size;

  /// Come si arriva sul posto (facoltativo).
  final ReportPlace? place;

  /// Parcheggio vicino: true/false, null se non indicato.
  final bool? parking;

  factory TrashpotReport.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final latitude = (data['latitude'] as num?)?.toDouble();
    final longitude = (data['longitude'] as num?)?.toDouble();
    if (latitude == null || longitude == null) {
      throw StateError('Report ${doc.id} senza coordinate valide.');
    }

    final createdAt = data['createdAt'];
    final createdDate = createdAt is Timestamp ? createdAt.toDate() : null;
    DateTime? dateOf(String key) {
      final value = data[key];
      return value is Timestamp ? value.toDate() : null;
    }

    final rawNote = (data['note'] as String?)?.trim();
    final cleaningOwnerRaw = data['cleaningOwner'];
    final eventRaw = data['event'];

    return TrashpotReport(
      id: doc.id,
      // Senza descrizione il titolo è il tipo di rifiuto.
      title: rawNote?.isNotEmpty == true
          ? rawNote!
          : wasteTypeLabel(
              data['typeLabel'] as String? ??
                  data['type'] as String? ??
                  L10n.current.mapWasteGeneric,
            ),
      note: rawNote,
      address: data['address'] as String? ?? L10n.current.mapAddressFallback,
      status: trashpotStatusFromString(data['status'] as String?),
      lat: latitude,
      lng: longitude,
      photoUrl: (data['photoUrl'] as String?)?.trim().isNotEmpty == true
          ? (data['photoUrl'] as String).trim()
          : null,
      cleanupPhotoUrl:
          (data['cleanupPhotoUrl'] as String?)?.trim().isNotEmpty == true
          ? (data['cleanupPhotoUrl'] as String).trim()
          : null,
      reporterUid: data['uid'] as String?,
      cleaningOwner: cleaningOwnerRaw is Map
          ? AppUserProfile.fromMap(Map<String, dynamic>.from(cleaningOwnerRaw))
          : null,
      event: eventRaw is Map
          ? CleanupEvent.fromMap(Map<String, dynamic>.from(eventRaw))
          : null,
      createdAt: createdDate,
      cleaningStartedAt: dateOf('cleaningStartedAt'),
      cleanedAt: dateOf('cleanedAt'),
      dateLabel: createdDate == null
          ? null
          : '${createdDate.day.toString().padLeft(2, '0')}/${createdDate.month.toString().padLeft(2, '0')}/${createdDate.year}',
      typeLabel: data['typeLabel'] as String? ?? data['type'] as String?,
      confirmations: (data['confirmations'] as num?)?.toInt() ?? 0,
      goneVotes: (data['goneVotes'] as num?)?.toInt() ?? 0,
      pendingApproval: data['approval'] == 'pending',
      pendingPhotoPath: data['photoPath'] as String?,
      size: ReportSize.fromValue(data['size']),
      place: ReportPlace.fromValue(data['place']),
      parking: data['parking'] is bool ? data['parking'] as bool : null,
    );
  }
}

TrashpotStatus trashpotStatusFromString(String? raw) {
  return switch (raw) {
    'aperta' => TrashpotStatus.aperta,
    'inLavorazione' || 'in_lavorazione' => TrashpotStatus.inLavorazione,
    'pulita' => TrashpotStatus.pulita,
    'eventoCreato' || 'evento_creato' => TrashpotStatus.eventoCreato,
    'puliziaInCorso' || 'pulizia_in_corso' => TrashpotStatus.puliziaInCorso,
    'ripulita' => TrashpotStatus.ripulita,
    'sparita' => TrashpotStatus.sparita,
    'segnalata' || null => TrashpotStatus.segnalata,
    _ => TrashpotStatus.segnalata,
  };
}

/// Fasi della segnalazione, in un solo punto: i sette stati (alcuni sono
/// sinonimi storici) si riducono a da pulire, in corso, evento, pulita.
extension TrashpotStatusPhase on TrashpotStatus {
  bool get isToClean =>
      this == TrashpotStatus.segnalata || this == TrashpotStatus.aperta;

  bool get isInProgress =>
      this == TrashpotStatus.inLavorazione ||
      this == TrashpotStatus.puliziaInCorso;

  bool get isCleaned =>
      this == TrashpotStatus.pulita || this == TrashpotStatus.ripulita;

  String get label => trashpotStatusLabel(this);
}

String trashpotStatusLabel(TrashpotStatus s) {
  return switch (s) {
    TrashpotStatus.aperta => L10n.current.mapStatusOpen,
    TrashpotStatus.inLavorazione => L10n.current.mapStatusWorking,
    TrashpotStatus.pulita => L10n.current.mapStatusClean,
    TrashpotStatus.segnalata => L10n.current.mapStatusReported,
    TrashpotStatus.eventoCreato => L10n.current.mapStatusEventCreated,
    TrashpotStatus.puliziaInCorso => L10n.current.mapStatusCleaning,
    TrashpotStatus.ripulita => L10n.current.mapStatusCleanedUp,
    TrashpotStatus.sparita => L10n.current.mapStatusGone,
  };
}
