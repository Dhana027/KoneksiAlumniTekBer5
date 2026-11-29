import 'package:flutter/material.dart';

/// Starter untuk ACC-06 — CV & Dokumen (Kosong).
/// Figma node: 2481:7635.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account06CvEmptyScreen extends StatelessWidget {
  const Account06CvEmptyScreen({super.key});

  static const String screenCode = 'ACC-06';
  static const String figmaNodeId = '2481:7635';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CV & Dokumen (Kosong)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-06. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
