import 'package:flutter/material.dart';

/// Starter untuk DIR-11 — Alumni Tidak Ditemukan.
/// Figma node: 2481:9996.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory11NoAlumniFoundScreen extends StatelessWidget {
  const Directory11NoAlumniFoundScreen({super.key});

  static const String screenCode = 'DIR-11';
  static const String figmaNodeId = '2481:9996';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alumni Tidak Ditemukan')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-11. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
