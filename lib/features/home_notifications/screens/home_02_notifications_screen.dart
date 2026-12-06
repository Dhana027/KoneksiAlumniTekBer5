import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/empty_state.dart';
import 'package:fp_tekber_kel5/core/widgets/error_state.dart';
import 'package:fp_tekber_kel5/core/widgets/loading_state.dart';
import 'package:fp_tekber_kel5/features/home_notifications/data/home_repository.dart';
import 'package:fp_tekber_kel5/features/home_notifications/models/notification_item.dart';

class Home02NotificationsScreen extends StatefulWidget {
  const Home02NotificationsScreen({super.key});

  static const String screenCode = 'HOME-02';
  static const String figmaNodeId = '2481:6775';

  @override
  State<Home02NotificationsScreen> createState() =>
      _Home02NotificationsScreenState();
}

class _Home02NotificationsScreenState extends State<Home02NotificationsScreen> {
  late final HomeRepository _repo;
  late Future<List<NotificationItem>> _future;
  bool _markingAll = false;

  @override
  void initState() {
    super.initState();
    _repo = HomeRepository(SupabaseService.client);
    _future = _repo.fetchNotifications();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _repo.fetchNotifications();
    });
    await _future;
  }

  Future<void> _markAllRead() async {
    setState(() => _markingAll = true);
    try {
      await _repo.markAllNotificationsRead();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua notifikasi ditandai sudah dibaca.'),
        ),
      );
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menandai notifikasi: $e')));
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  Future<void> _openDetail(NotificationItem item) async {
    if (!item.isRead) {
      try {
        await _repo.markNotificationRead(item.id);
      } catch (_) {
        // Tetap buka detail meski penandaan baca gagal; user bisa coba lagi.
      }
    }
    if (!mounted) return;
    await Navigator.pushNamed(
      context,
      '/home_notifications/home_03',
      arguments: item,
    );
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          TextButton(
            onPressed: _markingAll ? null : _markAllRead,
            child: _markingAll
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Tandai semua'),
          ),
        ],
      ),
      body: FutureBuilder<List<NotificationItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Memuat notifikasi...');
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: 'Gagal memuat notifikasi.\n${snapshot.error}',
              onRetry: _refresh,
            );
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(message: 'Belum ada notifikasi.');
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return _NotificationTile(
                  item: item,
                  onTap: () => _openDetail(item),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});
  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = _iconFor(item.category, item.eventType);
    return Material(
      color: item.isRead ? AppColors.surface : const Color(0xFFF0FAF8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: item.isRead ? AppColors.border : const Color(0xFFBFE3DB),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFE6F4F1),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: item.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatTime(item.createdAt),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(String category, String eventType) {
    switch (category) {
      case 'mentoring':
        return Icons.school_outlined;
      case 'connection':
        return Icons.people_outline;
      case 'job_referral':
      case 'referral':
        return Icons.work_outline;
      case 'activity':
        return Icons.event_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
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
