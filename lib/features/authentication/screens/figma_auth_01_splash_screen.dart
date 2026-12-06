import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-01 — Splash Screen. Pemilik fitur: pradhana.
class FigmaAuth01SplashScreen extends StatelessWidget {
  const FigmaAuth01SplashScreen({super.key});
  static const screenCode = 'AUTH-01';
  static const figmaNodeId = '2481:5635';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
