# Progres Ary Ratna Aida Safa

Fitur: **Beranda, Notifikasi, IKASI, dan integrasi aplikasi**. Rentang: **HOME-01 s.d. HOME-03; IKS-01 s.d. IKS-03** (6 frame). Cabang update: `progress/figma-ary-20261206`.

## Update yang disiapkan

- Mengambil progres Home/Notifikasi/IKASI pada branch feature/home-ikasi.
- 6 wrapper screen Home/Notifikasi/IKASI beserta layer/asetnya; font dan aset bersama hanya di paket ini.
- Bootstrap main.dart, router 59 frame, state/binding dan renderer Flutter bersama.
- Mengoreksi adapter Home/IKASI agar kolom dan RPC sesuai SQL; notifikasi, respons permintaan, foto dan link kegiatan.
- Uji render 59 frame, kontrak Home/IKASI, serta dokumentasi menjalankan hasil gabungan.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| HOME-01 | Beranda (Home Dashboard) | `2481:6553` | `lib/features/home_notifications/screens/figma_home_01_dashboard_screen.dart` |
| HOME-02 | Notifikasi | `2481:6775` | `lib/features/home_notifications/screens/figma_home_02_notifications_screen.dart` |
| HOME-03 | Detail Notifikasi (Permintaan Mentoring) | `2481:6934` | `lib/features/home_notifications/screens/figma_home_03_notification_detail_screen.dart` |
| IKS-01 | Daftar Aktivitas IKASI | `2481:12619` | `lib/features/ikasi_activities/screens/figma_ikasi_01_activity_list_screen.dart` |
| IKS-02 | Detail Aktivitas IKASI | `2481:12819` | `lib/features/ikasi_activities/screens/figma_ikasi_02_activity_detail_screen.dart` |
| IKS-03 | Buat Aktivitas IKASI | `2481:12956` | `lib/features/ikasi_activities/screens/figma_ikasi_03_create_activity_screen.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=HOME-01
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
