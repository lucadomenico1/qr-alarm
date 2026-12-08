import 'package:flutter_test/flutter_test.dart';
import 'package:qr_alarm/utils/alarm_time.dart';

void main() {
  group('nextAlarmTime', () {
    test("suona oggi se l'orario non e' ancora passato", () {
      final now = DateTime(2026, 12, 8, 6, 0);
      expect(nextAlarmTime(now, 7, 30), DateTime(2026, 12, 8, 7, 30));
    });

    test("passa a domani se l'orario e' gia' passato", () {
      final now = DateTime(2026, 12, 8, 22, 15);
      expect(nextAlarmTime(now, 7, 30), DateTime(2026, 12, 9, 7, 30));
    });

    test("passa a domani se l'orario coincide con adesso", () {
      final now = DateTime(2026, 12, 8, 7, 30);
      expect(nextAlarmTime(now, 7, 30), DateTime(2026, 12, 9, 7, 30));
    });

    test("gestisce il cambio di mese e di anno", () {
      final now = DateTime(2026, 12, 31, 23, 30);
      expect(nextAlarmTime(now, 7, 0), DateTime(2027, 1, 1, 7, 0));
    });

    test('ignora secondi e millisecondi di adesso', () {
      final now = DateTime(2026, 12, 8, 7, 29, 59, 999);
      expect(nextAlarmTime(now, 7, 30), DateTime(2026, 12, 8, 7, 30));
    });
  });

  group('formatTime', () {
    test('aggiunge gli zeri iniziali', () {
      expect(formatTime(DateTime(2026, 1, 1, 7, 5)), '07:05');
      expect(formatTime(DateTime(2026, 1, 1, 23, 59)), '23:59');
    });
  });

  group('describeTimeUntil', () {
    final now = DateTime(2026, 12, 8, 22, 0);

    test('meno di un minuto', () {
      expect(describeTimeUntil(now, now.add(const Duration(seconds: 30))), 'tra meno di un minuto');
    });

    test('solo minuti', () {
      expect(describeTimeUntil(now, now.add(const Duration(minutes: 45))), 'tra 45 min');
    });

    test('ore esatte', () {
      expect(describeTimeUntil(now, now.add(const Duration(hours: 9))), 'tra 9 h');
    });

    test('ore e minuti', () {
      expect(describeTimeUntil(now, now.add(const Duration(hours: 7, minutes: 5))), 'tra 7 h e 5 min');
    });
  });
}
