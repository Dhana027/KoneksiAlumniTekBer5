import 'package:flutter/material.dart';

/// Starter untuk DIR-02 — Detail Profil Talent.
/// Figma node: 2481:8680.
/// TODO: ganti placeholder ini dengan UI interaktif sesuai desain Figma.
/// TODO: ambil/simpan data melalui repository fitur, bukan query langsung di widget.
class Directory02TalentDetailScreen extends StatelessWidget {
  const Directory02TalentDetailScreen({super.key});

  static const String screenCode = 'DIR-02';
  static const String figmaNodeId = '2481:8680';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Profil Talent')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Starter screen DIR-02. Implementasikan layout dan interaksi dari Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
