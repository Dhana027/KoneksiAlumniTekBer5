import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// IKS-02 — Detail Aktivitas IKASI. Pemilik fitur: ary.
class FigmaIkasi02ActivityDetailScreen extends StatelessWidget {
  const FigmaIkasi02ActivityDetailScreen({super.key});
  static const screenCode = 'IKS-02';
  static const figmaNodeId = '2481:12819';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
