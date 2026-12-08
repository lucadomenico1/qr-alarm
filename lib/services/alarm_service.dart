import 'package:alarm/alarm.dart';

import '../utils/alarm_time.dart';

/// Unico punto di accesso al plugin "alarm".
///
/// L'app gestisce una sola sveglia, quindi l'ID e' una costante condivisa da
/// tutte le schermate invece di un numero ripetuto in piu' file.
class AlarmService {
  AlarmService._();

  static const int alarmId = 1;

  /// Programma la sveglia alla prossima occorrenza di [hour]:[minute] e
  /// restituisce l'istante in cui suonera'.
  static Future<DateTime> schedule({
    required int hour,
    required int minute,
    required String audioPath,
  }) async {
    final dateTime = nextAlarmTime(DateTime.now(), hour, minute);
    final settings = AlarmSettings(
      id: alarmId,
      dateTime: dateTime,
      assetAudioPath: audioPath,
      loopAudio: true,
      vibrate: true,
      notificationSettings: const NotificationSettings(
        title: 'Sveglia',
        body: 'Scansiona il QR code per disattivarla',
      ),
      volumeSettings: const VolumeSettings.fixed(volume: 1.0),
    );
    await Alarm.set(alarmSettings: settings);
    return dateTime;
  }

  /// Ferma la sveglia (se sta suonando) e la rimuove dalla programmazione.
  static Future<void> stop() async {
    await Alarm.stop(alarmId);
  }

  /// Orario della sveglia programmata, oppure null se non ce n'e' una attiva.
  static Future<DateTime?> scheduledTime() async {
    final alarm = await Alarm.getAlarm(alarmId);
    return alarm?.dateTime;
  }
}
