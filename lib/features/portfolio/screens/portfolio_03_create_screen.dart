import 'package:flutter/material.dart';

/// Starter untuk PRT-03 — Tambah Portofolio.
/// Figma node: 2481:10481.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Portfolio03CreateScreen extends StatelessWidget {
  const Portfolio03CreateScreen({super.key});

  static const String screenCode = 'PRT-03';
  static const String figmaNodeId = '2481:10481';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Portofolio')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen PRT-03. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
