# Progres Dziky Fajryan Noersyafitrah

Fitur: **Job Referral**. Rentang: **JOB-01 s.d. JOB-07** (7 frame). Cabang update: `progress/figma-dziky-20261206`.

## Update yang disiapkan

- Melanjutkan tujuh screen Job Referral yang sudah ada tanpa menghapusnya.
- 7 wrapper screen Figma beserta layer/aset terkait dan aksi tambah lowongan/pengajuan.
- Adapter job_directory serta request_referral dan respond_referral mengikuti parameter SQL.
- Mengecek CV/persetujuan dan status/batas waktu lowongan sebelum pengajuan.
- Uji kontrak referral dan perapian peringatan analyzer pada beberapa screen lama.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| JOB-01 | Job Referrals (Daftar Lowongan) | `2481:11641` | `lib/features/job_referral/screens/figma_job_01_referral_list_screen.dart` |
| JOB-02 | Detail Lowongan | `2481:11825` | `lib/features/job_referral/screens/figma_job_02_job_detail_screen.dart` |
| JOB-03 | Form Pengajuan Referral | `2481:12027` | `lib/features/job_referral/screens/figma_job_03_referral_request_form_screen.dart` |
| JOB-04 | Konfirmasi Pengajuan Referral | `2481:12107` | `lib/features/job_referral/screens/figma_job_04_referral_confirmation_screen.dart` |
| JOB-05 | Daftar Pengajuan Referral | `2481:12168` | `lib/features/job_referral/screens/figma_job_05_my_requests_screen.dart` |
| JOB-06 | Detail / Status Referral | `2481:12321` | `lib/features/job_referral/screens/figma_job_06_referral_status_screen.dart` |
| JOB-07 | Tambah Job Referral (Alumni) | `2481:12487` | `lib/features/job_referral/screens/figma_job_07_create_job_screen.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=JOB-01
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
