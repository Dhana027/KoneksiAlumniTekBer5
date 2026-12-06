import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// IKS-01 — Daftar Aktivitas IKASI. Pemilik fitur: ary.
class FigmaIkasi01ActivityListScreen extends StatelessWidget {
  const FigmaIkasi01ActivityListScreen({super.key});
  static const screenCode = 'IKS-01';
  static const figmaNodeId = '2481:12619';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
