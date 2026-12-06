import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-02 — Landing Page. Pemilik fitur: pradhana.
class FigmaAuth02LandingScreen extends StatelessWidget {
  const FigmaAuth02LandingScreen({super.key});
  static const screenCode = 'AUTH-02';
  static const figmaNodeId = '2481:5671';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
