import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-11 — Verifikasi Email (Tautan). Pemilik fitur: pradhana.
class FigmaAuth11EmailVerificationScreen extends StatelessWidget {
  const FigmaAuth11EmailVerificationScreen({super.key});
  static const screenCode = 'AUTH-11';
  static const figmaNodeId = '2481:6440';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
