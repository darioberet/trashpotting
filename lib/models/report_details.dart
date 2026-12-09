/// Informazioni per chi va a pulire: quanto lavoro serve e dove si trova.
/// In Firestore: `size` (obbligatoria per le nuove segnalazioni), `place` e
/// `parking` (facoltativi). Le segnalazioni vecchie non le hanno.
library;

import '../l10n/l10n.dart';

/// Quanti rifiuti ci sono, e quindi quante persone servono.
enum ReportSize {
  small('small'),
  medium('medium'),
  large('large');

  const ReportSize(this.value);

  /// Valore salvato in Firestore.
  final String value;

  String get label => switch (this) {
    small => L10n.current.mapSizeSmall,
    medium => L10n.current.mapSizeMedium,
    large => L10n.current.mapSizeLarge,
  };

  /// Persone che servono, mostrato sotto l'etichetta.
  String get people => switch (this) {
    small => L10n.current.mapSizeSmallPeople,
    medium => L10n.current.mapSizeMediumPeople,
    large => L10n.current.mapSizeLargePeople,
  };

  static ReportSize? fromValue(Object? raw) {
    for (final s in values) {
      if (s.value == raw) return s;
    }
    return null;
  }
}

/// Che tipo di luogo è.
enum ReportPlace {
  beach('beach'),
  park('park'),
  roadside('roadside'),
  parking('parking'),
  river('river');

  const ReportPlace(this.value);

  final String value;

  String get label => switch (this) {
    beach => L10n.current.mapPlaceBeach,
    park => L10n.current.mapPlacePark,
    roadside => L10n.current.mapPlaceRoadside,
    parking => L10n.current.mapPlaceParking,
    river => L10n.current.mapPlaceRiver,
  };

  static ReportPlace? fromValue(Object? raw) {
    for (final p in values) {
      if (p.value == raw) return p;
    }
    return null;
  }
}

/// Tipo di rifiuto da mostrare a schermo. Su Firestore (`type`/`typeLabel`)
/// resta il testo italiano, che serve anche a scegliere l'icona: qui si
/// traduce. Valori sconosciuti restano come sono.
String wasteTypeLabel(String raw) => switch (raw) {
  'Rifiuti abbandonati' => L10n.current.mapWasteAbandoned,
  'Discarica abusiva' => L10n.current.mapWasteDump,
  'Rifiuti pericolosi' => L10n.current.mapWasteHazardous,
  _ => raw,
};
