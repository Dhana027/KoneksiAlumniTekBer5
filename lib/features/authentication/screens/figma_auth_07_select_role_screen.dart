import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-07 — Pilih Peran. Pemilik fitur: pradhana.
class FigmaAuth07SelectRoleScreen extends StatelessWidget {
  const FigmaAuth07SelectRoleScreen({super.key});
  static const screenCode = 'AUTH-07';
  static const figmaNodeId = '2481:6101';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
