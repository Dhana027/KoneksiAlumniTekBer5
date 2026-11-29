import 'package:flutter/material.dart';

/// Starter untuk ACC-11 — Ubah Kata Sandi.
/// Figma node: 2481:8146.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Account11ChangePasswordScreen extends StatelessWidget {
  const Account11ChangePasswordScreen({super.key});

  static const String screenCode = 'ACC-11';
  static const String figmaNodeId = '2481:8146';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Kata Sandi')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen ACC-11. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
