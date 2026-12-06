# Hasil verifikasi integrasi

Lingkungan: Flutter 3.47.9 stable, Dart 3.13.7, Linux. Perintah dijalankan pada hasil lengkap tujuh paket.

| Pemeriksaan | Hasil |
| --- | --- |
| flutter analyze --no-pub | No issues found |
| flutter test --no-pub | 25 tes lulus |
| Render widget | 59 frame berhasil dirender; aset tersedia dan ukuran layer valid |
| Alur UI | Login, persetujuan/OTP registrasi demo, pencarian/filter direktori, simpan portofolio |
| Kontrak HTTP | Registrasi berbasis trigger, PATCH profil/pengaturan, view direktori, RPC koneksi/pesan/mentoring/referral, notifikasi, IKASI, urutan penghapusan Storage |
| flutter build web --release --dart-define-from-file=config/demo.json | Berhasil |
| Dua SQL acuan | Tidak diubah |

Penerapan paket dan merge tujuh branch diuji terpisah sebelum ZIP diterbitkan; hasilnya disertakan pada VERIFIKASI_PAKET.json di tiap ZIP. Script penerapan menjaga pekerjaan lokal dengan menolak workspace yang belum bersih.

Tes render memeriksa error widget/layout/aset, bukan pembuktian kesamaan piksel pada seluruh perangkat. Flutter dapat merender teks berbeda sesuai ukuran layar. OTP, OAuth, RLS/Storage live dan build APK belum diuji pada project tim.
