import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// ACC-04 — Pendidikan & Karier (Alumni). Pemilik fitur: sandhika.
class FigmaAccount04AlumniEducationCareerScreen extends StatelessWidget {
  const FigmaAccount04AlumniEducationCareerScreen({super.key});
  static const screenCode = 'ACC-04';
  static const figmaNodeId = '2481:7450';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
