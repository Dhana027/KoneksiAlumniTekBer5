import 'package:flutter/material.dart';

/// Shell navigasi contoh. Sesuaikan urutan dan item dengan Figma dan keputusan tim.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  static const _titles = <String>[
    'Beranda',
    'Direktori',
    'Job Referral',
    'Mentoring',
    'IKASI',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('TODO: sambungkan ${_titles[_selectedIndex]} ke screen fitur.'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Direktori'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Job'),
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Mentoring'),
          NavigationDestination(icon: Icon(Icons.event_outlined), label: 'IKASI'),
        ],
      ),
    );
  }
}
