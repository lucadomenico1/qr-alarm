import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../services/alarm_service.dart';
import '../services/database_service.dart';
import '../services/permission_service.dart';
import '../utils/alarm_time.dart';
import 'qr_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _surface = Color(0xFF1C1C1E);
  static const _divider = Color(0xFF38383A);

  DateTime? _selectedTime;
  String? _audioUri;
  bool _isQrConfigured = false;
  DateTime? _scheduledFor;
  bool _busy = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    // Aggiorna il "tra X minuti" mentre la schermata e' aperta.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) => _refreshSchedule());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await DatabaseService.getSettings();
    final scheduled = await AlarmService.scheduledTime();
    if (!mounted) return;
    setState(() {
      _selectedTime = settings?.orario;
      _audioUri = settings?.audioUri;
      final code = settings?.secretQrCodeString;
      _isQrConfigured = code != null && code.isNotEmpty;
      _scheduledFor = scheduled;
    });
  }

  Future<void> _refreshSchedule() async {
    final scheduled = await AlarmService.scheduledTime();
    if (!mounted) return;
    setState(() => _scheduledFor = scheduled);
  }

  void _showMessage(String text, {bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: success ? Colors.green.shade800 : null,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
  }

  Future<void> _pickTime() async {
    var tempTime = _selectedTime ?? DateTime.now();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SizedBox(
        height: 300,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Annulla', style: TextStyle(color: Colors.orange)),
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                ),
                CupertinoButton(
                  child: const Text(
                    'Fine',
                    style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ),
            Expanded(
              child: CupertinoTheme(
                data: const CupertinoThemeData(brightness: Brightness.dark),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: tempTime,
                  use24hFormat: true,
                  onDateTimeChanged: (value) => tempTime = value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    final now = DateTime.now();
    final chosen = DateTime(now.year, now.month, now.day, tempTime.hour, tempTime.minute);
    await DatabaseService.saveTime(chosen);
    if (!mounted) return;
    setState(() => _selectedTime = chosen);

    // Se la sveglia era gia' attiva, la riprogramma sul nuovo orario.
    if (_scheduledFor != null) await _activate();
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav'],
    );
    final path = result?.path;
    if (path == null) return;
    await DatabaseService.saveAudioUri(path);
    if (!mounted) return;
    setState(() => _audioUri = path);
  }

  Future<void> _openQrSetup() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QrSetupScreen()),
    );
    await _loadSettings();
  }

  Future<void> _activate() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final settings = await DatabaseService.getSettings();
      if (!mounted) return;

      final time = settings?.orario;
      final audio = settings?.audioUri;
      final code = settings?.secretQrCodeString;
      if (time == null || audio == null) {
        _showMessage('Imposta orario e suoneria prima di attivare la sveglia.');
        return;
      }
      if (code == null || code.isEmpty) {
        _showMessage('Registra il QR code di sblocco prima di attivare la sveglia.');
        return;
      }

      final granted = await PermissionService.requestCorePermissions();
      if (!mounted) return;
      if (!granted) {
        _showMessage('Concedi fotocamera, notifiche e sovrapposizione alle altre app nelle impostazioni.');
        return;
      }

      final scheduled = await AlarmService.schedule(
        hour: time.hour,
        minute: time.minute,
        audioPath: audio,
      );
      if (!mounted) return;
      setState(() => _scheduledFor = scheduled);

      final at = formatTime(scheduled);
      final until = describeTimeUntil(DateTime.now(), scheduled);
      _showMessage('Sveglia impostata per le $at, $until.', success: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    await AlarmService.stop();
    if (!mounted) return;
    setState(() => _scheduledFor = null);
    _showMessage('Sveglia disattivata.');
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedTime;
    final scheduled = _scheduledFor;
    final audioName = _audioUri?.split('/').last;

    final String statusText;
    if (scheduled != null) {
      final until = describeTimeUntil(DateTime.now(), scheduled);
      statusText = 'Attiva: suona $until';
    } else {
      statusText = "Tocca l'orario per modificarlo";
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Sveglia', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Semantics(
                button: true,
                label: 'Orario della sveglia. Tocca per modificarlo.',
                child: GestureDetector(
                  onTap: _pickTime,
                  child: Text(
                    selected != null ? formatTime(selected) : '--:--',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 85,
                      fontWeight: FontWeight.w200,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                statusText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheduled != null ? Colors.orange : Colors.grey,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _SettingTile(
                      title: 'Suono',
                      value: audioName ?? 'Seleziona',
                      onTap: _pickAudio,
                    ),
                    const Divider(color: _divider, height: 1, indent: 16),
                    _SettingTile(
                      title: 'Codice QR',
                      value: _isQrConfigured ? 'Configurato' : 'Registra',
                      onTap: _openQrSetup,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (scheduled != null) ...[
                OutlinedButton(
                  onPressed: _busy ? null : _cancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _divider),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Disattiva sveglia', style: TextStyle(fontSize: 17)),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: _busy ? null : _activate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.orange.withValues(alpha: 0.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _busy
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        scheduled != null ? 'Aggiorna sveglia' : 'Attiva sveglia',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

/// Riga delle impostazioni in stile iOS: titolo a sinistra, valore e freccia a destra.
class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, required this.value, required this.onTap});

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }
}
