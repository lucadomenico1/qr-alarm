// Funzioni pure per il calcolo degli orari della sveglia.
//
// Non dipendono da Flutter ne' dai plugin, quindi sono coperte dai test
// unitari in test/alarm_time_test.dart.

/// Restituisce il prossimo istante in cui deve suonare una sveglia impostata
/// alle [hour]:[minute], a partire da [now].
///
/// Se l'orario di oggi e' gia' passato (o coincide con [now]) la sveglia viene
/// spostata al giorno successivo. Usare il costruttore di [DateTime] invece di
/// aggiungere 24 ore evita errori nei giorni del cambio d'ora.
DateTime nextAlarmTime(DateTime now, int hour, int minute) {
  assert(hour >= 0 && hour < 24, 'hour deve essere tra 0 e 23');
  assert(minute >= 0 && minute < 60, 'minute deve essere tra 0 e 59');

  final today = DateTime(now.year, now.month, now.day, hour, minute);
  if (today.isAfter(now)) return today;
  return DateTime(now.year, now.month, now.day + 1, hour, minute);
}

/// Formatta un orario come "HH:MM".
String formatTime(DateTime time) {
  final hh = time.hour.toString().padLeft(2, '0');
  final mm = time.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Descrive in italiano quanto manca a [target], ad esempio "tra 7 h e 5 min".
String describeTimeUntil(DateTime now, DateTime target) {
  final diff = target.difference(now);
  if (diff.inMinutes < 1) return 'tra meno di un minuto';

  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;
  if (hours == 0) return 'tra $minutes min';
  if (minutes == 0) return 'tra $hours h';
  return 'tra $hours h e $minutes min';
}
