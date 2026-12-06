import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../data/mentoring_repository.dart';
import '../models/mentoring_request.dart';
import '../widgets/mentoring_widgets.dart';

/// MEN-04 — Daftar Pengajuan Mentoring.
/// Figma node: 2481:11251.
///
/// Menampilkan pengajuan milik user: sebagai mahasiswa (yang diajukan)
/// dan sebagai mentor (yang masuk), sesuai RLS `mentoring_requests`.
class Mentoring04MyRequestsScreen extends StatefulWidget {
  const Mentoring04MyRequestsScreen({super.key, this.repository});

  static const String screenCode = 'MEN-04';
  static const String figmaNodeId = '2481:11251';

  final MentoringRepository? repository;

  @override
  State<Mentoring04MyRequestsScreen> createState() =>
      _Mentoring04MyRequestsScreenState();
}

class _Mentoring04MyRequestsScreenState
    extends State<Mentoring04MyRequestsScreen> {
  late final MentoringRepository _repository;

  List<MentoringRequest> _requests = const [];
  bool _isLoading = true;
  String? _errorMessage;

  /// null = semua status.
  MentoringStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MentoringRepository();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final requests = await _repository.fetchMyRequests();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } on MentoringException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  List<MentoringRequest> get _filtered => _statusFilter == null
      ? _requests
      : _requests.where((r) => r.status == _statusFilter).toList();

  int _count(MentoringStatus? status) => status == null
      ? _requests.length
      : _requests.where((r) => r.status == status).length;

  Future<void> _openDetail(MentoringRequest request) async {
    await Navigator.of(context).pushNamed(
      MentoringRoutes.detail,
      arguments: request.id,
    );
    // Status bisa berubah di halaman detail, jadi muat ulang.
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MentoringSubAppBar(title: 'Pengajuan Mentoring'),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: RefreshIndicator(onRefresh: _load, child: _buildList()),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    const filters = <MentoringStatus?>[
      null,
      MentoringStatus.pending,
      MentoringStatus.accepted,
      MentoringStatus.completed,
      MentoringStatus.rejected,
      MentoringStatus.cancelled,
    ];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        height: 34,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final status = filters[i];
            final active = _statusFilter == status;
            final label = status?.label ?? 'Semua';
            return ChoiceChip(
              label: Text(_isLoading ? label : '$label (${_count(status)})'),
              selected: active,
              onSelected: (_) => setState(() => _statusFilter = status),
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: active ? AppColors.primary : AppColors.border,
              ),
              labelStyle: GoogleFonts.workSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: active ? Colors.white : AppColors.textTertiary,
              ),
              shape: const StadiumBorder(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return _scrollable(
        MentoringMessage(
          icon: Icons.cloud_off_outlined,
          title: 'Gagal memuat pengajuan',
          message: _errorMessage!,
          actionLabel: 'Coba lagi',
          onAction: _load,
        ),
      );
    }
    final items = _filtered;
    if (items.isEmpty) {
      return _scrollable(
        MentoringMessage(
          icon: Icons.assignment_outlined,
          title: _requests.isEmpty
              ? 'Belum ada pengajuan'
              : 'Tidak ada pengajuan ${_statusFilter?.label.toLowerCase()}',
          message: _requests.isEmpty
              ? 'Pengajuan mentoring yang kamu kirim atau terima akan muncul di sini.'
              : 'Coba pilih status lain.',
          actionLabel: _requests.isEmpty ? 'Cari Mentor' : null,
          onAction: _requests.isEmpty
              ? () => Navigator.of(context).popUntil(
                    (r) =>
                        r.settings.name == MentoringRoutes.hub || r.isFirst,
                  )
              : null,
        ),
      );
    }
    final me = _repository.currentUserId;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _RequestCard(
        request: items[i],
        asMentor: items[i].isMentor(me),
        onTap: () => _openDetail(items[i]),
      ),
    );
  }

  /// Supaya RefreshIndicator tetap bisa ditarik walau isinya pesan kosong.
  Widget _scrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.asMentor,
    required this.onTap,
  });

  final MentoringRequest request;
  final bool asMentor;
  final VoidCallback onTap;

  String get _initials {
    final parts = (request.otherPartyName ?? '?').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MentorAvatar(initials: _initials, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.otherPartyName ?? (asMentor ? 'Mahasiswa' : 'Mentor'),
                          style: GoogleFonts.workSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          asMentor ? 'Pengajuan masuk' : 'Pengajuan ke mentor',
                          style: GoogleFonts.workSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MentoringStatusChip(status: request.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.goals,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.workSans(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    request.isScheduleConfirmed
                        ? Icons.event_available
                        : Icons.schedule,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      request.scheduleStart == null
                          ? 'Jadwal belum ditentukan'
                          : formatMentoringRange(
                              request.scheduleStart,
                              request.scheduleEnd,
                            ),
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    formatRelative(request.createdAt),
                    style: GoogleFonts.workSans(
                      fontSize: 11,
                      color: AppColors.textHint,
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
}
