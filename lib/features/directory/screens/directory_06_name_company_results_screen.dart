import 'package:flutter/material.dart';

/// Starter untuk DIR-06 — Hasil Pencarian – Nama & Perusahaan.
/// Figma node: 2481:9357.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory06NameCompanyResultsScreen extends StatelessWidget {
  const Directory06NameCompanyResultsScreen({super.key});

  static const String screenCode = 'DIR-06';
  static const String figmaNodeId = '2481:9357';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Pencarian – Nama & Perusahaan')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-06. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
