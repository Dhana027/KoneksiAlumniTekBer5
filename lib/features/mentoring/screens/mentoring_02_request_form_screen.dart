import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../data/mentoring_repository.dart';
import '../models/mentor.dart';
import '../models/mentor_slot.dart';
import '../models/mentoring_request.dart';
import '../widgets/mentoring_widgets.dart';

/// Cara mahasiswa menentukan jadwal.
enum _ScheduleMode { slot, propose, discuss }

/// MEN-02 — Formulir Pengajuan Mentoring.
/// Figma node: 2481:11072.
///
/// Argument route: [Mentor] (dikirim dari MEN-01).
class Mentoring02RequestFormScreen extends StatefulWidget {
  const Mentoring02RequestFormScreen({super.key, this.mentor, this.repository});

  static const String screenCode = 'MEN-02';
  static const String figmaNodeId = '2481:11072';

  /// Bisa diisi langsung; kalau null diambil dari argument route.
  final Mentor? mentor;
  final MentoringRepository? repository;

  @override
  State<Mentoring02RequestFormScreen> createState() =>
      _Mentoring02RequestFormScreenState();
}

class _Mentoring02RequestFormScreenState
    extends State<Mentoring02RequestFormScreen> {
  static const int _goalsMax = 3000;

  late final MentoringRepository _repository;
  final _formKey = GlobalKey<FormState>();
  final _goalsController = TextEditingController();
  final _preparationController = TextEditingController();
  final _availabilityController = TextEditingController();

  Mentor? _mentor;
  List<MentorSlot> _slots = const [];
  bool _loadingSlots = true;
  String? _slotError;

  _ScheduleMode _mode = _ScheduleMode.slot;
  MentorSlot? _selectedSlot;
  DateTime? _proposedStart;
  DateTime? _proposedEnd;
  String? _scheduleError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MentoringRepository();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mentor != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    _mentor = widget.mentor ?? (arg is Mentor ? arg : null);
    if (_mentor != null) _loadSlots();
  }

  @override
  void dispose() {
    _goalsController.dispose();
    _preparationController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  Future<void> _loadSlots() async {
    setState(() {
      _loadingSlots = true;
      _slotError = null;
    });
    try {
      final slots = await _repository.fetchOpenSlots(_mentor!.id);
      if (!mounted) return;
      setState(() {
        _slots = slots;
        _loadingSlots = false;
        // Kalau mentor tidak punya slot, langsung arahkan ke usulan waktu.
        if (slots.isEmpty && _mode == _ScheduleMode.slot) {
          _mode = _ScheduleMode.propose;
        }
      });
    } on MentoringException catch (e) {
      if (!mounted) return;
      setState(() {
        _slotError = e.message;
        _loadingSlots = false;
        if (_mode == _ScheduleMode.slot) _mode = _ScheduleMode.propose;
      });
    }
  }

  Future<void> _pickStart() async {
    final picked = await pickMentoringDateTime(
      context,
      initial: _proposedStart,
    );
    if (picked == null) return;
    setState(() {
      _proposedStart = picked;
      // Default durasi 1 jam bila waktu selesai belum diisi/tidak valid.
      if (_proposedEnd == null || !_proposedEnd!.isAfter(picked)) {
        _proposedEnd = picked.add(const Duration(hours: 1));
      }
      _scheduleError = null;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await pickMentoringDateTime(
      context,
      initial: _proposedEnd ?? _proposedStart,
    );
    if (picked == null) return;
    setState(() {
      _proposedEnd = picked;
      _scheduleError = null;
    });
  }

  /// Validasi jadwal sesuai aturan RPC `request_mentoring`.
  String? _validateSchedule() {
    switch (_mode) {
      case _ScheduleMode.slot:
        if (_selectedSlot == null) return 'Pilih salah satu jadwal mentor.';
      case _ScheduleMode.propose:
        if (_proposedStart == null || _proposedEnd == null) {
          return 'Isi waktu mulai dan waktu selesai.';
        }
        if (!_proposedStart!.isAfter(DateTime.now())) {
          return 'Waktu mulai harus di masa depan.';
        }
        if (!_proposedEnd!.isAfter(_proposedStart!)) {
          return 'Waktu selesai harus setelah waktu mulai.';
        }
      case _ScheduleMode.discuss:
        if (_availabilityController.text.trim().isEmpty) {
          return 'Tuliskan waktu luangmu di catatan ketersediaan.';
        }
    }
    return null;
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    final scheduleError = _validateSchedule();
    setState(() => _scheduleError = scheduleError);
    if (!formOk || scheduleError != null) return;

    setState(() => _submitting = true);
    final mentor = _mentor!;
    try {
      final requestId = await _repository.requestMentoring(
        mentorId: mentor.id,
        goals: _goalsController.text,
        preparation: _preparationController.text,
        availabilityNotes: _availabilityController.text,
        slotId: _mode == _ScheduleMode.slot ? _selectedSlot?.id : null,
        proposedStart: _mode == _ScheduleMode.propose ? _proposedStart : null,
        proposedEnd: _mode == _ScheduleMode.propose ? _proposedEnd : null,
      );
      if (!mounted) return;
      final (start, end) = switch (_mode) {
        _ScheduleMode.slot => (_selectedSlot?.startsAt, _selectedSlot?.endsAt),
        _ScheduleMode.propose => (_proposedStart, _proposedEnd),
        _ScheduleMode.discuss => (null, null),
      };
      Navigator.of(context).pushReplacementNamed(
        MentoringRoutes.confirmation,
        arguments: MentoringConfirmationArgs(
          requestId: requestId,
          mentor: mentor,
          goals: _goalsController.text.trim(),
          start: start,
          end: end,
        ),
      );
    } on MentoringException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mentor = _mentor;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MentoringSubAppBar(title: 'Ajukan Mentoring'),
      body: mentor == null
          ? const MentoringMessage(
              icon: Icons.person_off_outlined,
              title: 'Mentor belum dipilih',
              message: 'Buka formulir ini dari daftar mentor di Mentoring Hub.',
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _MentorSummary(mentor: mentor),
                  const SizedBox(height: 16),
                  _buildGoalsSection(),
                  const SizedBox(height: 16),
                  _buildScheduleSection(),
                  const SizedBox(height: 16),
                  _buildNotesSection(),
                ],
              ),
            ),
      bottomNavigationBar: mentor == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                child: FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim Pengajuan'),
                ),
              ),
            ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.error),
              ),
          ],
        ),
        style: GoogleFonts.workSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  Widget _buildGoalsSection() {
    return MentoringSectionCard(
      title: 'Tujuan Mentoring',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Apa yang ingin kamu capai dari sesi ini?', required: true),
          TextFormField(
            controller: _goalsController,
            maxLines: 5,
            minLines: 4,
            maxLength: _goalsMax,
            style: GoogleFonts.workSans(fontSize: 14),
            decoration: mentoringInputDecoration(
              'Contoh: Ingin review CV dan strategi melamar posisi '
              'Business Analyst di startup.',
            ),
            validator: (v) {
              final text = v?.trim() ?? '';
              if (text.isEmpty) return 'Tujuan mentoring wajib diisi.';
              if (text.length > _goalsMax) {
                return 'Maksimal $_goalsMax karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          _label('Persiapan yang sudah kamu lakukan'),
          TextFormField(
            controller: _preparationController,
            maxLines: 3,
            style: GoogleFonts.workSans(fontSize: 14),
            decoration: mentoringInputDecoration(
              'Contoh: Sudah menyiapkan CV versi terbaru dan daftar pertanyaan.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSection() {
    return MentoringSectionCard(
      title: 'Jadwal Sesi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _modeOption(
            _ScheduleMode.slot,
            'Pilih jadwal mentor',
            _slots.isEmpty && !_loadingSlots
                ? 'Mentor belum membuka jadwal'
                : 'Jadwal yang disediakan mentor',
            enabled: _slots.isNotEmpty,
          ),
          if (_mode == _ScheduleMode.slot) _buildSlotList(),
          _modeOption(
            _ScheduleMode.propose,
            'Usulkan waktu sendiri',
            'Mentor akan mengonfirmasi waktunya',
          ),
          if (_mode == _ScheduleMode.propose) _buildProposeFields(),
          _modeOption(
            _ScheduleMode.discuss,
            'Diskusikan dulu',
            'Tulis waktu luangmu di catatan ketersediaan',
          ),
          if (_slotError != null) ...[
            const SizedBox(height: 8),
            Text(
              _slotError!,
              style: GoogleFonts.workSans(
                fontSize: 12,
                color: AppColors.warning,
              ),
            ),
          ],
          if (_scheduleError != null) ...[
            const SizedBox(height: 8),
            Text(
              _scheduleError!,
              style: GoogleFonts.workSans(fontSize: 12, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _modeOption(
    _ScheduleMode mode,
    String title,
    String subtitle, {
    bool enabled = true,
  }) {
    final selected = _mode == mode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: enabled
            ? () => setState(() {
                _mode = mode;
                _scheduleError = null;
              })
            : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightBlue2 : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 20,
                color: enabled ? AppColors.primary : AppColors.textHint,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.workSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
                    Text(
                      subtitle,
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
        ),
      ),
    );
  }

  Widget _buildSlotList() {
    if (_loadingSlots) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Column(
        children: [
          for (final slot in _slots)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() {
                  _selectedSlot = slot;
                  _scheduleError = null;
                }),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedSlot?.id == slot.id
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedSlot?.id == slot.id
                            ? Icons.check_circle
                            : Icons.schedule,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatMentoringRange(slot.startsAt, slot.endsAt),
                          style: GoogleFonts.workSans(fontSize: 13),
                        ),
                      ),
                      TopicChip(label: slot.meetingModeLabel),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProposeFields() {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: _DateTimeBox(
              label: 'Mulai',
              value: _proposedStart,
              onTap: _pickStart,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _DateTimeBox(
              label: 'Selesai',
              value: _proposedEnd,
              onTap: _pickEnd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return MentoringSectionCard(
      title: 'Catatan Ketersediaan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(
            'Waktu luang atau preferensi pertemuan',
            required: _mode == _ScheduleMode.discuss,
          ),
          TextFormField(
            controller: _availabilityController,
            maxLines: 3,
            style: GoogleFonts.workSans(fontSize: 14),
            onChanged: (_) {
              if (_scheduleError != null) setState(() => _scheduleError = null);
            },
            decoration: mentoringInputDecoration(
              'Contoh: Kosong Selasa & Kamis setelah 16.00, prefer Google Meet.',
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorSummary extends StatelessWidget {
  const _MentorSummary({required this.mentor});

  final Mentor mentor;

  @override
  Widget build(BuildContext context) {
    return MentoringSectionCard(
      child: Row(
        children: [
          MentorAvatar(initials: mentor.initials, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mentor',
                  style: GoogleFonts.workSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  mentor.fullName,
                  style: GoogleFonts.workSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  mentor.roleLine,
                  style: GoogleFonts.workSans(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (mentor.topics.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in mentor.topics.take(3))
                        TopicChip(label: t),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTimeBox extends StatelessWidget {
  const _DateTimeBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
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
