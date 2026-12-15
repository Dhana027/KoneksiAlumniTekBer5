import 'package:flutter/material.dart';

import '../../../app/progress/app_view.dart' show FigmaActionHost;
import '../../../app/progress/data_binding.dart'
    show date, roleCompany, str, strings;
import '../../../app/progress/feature_screen.dart';
import '../widgets/mentoring_dialogs.dart';

/// MEN-01 — Mentoring Hub. Pemilik fitur: Ruminureast Channing.
///
/// Tampilan digambar dari `assets/design/MEN-01.json` (frame Figma
/// 2481:10881) oleh [FeatureScreen]. Isi layar:
/// - tab Cari Mentor / Pengajuan Saya,
/// - banner "Daftar jadi Mentor" (khusus alumni),
/// - kolom pencarian keahlian,
/// - kartu mentor dari view `mentor_directory` + tombol "Ajukan Sesi".
///
/// Logika tombol layar ini ada di [MentoringHubActions] di bawah.
class MentoringHubScreen extends StatelessWidget {
  const MentoringHubScreen({super.key});
  static const screenCode = 'MEN-01';
  static const figmaNodeId = '2481:10881';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}

/// Penanda catatan jadwal di deskripsi profil mentor.
const _jadwalPrefix = 'Jadwal biasanya tersedia: ';

/// Logika MEN-01: cek peran sebelum mengajukan sesi, form "Daftar jadi
/// Mentor", dan menambah jadwal (slot) mentor.
mixin MentoringHubActions on FigmaActionHost {
  /// Hanya mahasiswa yang boleh mengajukan sesi (sesuai RPC
  /// request_mentoring). Alumni diarahkan ke "Daftar jadi Mentor".
  Future<bool> canRequestMentoring() async {
    if (s.repo.demo) return true;
    if (s.me['account_type'] == null) await s.refresh('profiles');
    if (s.me['account_type'] == 'alumni') {
      toast(
        'Pengajuan sesi khusus mahasiswa. Sebagai alumni, kamu bisa '
        'membuka sesi lewat "Daftar jadi Mentor".',
      );
      return false;
    }
    return true;
  }

  /// Form "Daftar jadi Mentor" untuk alumni: ringkasan, deskripsi, bidang
  /// (jadi chip di kartu mentor), dan catatan jadwal. Kalau sudah terdaftar,
  /// form terisi otomatis sehingga bisa diperbarui. Disimpan ke tabel
  /// `mentor_profiles`, lalu ditawari menambah jadwal.
  @override
  Future<void> mentorRegistration() async {
    if (s.me['account_type'] == null) await s.refresh('profiles');
    if (!s.repo.demo && s.me['account_type'] != 'alumni') {
      toast('Pendaftaran mentor tersedia untuk alumni.');
      return;
    }
    if (!mounted) return;
    final existing = (s.data['mentors'] ?? [])
        .where((r) => (r['user_id'] ?? r['id']) == s.repo.uid)
        .firstOrNull;
    final oldDescription = str(existing?['description'], '');
    final splitAt = oldDescription.indexOf(_jadwalPrefix);
    final form = await showMentoringTextDialog(
      ui,
      title: existing == null ? 'Daftar jadi mentor' : 'Perbarui profil mentor',
      message:
          'Bidang tampil sebagai label di kartu mentor. Catatan jadwal '
          'membantu mahasiswa memilih waktu pengajuan.',
      fields: const [
        'Ringkasan (mis. Product Designer · Gojek)',
        'Deskripsi singkat',
        'Bidang, pisahkan koma (mis. UI/UX, Python)',
        'Catatan jadwal (mis. Sabtu–Minggu 16.00–21.00)',
      ],
      initial: [
        str(existing?['headline'], roleCompany(s.me)),
        splitAt < 0
            ? oldDescription
            : oldDescription.substring(0, splitAt).trim(),
        strings(existing?['topics']).join(', '),
        splitAt < 0
            ? ''
            : oldDescription.substring(splitAt + _jadwalPrefix.length).trim(),
      ],
      confirm: existing == null ? 'Daftar' : 'Simpan',
    );
    if (form == null) return;
    var saved = false;
    await run(() async {
      require(form[0], 'Isi ringkasan profil mentor.');
      final topics = form[2]
          .split(',')
          .map((v) => v.trim())
          .where((v) => v.isNotEmpty)
          .toList();
      if (topics.isEmpty) throw StateError('Isi minimal satu bidang.');
      await s.repo.save('mentor_profiles', {
        'user_id': s.repo.uid,
        'headline': form[0],
        'description': [
          form[1].isEmpty ? str(s.me['bio'], '') : form[1],
          if (form[3].isNotEmpty) '$_jadwalPrefix${form[3]}',
        ].where((v) => v.isNotEmpty).join('\n\n'),
        'topics': topics,
        'is_available': true,
      }, conflict: 'user_id');
      s.changed('mentors');
      await s.refresh('mentors');
      saved = true;
      toast('Profil mentor tersimpan.');
    });
    if (!saved || !mounted) return;
    final more = await showMentoringTextDialog(
      ui,
      title: 'Tambah jadwal konsultasi?',
      message:
          'Jadwal yang kamu buka akan muncul sebagai pilihan di form '
          'pengajuan mahasiswa. Mahasiswa juga tetap bisa mengusulkan waktu lain.',
      fields: const [],
      confirm: 'Tambah jadwal',
    );
    if (more != null) await createSlot();
  }

  /// Menambah jadwal mentor ke tabel `mentor_slots` (tanggal, jam, durasi
  /// 30–120 menit). Bisa diulang tanpa menghapus jadwal sebelumnya.
  @override
  Future<void> createSlot() async {
    final d = await showDatePicker(
      context: ui,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(
      context: ui,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (t == null || !mounted) return;
    final minutes = await chooseMentoringDuration(ui);
    if (minutes == null) return;
    final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    if (!start.isAfter(DateTime.now())) {
      toast('Pilih waktu di masa depan.');
      return;
    }
    var added = false;
    await run(() async {
      await s.repo.insert('mentor_slots', {
        'mentor_id': s.repo.uid,
        'starts_at': start.toUtc().toIso8601String(),
        'ends_at': start
            .add(Duration(minutes: minutes))
            .toUtc()
            .toIso8601String(),
        'meeting_mode': 'online',
        'is_open': true,
      });
      added = true;
      toast('Jadwal ${date(start.toIso8601String(), time: true)} ditambahkan.');
    });
    if (!added || !mounted) return;
    final again = await showMentoringTextDialog(
      ui,
      title: 'Tambah jadwal lain?',
      message: 'Jadwal sebelumnya tetap tersimpan.',
      fields: const [],
      confirm: 'Tambah lagi',
    );
    if (again != null) await createSlot();
  }
}
