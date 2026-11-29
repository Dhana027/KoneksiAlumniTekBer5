import 'package:flutter/material.dart';

/// Starter untuk ACC-07 — CV & Dokumen (Terunggah).
/// Figma node: 2481:7739.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account07CvUploadedScreen extends StatelessWidget {
  const Account07CvUploadedScreen({super.key});

  static const String screenCode = 'ACC-07';
  static const String figmaNodeId = '2481:7739';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CV & Dokumen (Terunggah)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-07. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
