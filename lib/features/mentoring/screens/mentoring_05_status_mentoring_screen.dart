import 'package:flutter/widgets.dart';

import '../../../app/progress/app_view.dart' show FigmaActionHost;
import '../../../app/progress/data_binding.dart' show date;
import '../../../app/progress/feature_screen.dart';
import '../widgets/mentoring_dialogs.dart';

/// MEN-05 — Status Mentoring. Pemilik fitur: Ruminureast Channing.
///
/// Tampilan digambar dari `assets/design/MEN-05.json` (frame Figma
/// 2481:11455) oleh [FeatureScreen]. Isi layar: ringkasan sesi (topik,
/// jadwal, durasi, media pertemuan), riwayat status (`RequestTimeline`),
/// dan dua tombol aksi yang berubah sesuai peran dan status:
///
/// | Peran & status                    | Tombol kiri    | Tombol kanan   |
/// | --------------------------------- | -------------- | -------------- |
/// | Mahasiswa                         | Batalkan       | Gabung Sesi    |
/// | Alumni, Menunggu                  | Tolak          | Terima         |
/// | Alumni, Diterima (sebelum selesai)| Batalkan sesi  | Atur pertemuan |
/// | Alumni, Diterima (setelah selesai)| Atur pertemuan | Selesaikan     |
///
/// Semua perubahan status memakai RPC `respond_mentoring` (melalui
/// repo.update('mentoring_requests')). Logikanya ada di
/// [StatusMentoringActions] di bawah.
class StatusMentoringScreen extends StatelessWidget {
  const StatusMentoringScreen({super.key});
  static const screenCode = 'MEN-05';
  static const figmaNodeId = '2481:11455';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}

