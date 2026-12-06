import 'package:flutter/widgets.dart';

import 'progress/feature_screen.dart';

/// Bottom navigation is provided once by the shared Figma canvas.
class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key});
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: 'HOME-01');
}
