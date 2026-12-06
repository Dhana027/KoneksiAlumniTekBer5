import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-02 — Informasi Pribadi. Pemilik fitur: sandhika.
class FigmaAccount02PersonalInfoScreen extends StatelessWidget {
  const FigmaAccount02PersonalInfoScreen({super.key});
  static const screenCode = 'ACC-02';
  static const figmaNodeId = '2481:7227';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
