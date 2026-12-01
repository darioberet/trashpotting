/// Informazioni per chi va a pulire: quanto lavoro serve e dove si trova.
/// In Firestore: `size` (obbligatoria per le nuove segnalazioni), `place` e
/// `parking` (facoltativi). Le segnalazioni vecchie non le hanno.
library;

/// Quanti rifiuti ci sono, e quindi quante persone servono.
enum ReportSize {
  small('small', 'Un sacchetto', '1 persona'),
  medium('medium', 'Qualche sacco', '2–3 persone'),
  large('large', 'Molti sacchi', '+3 persone');

  const ReportSize(this.value, this.label, this.people);

  /// Valore salvato in Firestore.
  final String value;
  final String label;

  /// Persone che servono, mostrato sotto l'etichetta.
  final String people;

  static ReportSize? fromValue(Object? raw) {
    for (final s in values) {
      if (s.value == raw) return s;
    }
    return null;
  }
}

/// Che tipo di luogo è.
enum ReportPlace {
  beach('beach', 'Spiaggia'),
  park('park', 'Parco'),
  roadside('roadside', 'Bordo strada'),
  parking('parking', 'Parcheggio'),
  river('river', 'Lungo fiume');

  const ReportPlace(this.value, this.label);

  final String value;
  final String label;

  static ReportPlace? fromValue(Object? raw) {
    for (final p in values) {
      if (p.value == raw) return p;
    }
    return null;
  }
}
