/// Informazioni per chi va a pulire: quanto lavoro serve e come arrivarci.
/// In Firestore: `size` (obbligatoria per le nuove segnalazioni), `access` e
/// `parking` (facoltativi). Le segnalazioni vecchie non le hanno.
library;

/// Quanti rifiuti ci sono, e quindi quante persone servono.
enum ReportSize {
  small('small', 'Un sacchetto', '1 persona'),
  medium('medium', 'Qualche sacco', '2–3 persone'),
  large('large', 'Serve un furgone', 'Un gruppo');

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

/// Quanto è facile arrivare sul posto.
enum ReportAccess {
  easy('easy', 'Facile', 'A bordo strada'),
  trail('trail', 'A piedi', 'Su un sentiero'),
  hard('hard', 'Difficile', 'Scarpata, acqua, bosco');

  const ReportAccess(this.value, this.label, this.hint);

  final String value;
  final String label;
  final String hint;

  static ReportAccess? fromValue(Object? raw) {
    for (final a in values) {
      if (a.value == raw) return a;
    }
    return null;
  }
}
