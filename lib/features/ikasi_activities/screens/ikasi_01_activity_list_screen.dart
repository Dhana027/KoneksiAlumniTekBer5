import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/empty_state.dart';
import 'package:fp_tekber_kel5/core/widgets/error_state.dart';
import 'package:fp_tekber_kel5/core/widgets/loading_state.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/data/ikasi_repository.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/models/activity_item.dart';

class Ikasi01ActivityListScreen extends StatefulWidget {
  const Ikasi01ActivityListScreen({super.key});

  static const String screenCode = 'IKS-01';
  static const String figmaNodeId = '2481:12619';

  @override
  State<Ikasi01ActivityListScreen> createState() =>
      _Ikasi01ActivityListScreenState();
}

class _Ikasi01ActivityListScreenState extends State<Ikasi01ActivityListScreen> {
  late final IkasiRepository _repo;
  late Future<_ActivityListData> _future;
  String _selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    _repo = IkasiRepository(SupabaseService.client);
    _future = _load();
  }

  Future<_ActivityListData> _load() async {
    final results = await Future.wait<dynamic>([
      _repo.fetchActivities(
        category: _selectedCategory == 'all' ? null : _selectedCategory,
      ),
      _repo.getMyAccountSummary(),
    ]);
    final summary = Map<String, dynamic>.from(results[1] as Map);
    final permissions = Map<String, dynamic>.from(
      (summary['permissions'] as Map?) ?? {},
    );
    final canPublish = permissions['can_publish_activities'] == true;
    final isAdmin = permissions['is_admin'] == true;
    return _ActivityListData(
      activities: List<ActivityItem>.from(results[0] as List),
      canManage: canPublish || isAdmin,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  void _onCategoryChanged(String value) {
    setState(() {
      _selectedCategory = value;
      _future = _load();
    });
  }

  Future<void> _openCreate() async {
    final created = await Navigator.pushNamed(
      context,
      '/ikasi_activities/iks_03',
    );
    if (created == true && mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kegiatan IKASI')),
      floatingActionButton: FutureBuilder<_ActivityListData>(
        future: _future,
        builder: (context, snapshot) {
          final canManage = snapshot.data?.canManage ?? false;
          if (!canManage) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            label: const Text('Buat Kegiatan'),
          );
        },
      ),
      body: Column(
        children: [
          _CategoryFilter(
            selected: _selectedCategory,
            onChanged: _onCategoryChanged,
          ),
          Expanded(
            child: FutureBuilder<_ActivityListData>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingState(message: 'Memuat kegiatan...');
                }
                if (snapshot.hasError) {
                  return ErrorState(
                    message: 'Gagal memuat kegiatan.\n${snapshot.error}',
                    onRetry: _refresh,
                  );
                }
                final data = snapshot.data!;
                if (data.activities.isEmpty) {
                  return const EmptyState(
                    message: 'Belum ada kegiatan untuk filter ini.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: data.activities.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = data.activities[index];
                      return _ActivityCard(
                        item: item,
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            '/ikasi_activities/iks_02',
                            arguments: item.id,
                          );
                          if (mounted) _refresh();
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityListData {
  const _ActivityListData({required this.activities, required this.canManage});
  final List<ActivityItem> activities;
  final bool canManage;
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = <(String, String)>[
      ('all', 'Semua'),
      ('seminar', 'Seminar'),
      ('workshop', 'Workshop'),
      ('career', 'Career'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: items.map((e) {
          final isSelected = e.$1 == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(e.$2),
              selected: isSelected,
              onSelected: (_) => onChanged(e.$1),
              selectedColor: const Color(0xFFD9EFEB),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              side: const BorderSide(color: AppColors.border),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.item, required this.onTap});
  final ActivityItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Pill(text: item.categoryLabel, color: AppColors.primary),
                  const SizedBox(width: 8),
                  _Pill(
                    text: item.statusLabel,
                    color: item.isPublished
                        ? const Color(0xFF16A34A)
                        : AppColors.textSecondary,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.description?.trim().isNotEmpty == true
                    ? item.description!.trim()
                    : 'Belum ada deskripsi.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatDate(item.startsAt),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.locationName?.trim().isNotEmpty == true
                          ? item.locationName!
                          : 'Lokasi belum ditentukan',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime? dt) {
    if (dt == null) return 'Jadwal belum ditentukan';
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final m = (local.month >= 1 && local.month <= 12)
        ? months[local.month - 1]
        : '${local.month}';
    return '${local.day} $m ${local.year}, ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
