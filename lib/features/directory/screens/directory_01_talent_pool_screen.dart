import 'package:flutter/material.dart';

/// Starter untuk DIR-01 — Talent Pool (Daftar Anggota).
/// Figma node: 2481:8445.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory01TalentPoolScreen extends StatelessWidget {
  const Directory01TalentPoolScreen({super.key});

  static const String screenCode = 'DIR-01';
  static const String figmaNodeId = '2481:8445';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talent Pool (Daftar Anggota)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-01. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
