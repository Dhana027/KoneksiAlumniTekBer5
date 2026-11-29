import 'package:flutter/material.dart';

/// Widget navigasi bersama; sesuaikan item dan ikon persis dengan desain final.
class KoneksiBottomNavigation extends StatelessWidget {
  const KoneksiBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Direktori'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Job'),
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Mentoring'),
          NavigationDestination(icon: Icon(Icons.event_outlined), label: 'IKASI'),
        ],
      );
}
