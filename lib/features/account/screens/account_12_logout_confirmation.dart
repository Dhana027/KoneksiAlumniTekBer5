import 'package:flutter/material.dart';

/// Starter untuk ACC-12 — Konfirmasi Keluar (Bottom Sheet).
/// Figma node: 2481:8244.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account12LogoutConfirmation extends StatelessWidget {
  const Account12LogoutConfirmation({super.key});

  static const String screenCode = 'ACC-12';
  static const String figmaNodeId = '2481:8244';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Keluar (Bottom Sheet)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-12. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
