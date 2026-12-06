import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/primary_button.dart';
import 'package:fp_tekber_kel5/features/home_notifications/data/home_repository.dart';
import 'package:fp_tekber_kel5/features/home_notifications/models/notification_item.dart';

class Home03NotificationDetailScreen extends StatefulWidget {
  const Home03NotificationDetailScreen({super.key});

  static const String screenCode = 'HOME-03';
  static const String figmaNodeId = '2481:6934';

  @override
  State<Home03NotificationDetailScreen> createState() =>
      _Home03NotificationDetailScreenState();
}

class _Home03NotificationDetailScreenState
    extends State<Home03NotificationDetailScreen> {
  late final HomeRepository _repo;
  bool _submitting = false;
  String? _actionMessage;

  @override
  void initState() {
    super.initState();
    _repo = HomeRepository(SupabaseService.client);
  }

  NotificationItem _readArg(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is NotificationItem) return arg;
    // Fallback agar screen tetap bisa dibuka saat route dipanggil langsung.
    return NotificationItem(
      id: '',
      category: 'general',
      eventType: 'unknown',
      title: 'Detail Notifikasi',
      body: 'Data notifikasi tidak tersedia. Buka layar ini dari daftar notifikasi.',
      createdAt: DateTime.now(),
    );
  }

  bool _isActionable(NotificationItem item) {
    final type = (item.resourceType ?? '').toLowerCase();
    final cat = item.category.toLowerCase();
    final hasId = (item.resourceId ?? '').isNotEmpty;
    if (!hasId) return false;
    return type.contains('mentoring') ||
        type.contains('connection') ||
        type.contains('referral') ||
        cat == 'mentoring' ||
        cat == 'connection' ||
        cat == 'job_referral' ||
        cat == 'referral';
  }

  String _actionKind(NotificationItem item) {
    final type = (item.resourceType ?? '').toLowerCase();
    final cat = item.category.toLowerCase();
    if (type.contains('mentoring') || cat == 'mentoring') return 'mentoring';
    if (type.contains('connection') || cat == 'connection') return 'connection';
    if (type.contains('referral') ||
        cat == 'job_referral' ||
        cat == 'referral') {
      return 'referral';
    }
    return 'unknown';
  }

  Future<void> _respond(NotificationItem item, {required String action}) async {
    final requestId = item.resourceId;
    if (requestId == null || requestId.isEmpty) return;
    setState(() {
      _submitting = true;
      _actionMessage = null;
    });
    try {
      final kind = _actionKind(item);
      if (kind == 'mentoring') {
        await _repo.respondMentoring(requestId: requestId, action: action);
      } else if (kind == 'connection') {
        await _repo.respondConnection(requestId: requestId, action: action);
      } else if (kind == 'referral') {
        await _repo.respondReferral(requestId: requestId, action: action);
      } else {
        throw Exception('Jenis notifikasi ini tidak memiliki aksi respons.');
      }
      if (!mounted) return;
      setState(() {
        _actionMessage = action == 'accept'
            ? 'Permintaan berhasil diterima.'
            : 'Permintaan berhasil ditolak.';
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_actionMessage!)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _actionMessage = 'Gagal memproses tindakan: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_actionMessage!)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _readArg(context);
    final actionable = _isActionable(item);
    final kind = _actionKind(item);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Notifikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailHeader(item: item),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.body,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _MetaRow(label: 'Kategori', value: item.category),
          _MetaRow(label: 'Jenis event', value: item.eventType),
          _MetaRow(label: 'Tipe resource', value: item.resourceType ?? '-'),
          _MetaRow(label: 'ID resource', value: item.resourceId ?? '-'),
          _MetaRow(label: 'Waktu', value: _formatDateTime(item.createdAt)),
          const SizedBox(height: 20),
          if (actionable) ...[
            Text(
              _actionHint(kind),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Terima Permintaan',
              isLoading: _submitting,
              onPressed: _submitting
                  ? null
                  : () => _respond(item, action: 'accept'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _submitting
                    ? null
                    : () => _respond(item, action: 'reject'),
                child: const Text('Tolak Permintaan'),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Notifikasi ini bersifat informatif. Tidak ada aksi yang perlu diproses dari layar ini.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
          if (_actionMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _actionMessage!,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ],
      ),
    );
  }

  static String _actionHint(String kind) {
    switch (kind) {
      case 'mentoring':
        return 'Permintaan mentoring ini dapat Anda terima atau tolak. Tindakan akan diproses melalui RPC respond_mentoring.';
      case 'connection':
        return 'Permintaan koneksi ini dapat Anda terima atau tolak. Tindakan akan diproses melalui RPC respond_connection.';
      case 'referral':
        return 'Permintaan referral ini dapat Anda terima atau tolak. Tindakan akan diproses melalui RPC respond_referral.';
      default:
        return 'Permintaan ini dapat Anda tindak lanjuti.';
    }
  }

  static String _formatDateTime(DateTime dt) {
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

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.item});
  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xFFE6F4F1),
          child: Icon(Icons.notifications_outlined, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.isRead ? 'Sudah dibaca' : 'Belum dibaca',
                style: TextStyle(
                  color: item.isRead
                      ? AppColors.textSecondary
                      : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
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
