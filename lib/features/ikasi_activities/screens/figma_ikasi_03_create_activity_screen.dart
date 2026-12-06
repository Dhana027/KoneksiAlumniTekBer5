import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// IKS-03 — Buat Aktivitas IKASI. Pemilik fitur: ary.
class FigmaIkasi03CreateActivityScreen extends StatelessWidget {
  const FigmaIkasi03CreateActivityScreen({super.key});
  static const screenCode = 'IKS-03';
  static const figmaNodeId = '2481:12956';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
