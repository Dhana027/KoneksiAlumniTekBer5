import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-12 — Verifikasi Berhasil. Pemilik fitur: pradhana.
class FigmaAuth12VerificationSuccessScreen extends StatelessWidget {
  const FigmaAuth12VerificationSuccessScreen({super.key});
  static const screenCode = 'AUTH-12';
  static const figmaNodeId = '2481:6515';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
