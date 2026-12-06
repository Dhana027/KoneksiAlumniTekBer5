# Progres Muhammad Sandhika Setiawan

Fitur: **Kelola Akun dan layanan Supabase bersama**. Rentang: **ACC-01 s.d. ACC-12** (12 frame). Cabang update: `progress/figma-sandhika-20261206`.

## Update yang disiapkan

- 12 wrapper screen Kelola Akun beserta layer/asetnya.
- Aksi profil, privasi/notifikasi, CV/avatar, ubah password dan keluar.
- Gateway Supabase bersama dan inisialisasi satu kali; konfigurasi demo/live serta contoh key tanpa kredensial asli.
- Penyimpanan profil/pengaturan mengikuti grant SQL dan accept_terms; validasi Storage privat.
- Uji kontrak akun dan helper HTTP mock; dokumentasi pemetaan SQL.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| ACC-01 | Pengaturan Akun | `2481:7047` | `lib/features/account/screens/figma_account_01_settings_screen.dart` |
| ACC-02 | Informasi Pribadi | `2481:7227` | `lib/features/account/screens/figma_account_02_personal_info_screen.dart` |
| ACC-03 | Edit Informasi Pribadi | `2481:7358` | `lib/features/account/screens/figma_account_03_edit_personal_info_screen.dart` |
| ACC-04 | Pendidikan & Karier (Alumni) | `2481:7450` | `lib/features/account/screens/figma_account_04_alumni_education_career_screen.dart` |
| ACC-05 | Pendidikan & Karier (Mahasiswa) | `2481:7544` | `lib/features/account/screens/figma_account_05_student_education_career_screen.dart` |
| ACC-06 | CV & Dokumen (Kosong) | `2481:7635` | `lib/features/account/screens/figma_account_06_cv_empty_screen.dart` |
| ACC-07 | CV & Dokumen (Terunggah) | `2481:7739` | `lib/features/account/screens/figma_account_07_cv_uploaded_screen.dart` |
| ACC-08 | Pratinjau CV | `2481:7878` | `lib/features/account/screens/figma_account_08_cv_preview_screen.dart` |
| ACC-09 | Privasi & Notifikasi | `2481:7985` | `lib/features/account/screens/figma_account_09_privacy_screen.dart` |
| ACC-10 | Preferensi Notifikasi | `2481:8068` | `lib/features/account/screens/figma_account_10_notification_preferences_screen.dart` |
| ACC-11 | Ubah Kata Sandi | `2481:8146` | `lib/features/account/screens/figma_account_11_change_password_screen.dart` |
| ACC-12 | Konfirmasi Keluar (Bottom Sheet) | `2481:8244` | `lib/features/account/screens/figma_account_12_logout_confirmation.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=ACC-01
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
