import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// PRT-05 — Konfirmasi Hapus Portofolio. Pemilik fitur: tazkia.
class FigmaPortfolio05DeleteConfirmation extends StatelessWidget {
  const FigmaPortfolio05DeleteConfirmation({super.key});
  static const screenCode = 'PRT-05';
  static const figmaNodeId = '2481:10718';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
