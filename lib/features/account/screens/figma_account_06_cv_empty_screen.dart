import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-06 — CV & Dokumen (Kosong). Pemilik fitur: sandhika.
class FigmaAccount06CvEmptyScreen extends StatelessWidget {
  const FigmaAccount06CvEmptyScreen({super.key});
  static const screenCode = 'ACC-06';
  static const figmaNodeId = '2481:7635';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
