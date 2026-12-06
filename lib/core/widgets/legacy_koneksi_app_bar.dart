import 'package:flutter/material.dart';

class KoneksiAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KoneksiAppBar({required this.title, this.actions, super.key});
  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) =>
      AppBar(title: Text(title), actions: actions);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
