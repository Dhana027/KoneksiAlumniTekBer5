import 'package:flutter/material.dart';

/// Starter untuk ACC-03 — Edit Informasi Pribadi.
/// Figma node: 2481:7358.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account03EditPersonalInfoScreen extends StatelessWidget {
  const Account03EditPersonalInfoScreen({super.key});

  static const String screenCode = 'ACC-03';
  static const String figmaNodeId = '2481:7358';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Informasi Pribadi')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-03. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
