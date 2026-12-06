import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-09 — Identitas Alumni. Pemilik fitur: pradhana.
class FigmaAuth09AlumniIdentityScreen extends StatelessWidget {
  const FigmaAuth09AlumniIdentityScreen({super.key});
  static const screenCode = 'AUTH-09';
  static const figmaNodeId = '2481:6262';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
