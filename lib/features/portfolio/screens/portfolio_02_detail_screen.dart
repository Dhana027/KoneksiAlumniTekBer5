import 'package:flutter/material.dart';

/// Starter untuk PRT-02 — Detail Portofolio.
/// Figma node: 2481:10329.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Portfolio02DetailScreen extends StatelessWidget {
  const Portfolio02DetailScreen({super.key});

  static const String screenCode = 'PRT-02';
  static const String figmaNodeId = '2481:10329';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Portofolio')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen PRT-02. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
