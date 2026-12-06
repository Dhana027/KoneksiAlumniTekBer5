import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// PRT-01 — Daftar Portofolio. Pemilik fitur: tazkia.
class FigmaPortfolio01ListScreen extends StatelessWidget {
  const FigmaPortfolio01ListScreen({super.key});
  static const screenCode = 'PRT-01';
  static const figmaNodeId = '2481:10181';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
