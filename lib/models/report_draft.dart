class ReportDraft {
  const ReportDraft({
    required this.note,
    this.photoPath,
    this.latitude,
    this.longitude,
    this.type,
    this.address,
  });

  final String note;

  /// Percorso Storage della foto in attesa (`pending_photos/{uid}/…`).
  final String? photoPath;
  final double? latitude;
  final double? longitude;
  final String? type;
  final String? address;
}
