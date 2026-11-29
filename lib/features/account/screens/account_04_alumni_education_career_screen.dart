import 'package:flutter/material.dart';

/// Starter untuk ACC-04 — Pendidikan & Karier (Alumni).
/// Figma node: 2481:7450.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account04AlumniEducationCareerScreen extends StatelessWidget {
  const Account04AlumniEducationCareerScreen({super.key});

  static const String screenCode = 'ACC-04';
  static const String figmaNodeId = '2481:7450';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pendidikan & Karier (Alumni)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-04. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
