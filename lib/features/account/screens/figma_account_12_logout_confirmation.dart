import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-12 — Konfirmasi Keluar (Bottom Sheet). Pemilik fitur: sandhika.
class FigmaAccount12LogoutConfirmation extends StatelessWidget {
  const FigmaAccount12LogoutConfirmation({super.key});
  static const screenCode = 'ACC-12';
  static const figmaNodeId = '2481:8244';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
