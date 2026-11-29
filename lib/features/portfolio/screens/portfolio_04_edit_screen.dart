import 'package:flutter/material.dart';

/// Starter untuk PRT-04 — Edit Portofolio.
/// Figma node: 2481:10600.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Portfolio04EditScreen extends StatelessWidget {
  const Portfolio04EditScreen({super.key});

  static const String screenCode = 'PRT-04';
  static const String figmaNodeId = '2481:10600';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Portofolio')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen PRT-04. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
