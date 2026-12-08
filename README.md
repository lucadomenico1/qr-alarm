# ⏰ QR Alarm

[![Build APK](https://github.com/lucadomenico1/qr-alarm/actions/workflows/build.yml/badge.svg)](https://github.com/lucadomenico1/qr-alarm/actions/workflows/build.yml)
[![Ultima release](https://img.shields.io/github/v/release/lucadomenico1/qr-alarm?label=release)](https://github.com/lucadomenico1/qr-alarm/releases/latest)
![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

Una sveglia Android che **non si spegne finché non ti alzi**: per farla smettere devi scansionare un QR code che hai scelto tu, magari attaccato in bagno o in cucina.

## Come funziona

1. **Registra il tuo QR code**: scansioni un codice qualsiasi, che diventa la tua "chiave" per spegnere la sveglia.
2. **Imposta l'orario** e, se vuoi, la suoneria.
3. **Quando suona** lo schermo si riaccende, si apre la fotocamera e non si torna indietro: la sveglia si ferma solo inquadrando il codice giusto.

## Caratteristiche

- 🌙 Tema scuro in stile iOS
- 🕐 Selettore dell'orario in stile Cupertino
- 📷 Risveglio automatico di schermo e fotocamera quando la sveglia suona
- 🔒 Nessun modo di chiudere la schermata della sveglia senza il QR code
- ⏱️ Stato sempre visibile: mostra quanto manca alla sveglia e permette di disattivarla o riprogrammarla
- ❌ Avviso immediato se inquadri un QR code diverso da quello registrato

## Download

Scarica l'ultima versione dell'APK dalla pagina delle **[Release](https://github.com/lucadomenico1/qr-alarm/releases/latest)**.

Ogni push su `main` viene anche compilato automaticamente da GitHub Actions: l'APK di sviluppo si trova tra gli artifact della build.

## Stack

- **Flutter / Dart**
- [`alarm`](https://pub.dev/packages/alarm) per la programmazione e la riproduzione della sveglia
- [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) per la lettura dei QR code
- [`isar`](https://pub.dev/packages/isar) come database locale per orario, QR code e suoneria

## Struttura

~~~
lib/
├── main.dart                 Avvio dell'app e apertura della schermata quando la sveglia suona
├── models/                   Impostazioni della sveglia salvate con Isar
├── screens/                  Home, registrazione del QR, schermata della sveglia che suona
├── services/
│   ├── alarm_service.dart    Unico punto di accesso al plugin alarm (programma, ferma, legge lo stato)
│   ├── database_service.dart Lettura e scrittura delle impostazioni
│   └── permission_service.dart Permessi di fotocamera, notifiche e sovrapposizione
└── utils/
    └── alarm_time.dart       Calcolo del prossimo orario e testi "tra X min" (funzioni pure)
test/
└── alarm_time_test.dart      Test unitari della logica degli orari
~~~

## Avvio in locale

```bash
flutter pub get
flutter run
```

## Test

~~~bash
flutter test
~~~

I test girano anche su GitHub Actions a ogni push, insieme all'analisi statica e alla build dell'APK.