/// Logika MEN-05: aksi mahasiswa (Batalkan, Gabung Sesi) dan aksi mentor
/// (Terima, Tolak, Atur pertemuan, Batalkan sesi, Selesaikan).
mixin StatusMentoringActions on FigmaActionHost {
  /// Tombol "Batalkan". Untuk mentoring wajib lewat popup konfirmasi dengan
  /// alasan. Method ini juga dipakai fitur Job Referral (kind 'referral'),
  /// yang tetap dibatalkan tanpa popup.
  @override
  Future<void> cancelRequest(String kind) async {
    String? reason;
    if (kind == 'mentoring') {
      final r = s.selected[kind];
      if (r == null || !['pending', 'accepted'].contains(r['status'])) {
        toast('Pengajuan ini tidak dapat dibatalkan.');
        return;
      }
      reason = await showCancelMentoringDialog(ui, r, asMentor: false);
      if (reason == null) return;
    }
    await run(() async {
      final r = s.selected[kind];
      if (r == null || !['pending', 'accepted'].contains(r['status'])) {
        throw StateError('Pengajuan ini tidak dapat dibatalkan.');
      }
      await s.repo.update(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
        r['id'],
        {'status': 'cancelled', 'response_note': ?reason},
      );
      r['status'] = 'cancelled';
      // Simpan alasan & waktu agar langsung tampil di RequestTimeline.
      if (reason != null) {
        r['response_note'] = reason;
        r['responded_at'] = DateTime.now().toUtc().toIso8601String();
      }
      s.changed(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
      );
      toast('Pengajuan dibatalkan.');
    });
  }

  /// Tombol "Gabung Sesi": membuka tautan pertemuan jika sesi sudah
  /// diterima. Mengembalikan false jika sesi belum diterima.
  Future<bool> gabungSesiMentoring() async {
    final r = s.selected['mentoring'];
    if (r?['status'] != 'accepted') return false;
    await openLink(r?['meeting_url']);
    return true;
  }

  /// Aksi mentor (alumni) pada pengajuan yang masuk:
  /// - Terima         : menetapkan jadwal akhir + tautan + pesan.
  /// - Tolak          : alasan opsional.
  /// - Atur pertemuan : isi/ubah tautan & catatan setelah diterima.
  /// - Batalkan sesi  : sesi Menunggu/Diterima, wajib konfirmasi + alasan.
  /// - Selesaikan     : hanya setelah waktu sesi berakhir (aturan RPC).
  @override
  Future<void> manageMentoring(String action) async {
    final r = s.selected['mentoring'];
    if (r == null || r['mentor_id'] != s.repo.uid) return;
    final values = <String, dynamic>{};
    String done;
    switch (action) {
      case 'Batalkan sesi':
        {
          if (!['pending', 'accepted'].contains(r['status'])) {
            toast('Sesi ini tidak dapat dibatalkan.');
            return;
          }
          final reason = await showCancelMentoringDialog(
            ui,
            r,
            asMentor: true,
          );
          if (reason == null) return;
          values.addAll({'status': 'cancelled', 'response_note': reason});
          done =
              'Sesi dibatalkan. Mahasiswa menerima notifikasi beserta alasannya.';
        }
      case 'Terima':
        {
          final result = await showAcceptMentoringDialog(ui, r);
          if (result == null) return;
          values.addAll({
            'status': 'accepted',
            'confirmed_start': result.start.toUtc().toIso8601String(),
            'confirmed_end': result.end.toUtc().toIso8601String(),
            if (result.link.isNotEmpty)
              'meeting_url': normalizeUrl(result.link),
            if (result.note.isNotEmpty) 'response_note': result.note,
          });
          done = 'Pengajuan diterima dan dijadwalkan.';
        }
      case 'Tolak':
        {
          final form = await showMentoringTextDialog(
            ui,
            title: 'Tolak pengajuan?',
            message: 'Beri alasan singkat agar mahasiswa bisa menyesuaikan.',
            fields: const ['Alasan penolakan (opsional)'],
            confirm: 'Tolak',
          );
          if (form == null) return;
          values.addAll({
            'status': 'rejected',
            if (form[0].isNotEmpty) 'response_note': form[0],
          });
          done = 'Pengajuan ditolak.';
        }
      case 'Atur pertemuan':
        {
          final form = await showMentoringTextDialog(
            ui,
            title: 'Informasi pertemuan',
            message:
                'Mahasiswa akan memakai tautan ini saat menekan "Gabung Sesi".',
            fields: const ['Tautan pertemuan', 'Catatan (opsional)'],
            initial: [
              '${r['meeting_url'] ?? ''}',
              '${r['meeting_notes'] ?? ''}',
            ],
            confirm: 'Simpan',
          );
          if (form == null) return;
          if (form[0].isEmpty) {
            toast('Isi tautan pertemuan.');
            return;
          }
          values.addAll({
            'action': 'set_meeting',
            'meeting_url': normalizeUrl(form[0]),
            'meeting_notes': form[1],
            if (form[1].isNotEmpty) 'response_note': form[1],
          });
          done = 'Informasi pertemuan disimpan.';
        }
      case 'Selesaikan':
        {
          final end = DateTime.tryParse('${r['confirmed_end'] ?? ''}');
          if (end != null && end.isAfter(DateTime.now())) {
            toast(
              'Sesi baru bisa diselesaikan setelah '
              '${date(end.toIso8601String(), time: true)}.',
            );
            return;
          }
          final form = await showMentoringTextDialog(
            ui,
            title: 'Tandai sesi selesai?',
            message: 'Tambahkan ringkasan atau catatan untuk mahasiswa.',
            fields: const ['Catatan sesi (opsional)'],
            confirm: 'Selesaikan',
          );
          if (form == null) return;
          values.addAll({
            'status': 'completed',
            if (form[0].isNotEmpty) 'response_note': form[0],
          });
          done = 'Sesi ditandai selesai.';
        }
      default:
        return;
    }
    await run(() async {
      await s.repo.update('mentoring_requests', r['id'], values);
      final settingMeeting = values['action'] == 'set_meeting';
      r.addAll({...values}..remove('action'));
      if (!settingMeeting) {
        r['responded_at'] = DateTime.now().toUtc().toIso8601String();
      }
      s.changed('mentoring_requests');
      await s.loadScreen();
      s.refreshSelection();
      toast(done);
    });
  }
}
