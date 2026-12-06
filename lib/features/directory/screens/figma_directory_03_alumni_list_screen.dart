import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// DIR-03 — Direktori Alumni (Daftar). Pemilik fitur: yossi.
class FigmaDirectory03AlumniListScreen extends StatelessWidget {
  const FigmaDirectory03AlumniListScreen({super.key});
  static const screenCode = 'DIR-03';
  static const figmaNodeId = '2481:8938';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
