import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/home_01_dashboard_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/ikasi_01_activity_list_screen.dart';

/// Shell navigasi utama aplikasi KonekSI.
/// Pemilik integrasi: Ary (navigasi utama). Tab lain diarahkan ke entry route
/// fitur masing-masing agar pemilik fitur bisa menghubungkan implementasinya.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const Home01DashboardScreen(),
      const _FeatureEntryPage(
        title: 'Direktori',
        description: 'Cari dan jelajahi direktori alumni/mahasiswa.',
        icon: Icons.people_outline,
        routeName: '/directory/dir_03',
        buttonLabel: 'Buka Direktori',
      ),
      const _FeatureEntryPage(
        title: 'Job Referral',
        description: 'Lihat lowongan dan kelola referral karier.',
        icon: Icons.work_outline,
        routeName: '/job_referral/job_01',
        buttonLabel: 'Buka Job Referral',
      ),
      const _FeatureEntryPage(
        title: 'Mentoring',
        description: 'Temukan mentor dan kelola permintaan mentoring.',
        icon: Icons.school_outlined,
        routeName: '/mentoring/men_01',
        buttonLabel: 'Buka Mentoring',
      ),
      const Ikasi01ActivityListScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Direktori'),
          NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Job'),
          NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school),
              label: 'Mentoring'),
          NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'IKASI'),
        ],
      ),
    );
  }
}

class _FeatureEntryPage extends StatelessWidget {
  const _FeatureEntryPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.routeName,
    required this.buttonLabel,
  });

  final String title;
  final String description;
  final IconData icon;
  final String routeName;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: const Color(0xFFE6F4F1),
                  child: Icon(icon, color: AppColors.primary, size: 36),
                ),
                const SizedBox(height: 16),
                Text(title,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Text(description,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: AppColors.textSecondary, height: 1.4)),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, routeName),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(buttonLabel),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Halaman ini adalah entry point navigasi. Detail implementasi fitur dikerjakan oleh pemilik fitur masing-masing.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


