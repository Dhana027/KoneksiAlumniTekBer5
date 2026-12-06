import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-05 — Pendidikan & Karier (Mahasiswa). Pemilik fitur: sandhika.
class FigmaAccount05StudentEducationCareerScreen extends StatelessWidget {
  const FigmaAccount05StudentEducationCareerScreen({super.key});
  static const screenCode = 'ACC-05';
  static const figmaNodeId = '2481:7544';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
