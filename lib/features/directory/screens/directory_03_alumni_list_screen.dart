import 'package:flutter/material.dart';

/// Starter untuk DIR-03 — Direktori Alumni (Daftar).
/// Figma node: 2481:8938.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory03AlumniListScreen extends StatelessWidget {
  const Directory03AlumniListScreen({super.key});

  static const String screenCode = 'DIR-03';
  static const String figmaNodeId = '2481:8938';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Direktori Alumni (Daftar)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-03. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
