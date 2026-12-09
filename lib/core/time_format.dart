import '../l10n/l10n.dart';

/// Tempo trascorso in forma breve e colloquiale: "ora", "5 min fa",
/// "2 ore fa", "ieri", "3 giorni fa", poi la data (12/03/2026).
String relativeTimeLabel(DateTime time, {DateTime? now}) {
  final l10n = L10n.current;
  final current = now ?? DateTime.now();
  final diff = current.difference(time);
  if (diff.inMinutes < 1) return l10n.detailTimeNow;
  if (diff.inMinutes < 60) return l10n.detailTimeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.detailTimeHoursAgo(diff.inHours);
  final days = DateTime(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime(time.year, time.month, time.day)).inDays;
  if (days <= 1) return l10n.detailTimeYesterday;
  if (days < 7) return l10n.detailTimeDaysAgo(days);
  return l10n.detailTimeDate(
    time.day.toString().padLeft(2, '0'),
    time.month.toString().padLeft(2, '0'),
    '${time.year}',
  );
}

/// Abbreviazioni dei giorni (da lunedì) e dei mesi nella lingua attiva.
List<String> get _weekdays => L10n.current.detailWeekdaysShort.split(',');
List<String> get _months => L10n.current.detailMonthsShort.split(',');

/// Giorno breve, es. "sab 5 ott".
String shortDayLabel(DateTime time) =>
    '${_weekdays[time.weekday - 1]} ${time.day} ${_months[time.month - 1]}';

/// Data breve senza giorno della settimana, es. "1 ott".
String shortDateLabel(DateTime time) =>
    '${time.day} ${_months[time.month - 1]}';
