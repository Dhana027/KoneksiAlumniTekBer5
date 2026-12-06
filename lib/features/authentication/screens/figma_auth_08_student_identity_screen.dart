import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-08 — Identitas Mahasiswa. Pemilik fitur: pradhana.
class FigmaAuth08StudentIdentityScreen extends StatelessWidget {
  const FigmaAuth08StudentIdentityScreen({super.key});
  static const screenCode = 'AUTH-08';
  static const figmaNodeId = '2481:6178';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
