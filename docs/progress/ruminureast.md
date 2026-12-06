# Progres Ruminureast Channing

Fitur: **Mentoring**. Rentang: **MEN-01 s.d. MEN-05** (5 frame). Cabang update: `progress/figma-ruminureast-20261206`.

## Update yang disiapkan

- Mempertahankan progres feature/mentoring-ruminureast yang belum masuk main.
- 5 wrapper screen Figma: daftar mentor, detail/pengajuan, berhasil, daftar pengajuan dan detail status.
- Adapter mentor_directory, jadwal, profil mentor dan aksi pengajuan/respons memakai repository RPC yang sudah ada.
- Aksi pendaftaran mentor dan penambahan slot untuk alumni.
- Uji kontrak request/respond mentoring dan pemetaan headline mentor.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| MEN-01 | Mentoring Hub (Daftar Mentor) | `2481:10881` | `lib/features/mentoring/screens/figma_mentoring_01_hub_screen.dart` |
| MEN-02 | Formulir Pengajuan Mentoring | `2481:11072` | `lib/features/mentoring/screens/figma_mentoring_02_request_form_screen.dart` |
| MEN-03 | Konfirmasi Pengajuan Mentoring | `2481:11190` | `lib/features/mentoring/screens/figma_mentoring_03_request_confirmation_screen.dart` |
| MEN-04 | Daftar Pengajuan Mentoring | `2481:11251` | `lib/features/mentoring/screens/figma_mentoring_04_my_requests_screen.dart` |
| MEN-05 | Detail / Status Mentoring | `2481:11455` | `lib/features/mentoring/screens/figma_mentoring_05_request_detail_screen.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=MEN-01
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
