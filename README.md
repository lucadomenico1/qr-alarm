# ⏰ QR Alarm

Una sveglia Android che **non si spegne finché non ti alzi**: per farla smettere devi scansionare un QR code che hai scelto tu, magari attaccato in bagno o in cucina.

## Come funziona

1. **Registra il tuo QR code**: scansioni un codice qualsiasi, che diventa la tua "chiave" per spegnere la sveglia.
2. **Imposta l'orario** e, se vuoi, la suoneria.
3. **Quando suona** si apre la schermata con la fotocamera e non si torna indietro: la sveglia si ferma solo inquadrando il codice giusto.

## Download

L'APK pronto da installare si trova in [`apk/qr_alarm_v1.0.0.apk`](apk/qr_alarm_v1.0.0.apk).

## Stack

- **Flutter / Dart**
- [`alarm`](https://pub.dev/packages/alarm) per la programmazione e la riproduzione della sveglia
- [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) per la lettura dei QR code
- [`isar`](https://pub.dev/packages/isar) come database locale per orario, QR code e suoneria

## Struttura

```
lib/
├── main.dart            Avvio dell'app e apertura della schermata quando la sveglia suona
├── models/              Impostazioni della sveglia (Isar)
├── screens/             Home, registrazione del QR, schermata della sveglia che suona
└── services/            Database e permessi
```

## Avvio in locale

```bash
flutter pub get
flutter run
```
