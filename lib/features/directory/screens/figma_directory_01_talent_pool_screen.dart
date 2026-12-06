import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// DIR-01 — Talent Pool (Daftar Anggota). Pemilik fitur: yossi.
class FigmaDirectory01TalentPoolScreen extends StatelessWidget {
  const FigmaDirectory01TalentPoolScreen({super.key});
  static const screenCode = 'DIR-01';
  static const figmaNodeId = '2481:8445';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
