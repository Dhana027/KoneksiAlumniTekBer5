import 'package:flutter/material.dart';

/// Starter untuk PRT-05 — Konfirmasi Hapus Portofolio.
/// Figma node: 2481:10718.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Portfolio05DeleteConfirmation extends StatelessWidget {
  const Portfolio05DeleteConfirmation({super.key});

  static const String screenCode = 'PRT-05';
  static const String figmaNodeId = '2481:10718';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Hapus Portofolio')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen PRT-05. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
