import 'package:flutter/material.dart';

/// Starter untuk ACC-01 — Pengaturan Akun.
/// Figma node: 2481:7047.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account01SettingsScreen extends StatelessWidget {
  const Account01SettingsScreen({super.key});

  static const String screenCode = 'ACC-01';
  static const String figmaNodeId = '2481:7047';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Akun')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-01. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
