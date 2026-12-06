import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// PRT-03 — Tambah Portofolio. Pemilik fitur: tazkia.
class FigmaPortfolio03CreateScreen extends StatelessWidget {
  const FigmaPortfolio03CreateScreen({super.key});
  static const screenCode = 'PRT-03';
  static const figmaNodeId = '2481:10481';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
