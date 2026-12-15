# Mentoring

PIC: **Ruminureast Channing**
Branch: `feature/mentoring-ruminureast`

Fitur Mentoring mempertemukan mahasiswa dengan alumni yang membuka sesi
bimbingan. Tampilan setiap layar digambar dari desain Figma
(`assets/design/MEN-0X.json`) oleh `FeatureScreen`, sedangkan logika tombol
tiap layar ditulis di file screen-nya masing-masing.

## Struktur folder

```
mentoring/
├── data/
│   ├── figma_mentoring_data.dart   # query & RPC ke Supabase (part of progress_repository.dart)
│   └── mentoring_repository.dart   # pembungkus RPC request_mentoring / respond_mentoring
├── models/
│   ├── mentor.dart                 # baris mentor_directory
│   ├── mentor_slot.dart            # baris mentor_slots
│   └── mentoring_request.dart      # baris mentoring_requests + MentoringStatus
├── screens/
│   ├── mentoring_01_hub_screen.dart                  # MEN-01 Mentoring Hub
│   ├── mentoring_02_form_pengajuan_screen.dart       # MEN-02 Form Pengajuan Mentoring
│   ├── mentoring_03_konfirmasi_pengajuan_screen.dart # MEN-03 Konfirmasi Pengajuan Mentoring
│   ├── mentoring_04_daftar_pengajuan_screen.dart     # MEN-04 Daftar Pengajuan Mentoring
│   └── mentoring_05_status_mentoring_screen.dart     # MEN-05 Status Mentoring
└── widgets/
    └── mentoring_dialogs.dart      # dialog bersama: durasi, teks, Terima, Batalkan
```

## Isi tiap screen

| Kode | Layar | Class screen | Mixin logika | Method utama |
| --- | --- | --- | --- | --- |
| MEN-01 | Mentoring Hub | `MentoringHubScreen` | `MentoringHubActions` | `canRequestMentoring`, `mentorRegistration`, `createSlot` |
| MEN-02 | Form Pengajuan Mentoring | `FormPengajuanMentoringScreen` | `FormPengajuanMentoringActions` | `pilihJadwalMentoring`, `proposeMentoringTime`, `submitMentoring` |
| MEN-03 | Konfirmasi Pengajuan Mentoring | `KonfirmasiPengajuanMentoringScreen` | `KonfirmasiPengajuanMentoringActions` | `navigasiKonfirmasiMentoring` |
| MEN-04 | Daftar Pengajuan Mentoring | `DaftarPengajuanMentoringScreen` | — (memakai `chooseCategory` dan `openCard` bersama) | — |
| MEN-05 | Status Mentoring | `StatusMentoringScreen` | `StatusMentoringActions` | `cancelRequest`, `gabungSesiMentoring`, `manageMentoring` |

Mixin logika dipasang ke `_FigmaAppState` di `lib/app/progress/app_view.dart`,
sehingga tombol yang ditekan di layar (dispatch `action()`) memanggil method
di file screen yang sesuai.

## Aturan data

- Daftar mentor dari view `mentor_directory`; profil dan jadwal mentor di
  `mentor_profiles` dan `mentor_slots` (hanya alumni pemilik).
- Pengajuan (`mentoring_requests`) wajib lewat RPC `request_mentoring()` dan
  perubahan status lewat `respond_mentoring()`. Jangan menulis tabel ini
  langsung dari screen.
