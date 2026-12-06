import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/error_state.dart';
import 'package:fp_tekber_kel5/core/widgets/loading_state.dart';
import 'package:fp_tekber_kel5/features/home_notifications/data/home_repository.dart';

class Home01DashboardScreen extends StatefulWidget {
  const Home01DashboardScreen({super.key});

  static const String screenCode = 'HOME-01';
  static const String figmaNodeId = '2481:6553';

  @override
  State<Home01DashboardScreen> createState() => _Home01DashboardScreenState();
}

class _Home01DashboardScreenState extends State<Home01DashboardScreen> {
  late final HomeRepository _repo;
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _repo = HomeRepository(SupabaseService.client);
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final results = await Future.wait<dynamic>([
      _repo.getMyAccountSummary(),
      _repo.countMembers(),
      _repo.countPublishedJobs(),
      _repo.countMentors(),
      _repo.countPublishedActivities(),
      _repo.fetchPublishedActivities(limit: 3),
      _repo.fetchJobDirectory(limit: 3),
      _repo.fetchMentorDirectory(limit: 3),
      _repo.fetchUnreadNotificationCount(),
    ]);

    final summary = Map<String, dynamic>.from(results[0] as Map);
    final profile = Map<String, dynamic>.from(
      (summary['profile'] as Map?) ?? {},
    );
    return _DashboardData(
      fullName: (profile['full_name'] ?? 'Pengguna') as String,
      role: (profile['role'] ?? profile['account_type'] ?? '-') as String,
      memberCount: results[1] as int,
      jobCount: results[2] as int,
      mentorCount: results[3] as int,
      activityCount: results[4] as int,
      activities: List<Map<String, dynamic>>.from(results[5] as List),
      jobs: List<Map<String, dynamic>>.from(results[6] as List),
      mentors: List<Map<String, dynamic>>.from(results[7] as List),
      unreadNotifications: results[8] as int,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KonekSI'),
        actions: [
          FutureBuilder<_DashboardData>(
            future: _future,
            builder: (context, snapshot) {
              final unread = snapshot.data?.unreadNotifications ?? 0;
              return IconButton(
                tooltip: 'Notifikasi',
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    '/home_notifications/home_02',
                  );
                  if (mounted) _refresh();
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined),
                    if (unread > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            unread > 99 ? '99+' : '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Memuat beranda...');
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: 'Gagal memuat beranda.\n${snapshot.error}',
              onRetry: _refresh,
            );
          }
          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _GreetingCard(name: data.fullName, role: data.role),
                const SizedBox(height: 16),
                Text(
                  'Ringkasan',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StatCard(
                      label: 'Anggota',
                      value: data.memberCount,
                      icon: Icons.people_outline,
                    ),
                    _StatCard(
                      label: 'Lowongan',
                      value: data.jobCount,
                      icon: Icons.work_outline,
                    ),
                    _StatCard(
                      label: 'Mentor',
                      value: data.mentorCount,
                      icon: Icons.school_outlined,
                    ),
                    _StatCard(
                      label: 'Kegiatan',
                      value: data.activityCount,
                      icon: Icons.event_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: 'Kegiatan IKASI',
                  actionLabel: 'Lihat semua',
                  onAction: () =>
                      Navigator.pushNamed(context, '/ikasi_activities/iks_01'),
                ),
                const SizedBox(height: 8),
                if (data.activities.isEmpty)
                  const _EmptyHint('Belum ada kegiatan yang dipublikasikan.')
                else
                  ...data.activities.map(
                    (a) => _ActivityPreview(
                      title: (a['title'] ?? '-') as String,
                      category: (a['category'] ?? '-') as String,
                      location: (a['location'] ?? '-') as String,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/ikasi_activities/iks_02',
                        arguments: a['id'],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _SectionHeader(
                  title: 'Lowongan Terbaru',
                  actionLabel: 'Lihat semua',
                  onAction: () =>
                      Navigator.pushNamed(context, '/job_referral/job_01'),
                ),
                const SizedBox(height: 8),
                if (data.jobs.isEmpty)
                  const _EmptyHint('Belum ada lowongan yang dipublikasikan.')
                else
                  ...data.jobs.map(
                    (j) => _SimpleListTile(
                      icon: Icons.work_outline,
                      title: (j['title'] ?? '-') as String,
                      subtitle:
                          '${j['company'] ?? '-'} â€¢ ${j['location'] ?? '-'}',
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/job_referral/job_02',
                        arguments: j['id'],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _SectionHeader(
                  title: 'Mentor Tersedia',
                  actionLabel: 'Lihat semua',
                  onAction: () =>
                      Navigator.pushNamed(context, '/mentoring/men_01'),
                ),
                const SizedBox(height: 8),
                if (data.mentors.isEmpty)
                  const _EmptyHint('Belum ada mentor yang tersedia.')
                else
                  ...data.mentors.map(
                    (m) => _SimpleListTile(
                      icon: Icons.person_outline,
                      title: (m['full_name'] ?? '-') as String,
                      subtitle:
                          (m['headline'] ?? m['company'] ?? 'Mentor alumni')
                              as String,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/directory/dir_10',
                        arguments: m['id'],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.fullName,
    required this.role,
    required this.memberCount,
    required this.jobCount,
    required this.mentorCount,
    required this.activityCount,
    required this.activities,
    required this.jobs,
    required this.mentors,
    required this.unreadNotifications,
  });

  final String fullName;
  final String role;
  final int memberCount;
  final int jobCount;
  final int mentorCount;
  final int activityCount;
  final List<Map<String, dynamic>> activities;
  final List<Map<String, dynamic>> jobs;
  final List<Map<String, dynamic>> mentors;
  final int unreadNotifications;
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.name, required this.role});
  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $name',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Selamat datang di KonekSI Alumni â€¢ ${_roleLabel(role)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _roleLabel(String role) {
    switch (role) {
      case 'mahasiswa':
        return 'Mahasiswa';
      case 'alumni':
        return 'Alumni';
      case 'admin':
        return 'Admin';
      default:
        return role;
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

class _ActivityPreview extends StatelessWidget {
  const _ActivityPreview({
    required this.title,
    required this.category,
    required this.location,
    required this.onTap,
  });
  final String title;
  final String category;
  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE6F4F1),
          child: Icon(Icons.event, color: AppColors.primary),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '$category â€¢ $location',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _SimpleListTile extends StatelessWidget {
  const _SimpleListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6F4F1),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
