import 'package:flutter/material.dart';

/// Starter untuk DIR-05 — Hasil Pencarian – Keahlian.
/// Figma node: 2481:9246.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory05SkillSearchResultsScreen extends StatelessWidget {
  const Directory05SkillSearchResultsScreen({super.key});

  static const String screenCode = 'DIR-05';
  static const String figmaNodeId = '2481:9246';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Pencarian – Keahlian')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-05. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
