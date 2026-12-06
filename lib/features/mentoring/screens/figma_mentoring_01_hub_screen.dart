import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// MEN-01 — Mentoring Hub (Daftar Mentor). Pemilik fitur: ruminureast.
class FigmaMentoring01HubScreen extends StatelessWidget {
  const FigmaMentoring01HubScreen({super.key});
  static const screenCode = 'MEN-01';
  static const figmaNodeId = '2481:10881';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
