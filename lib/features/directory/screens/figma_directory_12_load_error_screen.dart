import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// DIR-12 — Gagal Memuat Direktori. Pemilik fitur: yossi.
class FigmaDirectory12LoadErrorScreen extends StatelessWidget {
  const FigmaDirectory12LoadErrorScreen({super.key});
  static const screenCode = 'DIR-12';
  static const figmaNodeId = '2481:10088';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
