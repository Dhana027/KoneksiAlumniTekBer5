import 'package:flutter/material.dart';

import '../../../app/progress/app_view.dart' show FigmaActionHost;
import '../../../app/progress/feature_screen.dart';
import '../widgets/mentoring_dialogs.dart';

/// MEN-02 — Form Pengajuan Mentoring. Pemilik fitur: Ruminureast Channing.
///
/// Tampilan digambar dari `assets/design/MEN-02.json` (frame Figma
/// 2481:11072) oleh [FeatureScreen]. Isi layar:
/// - informasi mentor yang dipilih,
/// - Tujuan Mentoring (goals, topic),
/// - Pengalaman & Persiapan (preparation, unggah CV opsional),
/// - Ketersediaan Waktu: chip slot mentor dari `mentor_slots` atau
///   "Usulkan waktu lain", plus catatan ketersediaan.
///
/// Logika tombol layar ini ada di [FormPengajuanMentoringActions] di bawah.
class FormPengajuanMentoringScreen extends StatelessWidget {
  const FormPengajuanMentoringScreen({super.key});
  static const screenCode = 'MEN-02';
  static const figmaNodeId = '2481:11072';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}

/// Nilai khusus `slot_id` saat mahasiswa mengusulkan waktu sendiri (bukan
/// slot milik mentor). Jadwal akhirnya ditetapkan alumni saat menerima.
const mentoringUsulanSlot = 'usulan';

/// Logika MEN-02: memilih waktu usulan dan mengirim pengajuan.
mixin FormPengajuanMentoringActions on FigmaActionHost {
  /// Tap pada chip jadwal: chip slot mentor langsung dipilih, sedangkan chip
  /// "Usulkan waktu lain" membuka pemilih tanggal, jam, dan durasi.
  Future<void> pilihJadwalMentoring(dynamic slotId) async {
    if (slotId == mentoringUsulanSlot) {
      await proposeMentoringTime();
      return;
    }
    s.field('slot_id', slotId);
    s.update();
  }

  /// Mahasiswa memilih sendiri tanggal, jam, dan durasi yang diharapkan.
  /// Hasilnya disimpan ke form: slot_id = 'usulan', proposed_start/end.
  Future<void> proposeMentoringTime() async {
    final current = DateTime.tryParse(s.value('proposed_start'))?.toLocal();
    final d = await showDatePicker(
      context: ui,
      initialDate: current ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Tanggal yang diharapkan',
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: ui,
      initialTime: current == null
          ? const TimeOfDay(hour: 19, minute: 0)
          : TimeOfDay.fromDateTime(current),
      helpText: 'Jam mulai',
    );
    if (t == null || !mounted) return;
    final minutes = await chooseMentoringDuration(ui);
    if (minutes == null) return;
    final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    if (!start.isAfter(DateTime.now())) {
      toast('Pilih waktu di masa depan.');
      return;
    }
    s.field('slot_id', mentoringUsulanSlot);
    s.field('proposed_start', start.toUtc().toIso8601String());
    s.field(
      'proposed_end',
      start.add(Duration(minutes: minutes)).toUtc().toIso8601String(),
    );
    s.update();
  }

  /// Tombol "Kirim Pengajuan": validasi tujuan dan jadwal (slot mentor ATAU
  /// usulan), lalu membuat pengajuan lewat RPC `request_mentoring`
  /// (melalui repo.insert('mentoring_requests')) dan membuka MEN-03.
  @override
  Future<void> submitMentoring() async {
    await run(() async {
      require(s.value('goals'), 'Isi tujuan mentoring.');
      final m = s.selected['mentor'];
      if (m == null) throw StateError('Pilih mentor terlebih dahulu.');
      final choice = s.value('slot_id');
      if (choice.isEmpty) {
        throw StateError(
          'Pilih jadwal mentor atau usulkan waktu yang kamu harapkan.',
        );
      }
      String? slotId;
      String start, end;
      if (choice == mentoringUsulanSlot) {
        start = s.value('proposed_start');
        end = s.value('proposed_end');
        final at = DateTime.tryParse(start);
        if (at == null || DateTime.tryParse(end) == null) {
          throw StateError('Pilih tanggal dan jam yang diharapkan.');
        }
        if (!at.isAfter(DateTime.now())) {
          throw StateError('Waktu yang diharapkan harus di masa depan.');
        }
      } else {
        final slot = (s.data['mentor_slots'] ?? [])
            .where((r) => r['id'] == choice)
            .firstOrNull;
        if (slot == null ||
            slot['is_open'] == false ||
            DateTime.parse(slot['starts_at']).isBefore(DateTime.now())) {
          throw StateError('Jadwal tidak tersedia. Pilih jadwal terbaru.');
        }
        slotId = slot['id'];
        start = slot['starts_at'];
        end = slot['ends_at'];
      }
      final created = await s.repo.insert('mentoring_requests', {
        'student_id': s.repo.uid,
        'mentor_id': m['user_id'] ?? m['id'],
        'slot_id': slotId,
        'goals': s.value('goals'),
        'preparation': '${s.value('topic')}\n${s.value('preparation')}'.trim(),
        'availability_notes': s.value('availability_notes'),
        'proposed_start': start,
        'proposed_end': end,
        'status': 'pending',
        if (s.value('cv_storage_path').isNotEmpty)
          'cv_storage_path': s.value('cv_storage_path'),
        if (s.value('cv_file_name').isNotEmpty)
          'cv_file_name': s.value('cv_file_name'),
      });
      s.selected['mentoring'] = created;
      s.forms.remove('MEN-02');
      s.changed('mentoring_requests');
      await s.go('MEN-03');
    });
  }
}
