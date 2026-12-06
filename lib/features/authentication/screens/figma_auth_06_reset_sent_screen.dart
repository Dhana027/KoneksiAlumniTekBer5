import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-06 — Tautan Reset Terkirim. Pemilik fitur: pradhana.
class FigmaAuth06ResetSentScreen extends StatelessWidget {
  const FigmaAuth06ResetSentScreen({super.key});
  static const screenCode = 'AUTH-06';
  static const figmaNodeId = '2481:6067';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
