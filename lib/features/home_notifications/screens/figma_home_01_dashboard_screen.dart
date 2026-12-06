import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// HOME-01 — Beranda (Home Dashboard). Pemilik fitur: ary.
class FigmaHome01DashboardScreen extends StatelessWidget {
  const FigmaHome01DashboardScreen({super.key});
  static const screenCode = 'HOME-01';
  static const figmaNodeId = '2481:6553';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
