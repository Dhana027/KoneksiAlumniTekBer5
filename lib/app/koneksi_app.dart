import 'package:flutter/widgets.dart';

import 'progress/app_state.dart';
import 'progress/app_view.dart';

class KoneksiApp extends StatelessWidget {
  final AppState state;
  const KoneksiApp({super.key, required this.state});
  @override
  Widget build(BuildContext context) => FigmaApp(state: state);
}
