import 'package:flutter/material.dart';

/// Starter untuk DIR-09 — Hasil Filter Alumni.
/// Figma node: 2481:9663.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory09FilteredResultsScreen extends StatelessWidget {
  const Directory09FilteredResultsScreen({super.key});

  static const String screenCode = 'DIR-09';
  static const String figmaNodeId = '2481:9663';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Filter Alumni')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-09. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
