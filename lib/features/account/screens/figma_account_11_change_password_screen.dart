import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-11 — Ubah Kata Sandi. Pemilik fitur: sandhika.
class FigmaAccount11ChangePasswordScreen extends StatelessWidget {
  const FigmaAccount11ChangePasswordScreen({super.key});
  static const screenCode = 'ACC-11';
  static const figmaNodeId = '2481:8146';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
