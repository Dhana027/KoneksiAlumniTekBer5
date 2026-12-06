import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-10 — Amankan Akun (Email & Kata Sandi). Pemilik fitur: pradhana.
class FigmaAuth10SecureAccountScreen extends StatelessWidget {
  const FigmaAuth10SecureAccountScreen({super.key});
  static const screenCode = 'AUTH-10';
  static const figmaNodeId = '2481:6346';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
