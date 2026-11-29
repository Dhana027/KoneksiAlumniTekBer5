import 'package:flutter/material.dart';

/// Starter untuk DIR-12 — Gagal Memuat Direktori.
/// Figma node: 2481:10088.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory12LoadErrorScreen extends StatelessWidget {
  const Directory12LoadErrorScreen({super.key});

  static const String screenCode = 'DIR-12';
  static const String figmaNodeId = '2481:10088';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gagal Memuat Direktori')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-12. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
