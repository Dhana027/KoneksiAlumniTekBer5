import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// JOB-01 — Job Referrals (Daftar Lowongan). Pemilik fitur: dziky.
class FigmaJob01ReferralListScreen extends StatelessWidget {
  const FigmaJob01ReferralListScreen({super.key});
  static const screenCode = 'JOB-01';
  static const figmaNodeId = '2481:11641';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
