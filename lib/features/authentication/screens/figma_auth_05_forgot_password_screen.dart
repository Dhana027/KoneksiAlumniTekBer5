import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-05 — Lupa Kata Sandi. Pemilik fitur: pradhana.
class FigmaAuth05ForgotPasswordScreen extends StatelessWidget {
  const FigmaAuth05ForgotPasswordScreen({super.key});
  static const screenCode = 'AUTH-05';
  static const figmaNodeId = '2481:6018';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
