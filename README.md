# KonekSI Alumni — progres integrasi Figma dan Supabase

Kelanjutan repository `Dhana027/KoneksiAlumniTekBer5`, dengan 59 frame pada halaman **TEKBER KONEKSI FINAL**. Pembagian mengikuti [dokumen tim](docs/reference/Pembagian_Screen.md). Nama package tetap `fp_tekber_kel5`.

## Menjalankan hasil gabungan

Buka folder yang berisi `pubspec.yaml` di VS Code. Kode diuji dengan **Flutter 3.47.9 / Dart 3.13.7**, sesuai constraint SDK repo. Pasang ekstensi Dart dan Flutter, lalu jalankan dari folder itu:

```powershell
flutter --version
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json
```

Mode demo memakai fixture lokal untuk meninjau UI. Perubahan demo hanya di memori dan hilang saat aplikasi dimulai ulang. Untuk emulator Android yang sudah aktif:

```powershell
flutter devices
flutter run --dart-define-from-file=config/demo.json
```

Jika VS Code menampilkan `Target of URI doesn't exist: package:flutter/foundation.dart`, periksa `flutter --version` dan keberhasilan `flutter pub get` dahulu, kemudian pilih **Dart: Restart Analysis Server**. Jika perintah Flutter tidak ditemukan, pilih **Flutter: Change SDK** sesuai lokasi SDK di komputer masing-masing. ZIP tidak membawa SDK atau cache `.dart_tool` dari komputer lain.

## Menggunakan Supabase tim

Kode menggunakan SQL yang sudah ada di `supabase/sql/`; kedua file SQL tidak diubah dalam update ini. Periksa apakah database live sudah menerapkan kedua SQL tersebut. Jangan menjalankan ulang pembuatan tabel pada database yang sudah terisi.

```powershell
Copy-Item config/supabase.example.json config/supabase.json
code config/supabase.json
```

Isi `SUPABASE_ANON_KEY` dengan publishable/anon key dari project tim. Nama variabel dipertahankan agar konsisten. File konfigurasi lokal diabaikan Git. Supabase diinisialisasi satu kali lewat `SupabaseService`.

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/supabase.json
```

Tambahkan `http://localhost:3000/` ke URL redirect Supabase Auth untuk web. Untuk Android, salin `config/android.example.json` ke `config/android.json`, isi key, dan daftarkan `id.ac.its.koneksi://login-callback/`. Skema callback sudah ada di AndroidManifest. Tampilan OTP menggunakan 6 digit; sesuaikan pengaturan email OTP dan template email Supabase agar menampilkan `{{ .Token }}`. Login Google memerlukan konfigurasi provider pada dashboard Supabase.

## Pembagian update

| Anggota | Tanggung jawab | Screen | Branch paket |
| --- | --- | ---: | --- |
| Pradhana | Authentication | 12 | `progress/figma-pradhana-20261206` |
| Ary | Beranda, Notifikasi, IKASI, dan integrasi aplikasi | 6 | `progress/figma-ary-20261206` |
| Sandhika | Kelola Akun dan layanan Supabase bersama | 12 | `progress/figma-sandhika-20261206` |
| Tazkia | Portofolio | 5 | `progress/figma-tazkia-20261206` |
| Ruminureast | Mentoring | 5 | `progress/figma-ruminureast-20261206` |
| Dziky | Job Referral | 7 | `progress/figma-dziky-20261206` |
| Yossi | Direktori Koneksi | 12 | `progress/figma-yossi-20261206` |

Jumlah screen mengikuti penugasan, sehingga tidak sama per orang. Beban dilengkapi dengan aksi fitur, akses data, aset, pengujian, dan integrasi bersama. Setiap file update dimiliki satu paket agar tidak saling tertimpa saat merge. Ketujuh paket membentuk satu hasil integrasi; build lengkap dilakukan setelah semuanya digabung.

## Struktur yang dilanjutkan

- Screen dan repository lama tetap disimpan. Wrapper baru `figma_*.dart` mendaftarkan kode frame pada router, sedangkan renderer Flutter di `lib/core/figma/` menggambar layer JSON dari pekerjaan Figma sebelumnya.
- Setiap fitur memiliki `logic/figma_*_actions.dart` dan `data/figma_*_data.dart`. Pemilik fitur mengubah file di fiturnya sendiri. Layer JSON berada di `assets/design/<KODE>.json`; gambar dan SVG ada di `assets/figma/`.
- `lib/app/progress/` menangani state dan binding bersama. Ary menangani router, navigasi, font, widget bersama dan bootstrap UI. Sandhika menangani konfigurasi dan gateway Supabase bersama. Perubahan global dikoordinasikan melalui pemiliknya.
- Progres `feature/home-ikasi` dan `feature/mentoring-ruminureast` yang belum masuk main diambil sebagai dasar, lalu adapter data disesuaikan dengan SQL. Implementasi direktori yang sudah ada di main tetap tersedia.

Lihat [hasil uji](docs/progress/HASIL_UJI.md), [kontrak SQL](docs/progress/KONTRAK_SUPABASE.md), dan catatan tiap anggota di `docs/progress/`.

Batas pengujian: UI dan kontrak HTTP diuji secara lokal. OTP/email nyata, OAuth Google, data live, izin RLS aktual, dan unggah Storage nyata perlu diuji dengan konfigurasi project tim. Build Android/APK belum dijalankan pada lingkungan ini. Teks dan data live mengikuti data pengguna sehingga dapat berbeda dari contoh di Figma.
