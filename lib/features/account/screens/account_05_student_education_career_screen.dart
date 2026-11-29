import 'package:flutter/material.dart';

/// Starter untuk ACC-05 — Pendidikan & Karier (Mahasiswa).
/// Figma node: 2481:7544.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account05StudentEducationCareerScreen extends StatelessWidget {
  const Account05StudentEducationCareerScreen({super.key});

  static const String screenCode = 'ACC-05';
  static const String figmaNodeId = '2481:7544';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pendidikan & Karier (Mahasiswa)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-05. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
