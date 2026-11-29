import 'package:flutter/material.dart';

/// Starter untuk ACC-08 — Pratinjau CV.
/// Figma node: 2481:7878.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account08CvPreviewScreen extends StatelessWidget {
  const Account08CvPreviewScreen({super.key});

  static const String screenCode = 'ACC-08';
  static const String figmaNodeId = '2481:7878';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau CV')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-08. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
