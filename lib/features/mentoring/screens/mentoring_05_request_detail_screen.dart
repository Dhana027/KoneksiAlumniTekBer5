import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../data/mentoring_repository.dart';
import '../models/mentoring_request.dart';
import '../widgets/mentoring_widgets.dart';

/// MEN-05 — Detail / Status Mentoring.
/// Figma node: 2481:11455.
///
/// Argument route: id pengajuan ([String]) atau [MentoringRequest].
/// Semua perubahan status lewat RPC `respond_mentoring`:
/// - mahasiswa : cancel (pending/accepted)
/// - mentor    : accept/reject (pending), set_meeting (accepted),
///               complete (accepted & sesi sudah lewat), cancel
class Mentoring05RequestDetailScreen extends StatefulWidget {
  const Mentoring05RequestDetailScreen({
    super.key,
    this.requestId,
    this.repository,
  });

  static const String screenCode = 'MEN-05';
  static const String figmaNodeId = '2481:11455';

  final String? requestId;
  final MentoringRepository? repository;

  @override
  State<Mentoring05RequestDetailScreen> createState() =>
      _Mentoring05RequestDetailScreenState();
}

class _Mentoring05RequestDetailScreenState
    extends State<Mentoring05RequestDetailScreen> {
  late final MentoringRepository _repository;

  String? _requestId;
  MentoringRequest? _request;
  bool _isLoading = true;
  bool _isActing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MentoringRepository();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestId != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    _requestId =
        widget.requestId ??
        (arg is String ? arg : (arg is MentoringRequest ? arg.id : null));
    if (_requestId == null) {
      _isLoading = false;
      _errorMessage = 'Pengajuan tidak ditemukan.';
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final request = await _repository.fetchRequestDetail(_requestId!);
      if (!mounted) return;
      setState(() {
        _request = request;
        _errorMessage = request == null
            ? 'Pengajuan tidak ditemukan atau kamu tidak punya akses.'
            : null;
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

  Future<void> _runAction(
    String action, {
    String? note,
    DateTime? start,
    DateTime? end,
    String? meetingUrl,
    required String successMessage,
  }) async {
    setState(() => _isActing = true);
    try {
      await _repository.respondMentoring(
        requestId: _requestId!,
        action: action,
        note: note,
        start: start,
        end: end,
        meetingUrl: meetingUrl,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
      await _load();
    } on MentoringException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isActing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Aksi
  // ---------------------------------------------------------------------------

  Future<void> _onCancel() async {
    final note = await _showNoteDialog(
      title: 'Batalkan sesi mentoring?',
      message: 'Pihak lain akan mendapat notifikasi pembatalan.',
      hint: 'Alasan pembatalan (opsional)',
      confirmLabel: 'Batalkan Sesi',
      destructive: true,
    );
    if (note == null) return;
    await _runAction('cancel', note: note, successMessage: 'Sesi dibatalkan.');
  }

  Future<void> _onReject() async {
    final note = await _showNoteDialog(
      title: 'Tolak pengajuan?',
      message: 'Beri alasan singkat agar mahasiswa bisa menyesuaikan.',
      hint: 'Alasan penolakan (opsional)',
      confirmLabel: 'Tolak',
      destructive: true,
    );
    if (note == null) return;
    await _runAction(
      'reject',
      note: note,
      successMessage: 'Pengajuan ditolak.',
    );
  }

  Future<void> _onAccept() async {
    final request = _request!;
    final result = await showModalBottomSheet<_AcceptResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AcceptSheet(
        initialStart: request.proposedStart,
        initialEnd: request.proposedEnd,
        // Slot dari mentor tidak boleh diubah waktunya (dicek di RPC).
        lockTime: request.slotId != null,
      ),
    );
    if (result == null) return;
    // Kalau pakai slot, kirim null agar RPC memakai waktu slot apa adanya.
    final useSlot = request.slotId != null;
    await _runAction(
      'accept',
      start: useSlot ? null : result.start,
      end: useSlot ? null : result.end,
      meetingUrl: result.meetingUrl,
      note: result.note,
      successMessage: 'Pengajuan diterima.',
    );
  }

  Future<void> _onSetMeeting() async {
    final request = _request!;
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _MeetingSheet(
        initialUrl: request.meetingUrl ?? '',
        initialNotes: request.meetingNotes ?? '',
      ),
    );
    if (result == null) return;
    await _runAction(
      'set_meeting',
      meetingUrl: result.$1,
      note: result.$2,
      successMessage: 'Informasi pertemuan diperbarui.',
    );
  }

  Future<void> _onComplete() async {
    final note = await _showNoteDialog(
      title: 'Tandai sesi selesai?',
      message: 'Tambahkan catatan atau ringkasan sesi untuk mahasiswa.',
      hint: 'Catatan sesi (opsional)',
      confirmLabel: 'Tandai Selesai',
    );
    if (note == null) return;
    await _runAction(
      'complete',
      note: note,
      successMessage: 'Sesi ditandai selesai.',
    );
  }

  /// Mengembalikan isi catatan ('' jika kosong), atau null bila dibatalkan.
  Future<String?> _showNoteDialog({
    required String title,
    required String message,
    required String hint,
    required String confirmLabel,
    bool destructive = false,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: GoogleFonts.workSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: GoogleFonts.workSans(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              style: GoogleFonts.workSans(fontSize: 14),
              decoration: mentoringInputDecoration(hint),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kembali'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: destructive
                  ? AppColors.error
                  : AppColors.primary,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MentoringSubAppBar(title: 'Detail Mentoring'),
      body: _buildBody(),
      bottomNavigationBar: _request == null ? null : _buildActions(_request!),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _request == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null || _request == null) {
      return MentoringMessage(
        icon: Icons.error_outline,
        title: 'Detail tidak dapat dimuat',
        message: _errorMessage ?? 'Pengajuan tidak ditemukan.',
        actionLabel: _requestId == null ? null : 'Coba lagi',
        onAction: _requestId == null ? null : _load,
      );
    }
    final r = _request!;
    final me = _repository.currentUserId;
    final asMentor = r.isMentor(me);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildStatusBanner(r, asMentor),
          const SizedBox(height: 16),
          MentoringSectionCard(
            title: asMentor ? 'Mahasiswa' : 'Mentor',
            child: Row(
              children: [
                MentorAvatar(initials: _initials(r.otherPartyName), size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    r.otherPartyName ?? (asMentor ? 'Mahasiswa' : 'Mentor'),
                    style: GoogleFonts.workSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MentoringSectionCard(
            title: 'Jadwal Sesi',
            child: Column(
              children: [
                if (r.confirmedStart != null)
                  MentoringInfoRow(
                    icon: Icons.event_available,
                    label: 'Jadwal terkonfirmasi',
                    value: formatMentoringRange(
                      r.confirmedStart,
                      r.confirmedEnd,
                    ),
                  ),
                MentoringInfoRow(
                  icon: Icons.schedule,
                  label: r.slotId != null
                      ? 'Slot mentor dipilih'
                      : 'Waktu diusulkan',
                  value: r.proposedStart == null
                      ? 'Didiskusikan lewat catatan ketersediaan'
                      : formatMentoringRange(r.proposedStart, r.proposedEnd),
                ),
                if (r.availabilityNotes.isNotEmpty)
                  MentoringInfoRow(
                    icon: Icons.notes,
                    label: 'Catatan ketersediaan',
                    value: r.availabilityNotes,
                  ),
                _buildMeetingLink(r),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MentoringSectionCard(
            title: 'Detail Pengajuan',
            child: Column(
              children: [
                MentoringInfoRow(
                  icon: Icons.flag_outlined,
                  label: 'Tujuan',
                  value: r.goals,
                ),
                if (r.preparation.isNotEmpty)
                  MentoringInfoRow(
                    icon: Icons.checklist,
                    label: 'Persiapan',
                    value: r.preparation,
                  ),
                if (r.meetingNotes?.trim().isNotEmpty == true)
                  MentoringInfoRow(
                    icon: Icons.sticky_note_2_outlined,
                    label: 'Catatan pertemuan',
                    value: r.meetingNotes!,
                  ),
                if (r.responseNote?.trim().isNotEmpty == true)
                  MentoringInfoRow(
                    icon: Icons.chat_bubble_outline,
                    label: 'Catatan respons',
                    value: r.responseNote!,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MentoringSectionCard(
            title: 'Riwayat',
            child: Column(
              children: [
                _TimelineRow(
                  label: 'Pengajuan dibuat',
                  time: r.createdAt,
                  done: true,
                ),
                _TimelineRow(
                  label: r.status == MentoringStatus.pending
                      ? 'Menunggu respons mentor'
                      : 'Status: ${r.status.label}',
                  time: r.respondedAt,
                  done: r.status != MentoringStatus.pending,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(MentoringRequest r, bool asMentor) {
    final text = switch (r.status) {
      MentoringStatus.pending =>
        asMentor
            ? 'Mahasiswa menunggu responsmu. Terima atau tolak pengajuan ini.'
            : 'Pengajuanmu sedang ditinjau mentor.',
      MentoringStatus.accepted =>
        asMentor
            ? 'Sesi sudah diterima. Pastikan tautan pertemuan sudah diisi.'
            : 'Pengajuanmu diterima! Cek jadwal dan tautan pertemuan di bawah.',
      MentoringStatus.rejected => 'Pengajuan ini ditolak oleh mentor.',
      MentoringStatus.cancelled => 'Sesi ini sudah dibatalkan.',
      MentoringStatus.completed => 'Sesi mentoring sudah selesai.',
    };
    return MentoringSectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MentoringStatusChip(status: r.status),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: GoogleFonts.workSans(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildMeetingLink(MentoringRequest r) {
    final url = r.meetingUrl?.trim() ?? '';
    if (url.isEmpty) {
      if (r.status != MentoringStatus.accepted) return const SizedBox.shrink();
      return const MentoringInfoRow(
        icon: Icons.link,
        label: 'Tautan pertemuan',
        value: 'Belum diisi mentor',
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.link, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tautan pertemuan',
                  style: GoogleFonts.workSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  url,
                  style: GoogleFonts.workSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Salin tautan',
            icon: const Icon(Icons.copy, size: 18, color: AppColors.primary),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: url));
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Tautan disalin.')));
            },
          ),
        ],
      ),
    );
  }

  Widget? _buildActions(MentoringRequest r) {
    final me = _repository.currentUserId;
    final asMentor = r.isMentor(me);
    final buttons = <Widget>[];

    final sessionOver =
        r.confirmedEnd != null && r.confirmedEnd!.isBefore(DateTime.now());

    if (asMentor && r.status == MentoringStatus.pending) {
      buttons.add(
        Row(
          children: [
            Expanded(child: _outlined('Tolak', _onReject, destructive: true)),
            const SizedBox(width: 12),
            Expanded(child: _filled('Terima', _onAccept)),
          ],
        ),
      );
    } else if (asMentor && r.status == MentoringStatus.accepted) {
      if (sessionOver) {
        buttons.add(_filled('Tandai Selesai', _onComplete));
      } else {
        buttons.add(
          _filled(
            (r.meetingUrl ?? '').isEmpty
                ? 'Isi Tautan Pertemuan'
                : 'Ubah Info Pertemuan',
            _onSetMeeting,
          ),
        );
      }
      buttons.add(const SizedBox(height: 8));
      buttons.add(_outlined('Batalkan Sesi', _onCancel, destructive: true));
    } else if (!asMentor &&
        (r.status == MentoringStatus.pending ||
            r.status == MentoringStatus.accepted)) {
      buttons.add(
        _outlined(
          r.status == MentoringStatus.pending
              ? 'Batalkan Pengajuan'
              : 'Batalkan Sesi',
          _onCancel,
          destructive: true,
        ),
      );
    }

    if (buttons.isEmpty) return null;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    );
  }

  Widget _filled(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _isActing ? null : onPressed,
        child: _isActing
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }

  Widget _outlined(
    String label,
    VoidCallback onPressed, {
    bool destructive = false,
  }) {
    final color = destructive ? AppColors.error : AppColors.primary;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _isActing ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.workSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }

  static String _initials(String? name) {
    final parts = (name ?? '?').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

// -----------------------------------------------------------------------------
// Komponen kecil
// -----------------------------------------------------------------------------

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.time,
    required this.done,
    this.isLast = false,
  });

  final String label;
  final DateTime? time;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: done ? AppColors.success : AppColors.textHint,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.workSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (time != null)
                  Text(
                    '${formatMentoringDate(time!)} • ${formatMentoringTime(time!)}',
                    style: GoogleFonts.workSans(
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

class _AcceptResult {
  const _AcceptResult({
    required this.start,
    required this.end,
    this.meetingUrl,
    this.note,
  });

  final DateTime start;
  final DateTime end;
  final String? meetingUrl;
  final String? note;
}

/// Bottom sheet mentor untuk menerima pengajuan: konfirmasi waktu + link.
class _AcceptSheet extends StatefulWidget {
  const _AcceptSheet({
    required this.initialStart,
    required this.initialEnd,
    required this.lockTime,
  });

  final DateTime? initialStart;
  final DateTime? initialEnd;
  final bool lockTime;

  @override
  State<_AcceptSheet> createState() => _AcceptSheetState();
}

class _AcceptSheetState extends State<_AcceptSheet> {
  DateTime? _start;
  DateTime? _end;
  final _urlController = TextEditingController();
  final _noteController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _start = widget.initialStart;
    _end = widget.initialEnd;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isStart) async {
    final picked = await pickMentoringDateTime(
      context,
      initial: isStart ? _start : (_end ?? _start),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end == null || !_end!.isAfter(picked)) {
          _end = picked.add(const Duration(hours: 1));
        }
      } else {
        _end = picked;
      }
      _error = null;
    });
  }

  void _submit() {
    final url = _urlController.text.trim();
    String? error;
    if (_start == null || _end == null) {
      error = 'Isi waktu mulai dan selesai sesi.';
    } else if (!_start!.isAfter(DateTime.now())) {
      error = 'Waktu mulai harus di masa depan.';
    } else if (!_end!.isAfter(_start!)) {
      error = 'Waktu selesai harus setelah waktu mulai.';
    } else if (url.isNotEmpty &&
        !RegExp(r'^https?://', caseSensitive: false).hasMatch(url)) {
      error = 'Tautan harus diawali http:// atau https://';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(
      context,
      _AcceptResult(
        start: _start!,
        end: _end!,
        meetingUrl: url.isEmpty ? null : url,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terima Pengajuan',
              style: GoogleFonts.workSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.lockTime ? 'Waktu mengikuti slot yang dipilih mahasiswa.' : 'Konfirmasi waktu sesi. Kamu bisa menyesuaikan dari usulan mahasiswa.',
              style: GoogleFonts.workSans(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _TimeTile(
                    label: 'Mulai',
                    value: _start,
                    onTap: widget.lockTime ? null : () => _pick(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TimeTile(
                    label: 'Selesai',
                    value: _end,
                    onTap: widget.lockTime ? null : () => _pick(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              style: GoogleFonts.workSans(fontSize: 14),
              decoration: mentoringInputDecoration(
                'Tautan pertemuan (opsional), mis. https://meet.google.com/...',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 2,
              style: GoogleFonts.workSans(fontSize: 14),
              decoration: mentoringInputDecoration(
                'Pesan untuk mahasiswa (opsional)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: GoogleFonts.workSans(
                  fontSize: 12,
                  color: AppColors.error,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: const Text('Terima Pengajuan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet mentor untuk mengisi/ubah tautan dan catatan pertemuan.
class _MeetingSheet extends StatefulWidget {
  const _MeetingSheet({required this.initialUrl, required this.initialNotes});

  final String initialUrl;
  final String initialNotes;

  @override
  State<_MeetingSheet> createState() => _MeetingSheetState();
}

class _MeetingSheetState extends State<_MeetingSheet> {
  late final TextEditingController _url = TextEditingController(
    text: widget.initialUrl,
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.initialNotes,
  );
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final url = _url.text.trim();
    if (url.isNotEmpty &&
        !RegExp(r'^https?://', caseSensitive: false).hasMatch(url)) {
      setState(() => _error = 'Tautan harus diawali http:// atau https://');
      return;
    }
    Navigator.pop(context, (url, _notes.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Pertemuan',
            style: GoogleFonts.workSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            style: GoogleFonts.workSans(fontSize: 14),
            decoration: mentoringInputDecoration('https://meet.google.com/...'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            style: GoogleFonts.workSans(fontSize: 14),
            decoration: mentoringInputDecoration(
              'Catatan, mis. lokasi tatap muka atau hal yang perlu dibawa',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: GoogleFonts.workSans(fontSize: 12, color: AppColors.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Simpan')),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.label, required this.value, this.onTap});

  final String label;
  final DateTime? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: onTap == null ? AppColors.background : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.workSans(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value == null
                  ? 'Pilih waktu'
                  : '${formatMentoringDate(value!)}\n${formatMentoringTime(value!)} WIB',
              style: GoogleFonts.workSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: value == null
                    ? AppColors.textHint
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
