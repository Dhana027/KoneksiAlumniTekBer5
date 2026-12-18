# KonekSI Alumni

**Satu Jaringan, Sejuta Kesempatan**

KonekSI Alumni adalah aplikasi yang dikembangkan untuk menghubungkan mahasiswa aktif dan alumni Program Studi Sistem Informasi, Institut Teknologi Sepuluh Nopember (ITS). Aplikasi ini menjadi wadah untuk membangun relasi, berbagi pengalaman profesional, menampilkan portofolio, memperoleh arahan karier, serta mendapatkan informasi pekerjaan, magang, dan kegiatan komunitas. Target pengembangan utama pada dokumen proyek adalah platform Android; web server Flutter dapat digunakan untuk preview dan pengembangan lokal melalui browser.

Proyek ini dikembangkan oleh Kelompok 5 untuk mata kuliah **Teknologi Berkembang - B**.

## Daftar Isi

- [Tujuan dan Pengguna](#tujuan-dan-pengguna)
- [Fitur Aplikasi](#fitur-aplikasi)
- [Teknologi](#teknologi)
- [Persyaratan](#persyaratan)
- [Menjalankan Aplikasi dalam Mode Demo](#menjalankan-aplikasi-dalam-mode-demo)
- [Menjalankan Aplikasi dengan Supabase](#menjalankan-aplikasi-dengan-supabase)
- [Menyiapkan Database Supabase](#menyiapkan-database-supabase)
- [Perintah Pengembangan](#perintah-pengembangan)
- [Struktur Direktori](#struktur-direktori)
- [Tim Pengembang](#tim-pengembang)

## Tujuan dan Pengguna

KonekSI Alumni ditujukan untuk dua kelompok pengguna:

1. **Mahasiswa aktif Sistem Informasi ITS**, yang ingin mengenal alumni, mengembangkan profil dan portofolio, mencari mentor, serta memperoleh informasi peluang magang dan pekerjaan.
2. **Alumni Sistem Informasi ITS**, yang ingin memperbarui informasi profesional, berbagi pengalaman, membuka kesempatan mentoring, dan membagikan peluang karier melalui jaringan alumni.

Aplikasi dirancang dengan alur dan akses yang menyesuaikan peran pengguna.

## Fitur Aplikasi

| Fitur | Deskripsi |
|---|---|
| Authentication | Pendaftaran akun, login, pemulihan kata sandi, serta verifikasi email. |
| Pengelolaan Akun | Pengaturan informasi pribadi, pendidikan dan karier, CV/dokumen, keamanan, privasi, dan preferensi notifikasi. |
| Beranda dan Notifikasi | Ringkasan informasi aplikasi serta pemberitahuan mengenai koneksi, pesan, mentoring, peluang karier, dan aktivitas. |
| Direktori KonekSI | Menelusuri mahasiswa dan alumni, mencari berdasarkan informasi anggota, menerapkan filter, dan melihat profil profesional yang dibagikan. |
| Portofolio | Membuat, melihat, memperbarui, dan menghapus informasi proyek atau karya beserta lampirannya. |
| Mentoring Eksklusif | Menjelajahi mentor alumni, mengajukan jadwal mentoring, dan memantau status pengajuan. |
| Job & Internship dan Sistem Referral | Menelusuri lowongan, membagikan peluang karier sebagai alumni, mengajukan referral, dan memantau status pengajuan. |
| Aktivitas IKASI | Melihat informasi kegiatan IKASI, detail kegiatan, dokumentasi, dan tautan terkait. |

## Teknologi

| Teknologi | Penggunaan |
|---|---|
| Flutter | Framework antarmuka aplikasi. |
| Dart | Bahasa pemrograman aplikasi. |
| Supabase | Layanan backend aplikasi. |
| PostgreSQL | Penyimpanan data terstruktur dan relasi antartabel. |
| Supabase Auth | Pengelolaan akun, autentikasi, dan sesi pengguna. |
| Supabase Storage | Penyimpanan CV, foto profil, lampiran portofolio, dan dokumentasi kegiatan. |
| Figma | Perancangan tampilan, komponen antarmuka, dan alur pengguna. |

Aplikasi Flutter mengakses Supabase menggunakan package `supabase_flutter`. Operasi baca dan perubahan data menggunakan query tabel atau view, sedangkan operasi yang memerlukan validasi beberapa kondisi dapat menggunakan PostgreSQL function melalui RPC. Kebijakan Row Level Security (RLS) dan kebijakan Storage digunakan untuk membatasi akses berdasarkan pengguna dan izin.

## Persyaratan

Pastikan perangkat pengembangan telah memiliki:

- Flutter SDK yang kompatibel dengan proyek (lockfile mencatat minimum Flutter 3.47.0).
- Dart SDK 3.13.7 atau lebih baru.
- Visual Studio Code atau editor lain yang mendukung Flutter/Dart.
- Google Chrome untuk menjalankan preview web lokal.
- Project Supabase jika ingin menjalankan aplikasi dengan backend langsung.

Periksa instalasi Flutter dan perangkat yang tersedia:

```powershell
flutter --version
flutter doctor
flutter devices
```

## Menjalankan Aplikasi dalam Mode Demo

Mode Demo menggunakan data contoh lokal sehingga aplikasi dapat dijalankan tanpa menghubungkan project Supabase.

1. Clone repository dan masuk ke direktori proyek:

   ```powershell
   git clone https://github.com/Dhana027/KoneksiAlumniTekBer5.git
   cd KoneksiAlumniTekBer5
   ```

2. Ambil seluruh dependency:

   ```powershell
   flutter pub get
   ```

3. Jalankan Flutter sebagai web server lokal:

   ```powershell
   flutter run -d web-server --web-hostname localhost --web-port 3000 --dart-define-from-file=config/demo.json
   ```

4. Buka browser Chrome secara manual dan kunjungi:

   ```text
   http://localhost:3000
   ```

Flutter hanya menjalankan server lokal; browser tidak harus dibuka otomatis oleh perintah Flutter. Untuk menghentikan aplikasi, kembali ke terminal dan tekan `Ctrl + C`.

Jika port `3000` sedang digunakan, ganti nilai `--web-port` dengan port lain, kemudian buka alamat localhost dengan port yang sama.

### Menjalankan Mode Demo di Android

Hubungkan perangkat Android dengan USB debugging aktif atau jalankan emulator, lalu gunakan:

```powershell
flutter run -d <device-id> --dart-define-from-file=config/demo.json
```

Ganti `<device-id>` dengan ID perangkat yang ditampilkan oleh `flutter devices`.

## Menjalankan Aplikasi dengan Supabase

Mode live menggunakan backend Supabase. Siapkan konfigurasi lokal sebelum menjalankan aplikasi.

1. Buat atau gunakan project Supabase milik tim.
2. Buat file `config/supabase.json` pada root proyek. File tersebut tidak disimpan ke Git karena telah dicantumkan dalam `.gitignore`.
3. Isi file dengan URL project dan client key yang sesuai:

   ```json
   {
     "APP_MODE": "live",
     "SUPABASE_URL": "https://YOUR_PROJECT_ID.supabase.co",
     "SUPABASE_ANON_KEY": "YOUR_PUBLISHABLE_OR_ANON_KEY"
   }
   ```

4. Ganti nilai contoh dengan nilai dari dashboard Supabase yang benar-benar digunakan oleh tim.
5. Pastikan URL redirect autentikasi untuk aplikasi web telah diizinkan pada konfigurasi Supabase Auth. Untuk server lokal pada contoh di atas, tambahkan `http://localhost:3000/` sebagai redirect URL yang diperbolehkan.
6. Jalankan aplikasi:

   ```powershell
   flutter run -d web-server --web-hostname localhost --web-port 3000 --dart-define-from-file=config/supabase.json
   ```

7. Buka `http://localhost:3000` di Chrome.

**Keamanan konfigurasi:** gunakan hanya client publishable key atau anon key untuk aplikasi Flutter. Jangan pernah menaruh `service_role` key atau secret key di aplikasi klien, repository, maupun file konfigurasi yang dibagikan. Jangan mengunggah `config/supabase.json` ke Git.

> Catatan: file `config/supabase.example.json` dan `config/android.example.json` merupakan template. Periksa dan samakan Project URL dengan project Supabase yang digunakan tim sebelum memakainya; jangan menganggap URL contoh pada kedua file otomatis merujuk ke project yang sama.

### Konfigurasi Android

Untuk menjalankan konfigurasi live di Android, siapkan `config/android.json` menggunakan format yang sama dan tambahkan redirect scheme Android yang sesuai dengan konfigurasi aplikasi:

```json
{
  "APP_MODE": "live",
  "SUPABASE_URL": "https://YOUR_PROJECT_ID.supabase.co",
  "SUPABASE_ANON_KEY": "YOUR_PUBLISHABLE_OR_ANON_KEY",
  "AUTH_REDIRECT_URL": "id.ac.its.koneksi://login-callback/"
}
```

Kemudian jalankan:

```powershell
flutter run -d <device-id> --dart-define-from-file=config/android.json
```

## Menyiapkan Database Supabase

Repository menyediakan skrip SQL pada direktori `supabase/`.

### Instalasi awal

1. Buat project Supabase dan buka **SQL Editor** pada dashboard.
2. Periksa isi `supabase/setup.sql`.
3. Jalankan skrip tersebut untuk menyiapkan struktur database, fungsi, trigger, kebijakan akses, dan konfigurasi Storage yang disertakan dalam setup proyek.
4. Setelah setup selesai, jalankan isi `supabase/check_integration.sql` untuk memeriksa ketersediaan tabel, view, dan fungsi yang dibutuhkan aplikasi.

### Skrip SQL tambahan

Direktori `supabase/sql/` berisi skrip dasar dan migrasi bertanggal untuk perubahan skema maupun fungsionalitas. Gunakan skrip yang sesuai dengan kondisi database. Pada database yang sudah berisi data, periksa isi dan urutan migrasi sebelum menjalankannya; jangan menjalankan ulang skrip secara acak.

Database menggunakan PostgreSQL dengan tabel, view, function/RPC, trigger, serta kebijakan RLS. Supabase Storage digunakan untuk file CV, avatar, portofolio, dan foto kegiatan. Bucket dan aturan akses perlu sesuai dengan skrip SQL serta kebutuhan fitur.

## Perintah Pengembangan

Jalankan perintah berikut dari root repository.

| Tujuan | Perintah |
|---|---|
| Mengambil dependency | `flutter pub get` |
| Memeriksa kualitas kode | `flutter analyze` |
| Menjalankan seluruh test | `flutter test` |
| Menjalankan server web lokal mode demo | `flutter run -d web-server --web-hostname localhost --web-port 3000 --dart-define-from-file=config/demo.json` |
| Build APK debug | `flutter build apk --debug` |
| Build APK release | `flutter build apk --release` |

## Struktur Direktori

```text
KoneksiAlumniTekBer5/
├── assets/
│   ├── design/          # Data dan aset desain aplikasi
│   ├── figma/           # Aset hasil integrasi desain
│   ├── images/          # Aset gambar aplikasi
│   ├── fonts/           # Font aplikasi
│   └── samples/         # Data/aset contoh
├── config/              # Template konfigurasi aplikasi
├── lib/
│   ├── app/             # Entry aplikasi, navigasi, dan state
│   ├── core/            # Konfigurasi, layanan, tema, dan komponen umum
│   └── features/        # Implementasi fitur berdasarkan domain
├── supabase/
│   ├── sql/             # Skrip dasar dan migrasi database
│   ├── setup.sql        # Skrip setup database terpadu
│   └── check_integration.sql
├── test/                # Unit, contract, integration, dan widget tests
├── pubspec.yaml
└── README.md
```

Folder fitur pada `lib/features/` meliputi `account`, `authentication`, `directory`, `home_notifications`, `ikasi_activities`, `job_referral`, `mentoring`, dan `portfolio`.

## Tim Pengembang

**Kelompok 5 - Teknologi Berkembang B**

- Pradhana Tafindya Putra - 5026241027 - Dhana027
- Ary Ratna Aida Safa - 5026241029 - Aida41104
- Muhammad Sandhika Setiawan - 5026241043 - Shandika-005
- Tazkia Oktaviana Mardhotillah - 5026241078 - tazkiavn
- Ruminureast Channing - 5026241125 - aromiio
- Dziky Fajryan Noersyafitrah - 5026241151 - Dziky05
- Yossi Kurniawan - 5026241202 - YossiKrn


---

**KonekSI Alumni - Satu Jaringan, Sejuta Kesempatan.**
