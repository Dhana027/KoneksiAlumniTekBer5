import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/error_state.dart';
import 'package:fp_tekber_kel5/core/widgets/loading_state.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/data/ikasi_repository.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/models/activity_item.dart';

class Ikasi02ActivityDetailScreen extends StatefulWidget {
  const Ikasi02ActivityDetailScreen({super.key});

  static const String screenCode = 'IKS-02';
  static const String figmaNodeId = '2481:12819';

  @override
  State<Ikasi02ActivityDetailScreen> createState() =>
      _Ikasi02ActivityDetailScreenState();
}

class _Ikasi02ActivityDetailScreenState
    extends State<Ikasi02ActivityDetailScreen> {
  late final IkasiRepository _repo;
  Future<_ActivityDetailData>? _future;
  String? _activityId;

  @override
  void initState() {
    super.initState();
    _repo = IkasiRepository(SupabaseService.client);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) {
      _activityId = arg;
    } else if (arg is ActivityItem) {
      _activityId = arg.id;
    }
    _future = _load();
  }

  Future<_ActivityDetailData> _load() async {
    final id = _activityId;
    if (id == null || id.isEmpty) {
      throw Exception(
        'ID kegiatan tidak ditemukan. Buka layar ini dari daftar kegiatan.',
      );
    }
    final results = await Future.wait<dynamic>([
      _repo.fetchActivityDetail(id),
      _repo.fetchActivityLinks(id),
      _repo.fetchActivityPhotos(id),
    ]);
    final photos = List<ActivityPhotoItem>.from(results[2] as List);
    final photoUrls = <String>[];
    for (final p in photos) {
      try {
        final url = await _repo.createSignedPhotoUrl(p.storagePath);
        photoUrls.add(url);
      } catch (_) {
        // Foto opsional; jangan gagalkan seluruh halaman bila satu foto gagal dimuat.
      }
    }
    return _ActivityDetailData(
      activity: results[0] as ActivityItem,
      links: List<ActivityLinkItem>.from(results[1] as List),
      photos: photos,
      photoUrls: photoUrls,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kegiatan')),
      body: FutureBuilder<_ActivityDetailData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Memuat detail kegiatan...');
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: 'Gagal memuat detail kegiatan.\n${snapshot.error}',
              onRetry: _refresh,
            );
          }
          final data = snapshot.data!;
          final item = data.activity;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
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
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _InfoTile(
                  icon: Icons.calendar_today_outlined,
                  label: 'Mulai',
                  value: _fmt(item.startsAt),
                ),
                _InfoTile(
                  icon: Icons.schedule_outlined,
                  label: 'Selesai',
                  value: _fmt(item.endsAt),
                ),
                _InfoTile(
                  icon: Icons.place_outlined,
                  label: 'Lokasi',
                  value: item.locationName?.trim().isNotEmpty == true
                      ? item.locationName!
                      : 'Belum ditentukan',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.description?.trim().isNotEmpty == true
                        ? item.description!.trim()
                        : 'Belum ada deskripsi.',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tautan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (data.links.isEmpty)
                  const _MutedBox('Belum ada tautan.')
                else
                  ...data.links.map((l) => _LinkTile(link: l)),
                if (item.registrationUrl != null &&
                    item.registrationUrl!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _ExternalLinkTile(
                    title: 'Link pendaftaran',
                    url: item.registrationUrl!.trim(),
                  ),
                ],
                const SizedBox(height: 20),
                const Text(
                  'Foto Kegiatan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (data.photoUrls.isEmpty)
                  const _MutedBox('Belum ada foto kegiatan.')
                else
                  SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.photoUrls.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final url = data.photoUrls[index];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: const Color(0xFFF1F5F9),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  color: const Color(0xFFF1F5F9),
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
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

  static String _fmt(DateTime? dt) {
    if (dt == null) return '-';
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

class _ActivityDetailData {
  const _ActivityDetailData({
    required this.activity,
    required this.links,
    required this.photos,
    required this.photoUrls,
  });
  final ActivityItem activity;
  final List<ActivityLinkItem> links;
  final List<ActivityPhotoItem> photos;
  final List<String> photoUrls;
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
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

class _MutedBox extends StatelessWidget {
  const _MutedBox(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.link});
  final ActivityLinkItem link;
  @override
  Widget build(BuildContext context) {
    return _ExternalLinkTile(title: link.title, url: link.url);
  }
}

class _ExternalLinkTile extends StatelessWidget {
  const _ExternalLinkTile({required this.title, required this.url});
  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          tooltip: 'Salin tautan',
          icon: const Icon(Icons.copy_outlined),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Tautan disalin.')));
            }
          },
        ),
      ),
    );
  }
}
