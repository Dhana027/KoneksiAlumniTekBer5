import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// AUTH-03 — Login. Pemilik fitur: pradhana.
class FigmaAuth03LoginScreen extends StatelessWidget {
  const FigmaAuth03LoginScreen({super.key});
  static const screenCode = 'AUTH-03';
  static const figmaNodeId = '2481:5853';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
