import 'package:flutter/material.dart';

/// Starter untuk ACC-02 — Informasi Pribadi.
/// Figma node: 2481:7227.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account02PersonalInfoScreen extends StatelessWidget {
  const Account02PersonalInfoScreen({super.key});

  static const String screenCode = 'ACC-02';
  static const String figmaNodeId = '2481:7227';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Pribadi')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-02. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
