# Progres Pradhana Tafindya Putra

Fitur: **Authentication**. Rentang: **AUTH-01 s.d. AUTH-12** (12 frame). Cabang update: `progress/figma-pradhana-20261206`.

## Update yang disiapkan

- 12 wrapper screen Authentication beserta layer dan aset Figma terkait.
- Aksi login, daftar identitas/peran, persetujuan, OTP, reset kata sandi dan Supabase Auth.
- Metadata registrasi mengikuti trigger SQL; profil dan pengaturan tidak dibuat ulang oleh UI.
- Uji UI login/registrasi serta kontrak HTTP sign-up.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| AUTH-01 | Splash Screen | `2481:5635` | `lib/features/authentication/screens/figma_auth_01_splash_screen.dart` |
| AUTH-02 | Landing Page | `2481:5671` | `lib/features/authentication/screens/figma_auth_02_landing_screen.dart` |
| AUTH-03 | Login | `2481:5853` | `lib/features/authentication/screens/figma_auth_03_login_screen.dart` |
| AUTH-04 | Login – Gagal | `2481:5929` | `lib/features/authentication/screens/figma_auth_04_login_failed_screen.dart` |
| AUTH-05 | Lupa Kata Sandi | `2481:6018` | `lib/features/authentication/screens/figma_auth_05_forgot_password_screen.dart` |
| AUTH-06 | Tautan Reset Terkirim | `2481:6067` | `lib/features/authentication/screens/figma_auth_06_reset_sent_screen.dart` |
| AUTH-07 | Pilih Peran | `2481:6101` | `lib/features/authentication/screens/figma_auth_07_select_role_screen.dart` |
| AUTH-08 | Identitas Mahasiswa | `2481:6178` | `lib/features/authentication/screens/figma_auth_08_student_identity_screen.dart` |
| AUTH-09 | Identitas Alumni | `2481:6262` | `lib/features/authentication/screens/figma_auth_09_alumni_identity_screen.dart` |
| AUTH-10 | Amankan Akun (Email & Kata Sandi) | `2481:6346` | `lib/features/authentication/screens/figma_auth_10_secure_account_screen.dart` |
| AUTH-11 | Verifikasi Email (OTP) | `2481:6440` | `lib/features/authentication/screens/figma_auth_11_email_otp_screen.dart` |
| AUTH-12 | Verifikasi Berhasil | `2481:6515` | `lib/features/authentication/screens/figma_auth_12_verification_success_screen.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=AUTH-03
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
