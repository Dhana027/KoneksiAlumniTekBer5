import 'package:flutter/material.dart';

import '../../core/figma/design_canvas.dart';
import '../../core/figma/design_node.dart';
import 'app_state.dart';

class FigmaScope extends InheritedNotifier<AppState> {
  final AppState state;
  final NodeAction onAction;
  final Future<void> Function(String, DesignNode) onPick;
  const FigmaScope({
    super.key,
    required this.state,
    required this.onAction,
    required this.onPick,
    required super.child,
  }) : super(notifier: state);
  static FigmaScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FigmaScope>()!;
}

class FeatureScreen extends StatefulWidget {
  final String screenCode;
  const FeatureScreen({super.key, required this.screenCode});
  @override
  State<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends State<FeatureScreen> {
  bool selected = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!selected) {
      selected = true;
      final scope = FigmaScope.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) scope.state.go(widget.screenCode);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = FigmaScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: DesignCanvas(
          state: scope.state,
          onAction: scope.onAction,
          onPick: scope.onPick,
        ),
      ),
    );
  }
}
