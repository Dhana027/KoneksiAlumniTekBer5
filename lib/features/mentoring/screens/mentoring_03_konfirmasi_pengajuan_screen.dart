import 'package:flutter/widgets.dart';

import '../../../app/progress/app_view.dart' show FigmaActionHost;
import '../../../app/progress/feature_screen.dart';

/// MEN-03 — Konfirmasi Pengajuan Mentoring. Pemilik fitur: Ruminureast
/// Channing.
///
/// Tampilan digambar dari `assets/design/MEN-03.json` (frame Figma
/// 2481:11190) oleh [FeatureScreen]. Layar ini muncul setelah
/// `submitMentoring()` (MEN-02) berhasil, dan menampilkan ringkasan
/// pengajuan yang baru dibuat: nama mentor, topik, jadwal, dan status
/// Menunggu. Datanya diambil dari `s.selected['mentoring']`, jadi layar ini
/// tidak menulis apa pun ke database.
///
/// Logika tombol layar ini ada di [KonfirmasiPengajuanMentoringActions].
class KonfirmasiPengajuanMentoringScreen extends StatelessWidget {
  const KonfirmasiPengajuanMentoringScreen({super.key});
  static const screenCode = 'MEN-03';
  static const figmaNodeId = '2481:11190';
  @override
  Widget build(BuildContext context) =>
      const FeatureScreen(screenCode: screenCode);
}

/// Logika MEN-03: navigasi setelah pengajuan terkirim.
mixin KonfirmasiPengajuanMentoringActions on FigmaActionHost {
  /// "Lihat Pengajuan Saya" membuka MEN-04, tombol lain kembali ke MEN-01.
  /// Keduanya dibuka sebagai halaman akar agar tombol kembali tidak
  /// mengarah lagi ke form yang sudah terkirim.
  Future<void> navigasiKonfirmasiMentoring(String label) => s.go(
    label == 'Lihat Pengajuan Saya' ? 'MEN-04' : 'MEN-01',
    root: true,
  );
}
