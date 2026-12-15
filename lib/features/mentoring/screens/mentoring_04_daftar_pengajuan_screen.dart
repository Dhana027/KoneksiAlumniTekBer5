import 'package:flutter/widgets.dart';

import '../../../app/progress/feature_screen.dart';

/// MEN-04 — Daftar Pengajuan Mentoring. Pemilik fitur: Ruminureast Channing.
///
/// Tampilan digambar dari `assets/design/MEN-04.json` (frame Figma
/// 2481:11251) oleh [FeatureScreen]. Isi layar:
/// - mahasiswa: pengajuan yang ia kirim, dengan nama mentor;
/// - alumni: pengajuan yang masuk, dengan label "Dari: nama mahasiswa";
/// - chip Semua (n), Menunggu, Diterima, Selesai untuk menyaring status.
///
/// Data dimuat oleh `mentoringLoad('mentoring_requests')` di
/// `data/figma_mentoring_data.dart`. RLS Supabase hanya mengembalikan baris
/// tempat pengguna menjadi mahasiswa atau mentornya, lalu nama kedua pihak
/// dilengkapi dari view `member_directory`.
///
/// Layar ini tidak punya logika tombol khusus: chip status memakai
/// `chooseCategory()` dan tap kartu memakai `openCard()` yang dipakai
/// bersama semua fitur. Tap kartu menyimpan pengajuan ke
/// `s.selected['mentoring']` lalu membuka MEN-05.
class DaftarPengajuanMentoringScreen extends StatelessWidget {
  const DaftarPengajuanMentoringScreen({super.key});
  static const screenCode = 'MEN-04';
  static const figmaNodeId = '2481:11251';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}
