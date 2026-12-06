# Progres Yossi Kurniawan

Fitur: **Direktori Koneksi**. Rentang: **DIR-01 s.d. DIR-12** (12 frame). Cabang update: `progress/figma-yossi-20261206`.

## Update yang disiapkan

- Melanjutkan implementasi direktori yang sudah ada di main; file layar/model awal tetap disimpan.
- 12 wrapper screen Figma untuk talent pool, alumni, cari/filter, profil, keadaan kosong dan error.
- Search/filter mengirim parameter search_members; hasil dibaca melalui view publik yang aman.
- Connect memakai request_connection; panel Message memakai send_message dan my_conversations.
- Uji kombinasi filter UI serta kontrak search, koneksi dan pengiriman pesan.

## Pemetaan screen

| Kode | Frame | Node Figma | File baru |
| --- | --- | --- | --- |
| DIR-01 | Talent Pool (Daftar Anggota) | `2481:8445` | `lib/features/directory/screens/figma_directory_01_talent_pool_screen.dart` |
| DIR-02 | Detail Profil Talent | `2481:8680` | `lib/features/directory/screens/figma_directory_02_talent_detail_screen.dart` |
| DIR-03 | Direktori Alumni (Daftar) | `2481:8938` | `lib/features/directory/screens/figma_directory_03_alumni_list_screen.dart` |
| DIR-04 | Pencarian Alumni | `2481:9096` | `lib/features/directory/screens/figma_directory_04_alumni_search_screen.dart` |
| DIR-05 | Hasil Pencarian – Keahlian | `2481:9246` | `lib/features/directory/screens/figma_directory_05_skill_search_results_screen.dart` |
| DIR-06 | Hasil Pencarian – Nama & Perusahaan | `2481:9357` | `lib/features/directory/screens/figma_directory_06_name_company_results_screen.dart` |
| DIR-07 | Filter Alumni | `2481:9507` | `lib/features/directory/screens/figma_directory_07_alumni_filter_screen.dart` |
| DIR-08 | Filter Alumni – Pilihan Aktif | `2481:9584` | `lib/features/directory/screens/figma_directory_08_active_filters_screen.dart` |
| DIR-09 | Hasil Filter Alumni | `2481:9663` | `lib/features/directory/screens/figma_directory_09_filtered_results_screen.dart` |
| DIR-10 | Profil Alumni | `2481:9790` | `lib/features/directory/screens/figma_directory_10_alumni_profile_screen.dart` |
| DIR-11 | Alumni Tidak Ditemukan | `2481:9996` | `lib/features/directory/screens/figma_directory_11_no_alumni_found_screen.dart` |
| DIR-12 | Gagal Memuat Direktori | `2481:10088` | `lib/features/directory/screens/figma_directory_12_load_error_screen.dart` |

Wrapper baru memakai prefix `figma_` agar dapat dibedakan dari implementasi lama. Logika dan adapter data berada pada folder fitur masing-masing. File bersama mengikuti pemilik integrasi pada dokumen pembagian.

## Melanjutkan pekerjaan

Tinjau diff hasil Terapkan.ps1, lalu commit dengan akun Git milik sendiri. Jangan mengubah author atau tanggal commit untuk mewakili pekerjaan orang lain. Catatan ini menjelaskan update yang disiapkan; setiap anggota tetap perlu meninjau, menjalankan hasil gabungan, dan menyesuaikan logbook dengan pekerjaan yang benar-benar dikerjakan.

Setelah seluruh paket terintegrasi, jalankan preview bagian ini:

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/demo.json --dart-define=INITIAL_SCREEN=DIR-03
```

Preview tersebut untuk demo UI. Verifikasi role, data dan izin live memakai akun Supabase yang sesuai. Daftar file dan checksum paket terdapat pada manifest.json; seluruh source pembaruan juga tersedia di folder files/ untuk ditinjau.
