import 'package:flutter/material.dart';

/// Starter untuk DIR-10 — Profil Alumni.
/// Figma node: 2481:9790.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory10AlumniProfileScreen extends StatelessWidget {
  const Directory10AlumniProfileScreen({super.key});

  static const String screenCode = 'DIR-10';
  static const String figmaNodeId = '2481:9790';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Alumni')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-10. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
