import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-01 — Pengaturan Akun. Pemilik fitur: sandhika.
class FigmaAccount01SettingsScreen extends StatelessWidget {
  const FigmaAccount01SettingsScreen({super.key});
  static const screenCode = 'ACC-01';
  static const figmaNodeId = '2481:7047';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
