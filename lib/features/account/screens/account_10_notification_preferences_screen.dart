import 'package:flutter/material.dart';

/// Starter untuk ACC-10 — Preferensi Notifikasi.
/// Figma node: 2481:8068.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account10NotificationPreferencesScreen extends StatelessWidget {
  const Account10NotificationPreferencesScreen({super.key});

  static const String screenCode = 'ACC-10';
  static const String figmaNodeId = '2481:8068';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preferensi Notifikasi')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-10. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
