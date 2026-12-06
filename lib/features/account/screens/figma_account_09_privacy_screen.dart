import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-09 — Privasi & Notifikasi. Pemilik fitur: sandhika.
class FigmaAccount09PrivacyScreen extends StatelessWidget {
  const FigmaAccount09PrivacyScreen({super.key});
  static const screenCode = 'ACC-09';
  static const figmaNodeId = '2481:7985';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
