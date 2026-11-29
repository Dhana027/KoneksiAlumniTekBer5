import 'package:flutter/material.dart';

/// Starter untuk DIR-07 — Filter Alumni.
/// Figma node: 2481:9507.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory07AlumniFilterScreen extends StatelessWidget {
  const Directory07AlumniFilterScreen({super.key});

  static const String screenCode = 'DIR-07';
  static const String figmaNodeId = '2481:9507';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter Alumni')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-07. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
