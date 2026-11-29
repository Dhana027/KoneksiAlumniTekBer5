import 'package:flutter/material.dart';

/// Starter untuk DIR-08 — Filter Alumni – Pilihan Aktif.
/// Figma node: 2481:9584.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory08ActiveFiltersScreen extends StatelessWidget {
  const Directory08ActiveFiltersScreen({super.key});

  static const String screenCode = 'DIR-08';
  static const String figmaNodeId = '2481:9584';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter Alumni – Pilihan Aktif')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-08. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
