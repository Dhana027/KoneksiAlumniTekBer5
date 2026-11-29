import 'package:flutter/material.dart';

/// Starter untuk DIR-04 — Pencarian Alumni.
/// Figma node: 2481:9096.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory04AlumniSearchScreen extends StatelessWidget {
  const Directory04AlumniSearchScreen({super.key});

  static const String screenCode = 'DIR-04';
  static const String figmaNodeId = '2481:9096';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pencarian Alumni')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-04. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
