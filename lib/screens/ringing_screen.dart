import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/alarm_service.dart';
import '../services/database_service.dart';

/// Schermata mostrata quando la sveglia suona.
///
/// Non si puo' chiudere con il tasto indietro: l'unico modo per uscire e'
/// inquadrare il QR code registrato.
class RingingScreen extends StatefulWidget {
  const RingingScreen({super.key});

  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen> {
  static const _hint = 'Scansiona il QR code per spegnere la sveglia';
  static const _wrongCode = 'QR code sbagliato: usa quello che hai registrato';

  final MobileScannerController _controller = MobileScannerController();
  bool _isStopping = false;
  bool _isChecking = false;
  bool _showWrongCode = false;
  DateTime? _lastWrongCode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isStopping || _isChecking || capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue;
    if (code == null) return;

    _isChecking = true;
    try {
      final settings = await DatabaseService.getSettings();
      if (!mounted) return;

      if (settings?.secretQrCodeString == code) {
        setState(() => _isStopping = true);
        await AlarmService.stop();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sveglia disattivata. Buona giornata!')),
        );
        Navigator.of(context).pop();
        return;
      }

      // Lo scanner legge lo stesso codice molte volte al secondo:
      // aggiorna il messaggio al massimo una volta ogni due secondi.
      final now = DateTime.now();
      final last = _lastWrongCode;
      if (last == null || now.difference(last) > const Duration(seconds: 2)) {
        _lastWrongCode = now;
        setState(() => _showWrongCode = true);
      }
    } finally {
      _isChecking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            Positioned(
              left: 24,
              right: 24,
              bottom: 100,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: _showWrongCode ? Colors.red.shade800 : Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isStopping ? 'Sveglia disattivata' : (_showWrongCode ? _wrongCode : _hint),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
