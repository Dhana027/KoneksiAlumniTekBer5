# Pembagian Screen dan Pemetaan Supabase KonekSI Alumni

**Revisi: mengikuti SQL pada repository `main`**  
**Desain acuan: Figma – TEKBER KONEKSI FINAL**

Dokumen ini menjadi acuan pembagian screen, pemilik fitur, dan kontrak integrasi Supabase untuk 7 anggota kelompok. Pemetaan data di bawah mengikuti file SQL repository, termasuk aturan role, Row Level Security (RLS), view, RPC, dan Storage. Jangan menambahkan tabel, kolom, atau fungsi baru hanya karena suatu screen membutuhkan data; periksa pemetaan yang sudah ada terlebih dahulu.

## 1. Referensi dan sumber schema

- Repository GitHub: https://github.com/Dhana027/KoneksiAlumniTekBer5.git
- Desain Figma: https://www.figma.com/design/BtRLlcbWcaWvqojHzo1bJt/TEKBER-KonekSI-Alumni?node-id=0-1&t=pQpjYGcroozlfK7l-1
- Spreadsheet Week 12: https://docs.google.com/spreadsheets/d/1BMxH-H1XRDVthd0kWetXuCB8FgWdgnCfz4HAtQcm37Y/edit?usp=sharing
- Supabase project: https://fswqzlaoelbaotxvkddz.supabase.co

File SQL yang diperiksa pada branch `main`:

| File | Fungsi | Blob SHA yang diperiksa |
| --- | --- | --- |
| `supabase/sql/koneksi_alumni_basic.sql` | Membuat tabel dasar `departments`, `profiles`, `cv_documents`, trigger pembuatan profil, RLS, serta bucket `cv`. | `73513d8c252635acdaff89ab6c4d88d685c0b3d9` |
| `supabase/sql/20261129_01_koneksi_alumni_lanjutan.sql` | Menambahkan kolom profil, tabel fitur, view, RPC, trigger, policy RLS, dan bucket Storage tambahan. | `d6c35b2783f83bfabb6b3fd3763771fdac20b593` |

Tautan file SQL:

- https://github.com/Dhana027/KoneksiAlumniTekBer5/blob/main/supabase/sql/koneksi_alumni_basic.sql
- https://github.com/Dhana027/KoneksiAlumniTekBer5/blob/main/supabase/sql/20261129_01_koneksi_alumni_lanjutan.sql

**Batas verifikasi:** isi file SQL repository sudah diperiksa. Namun, koneksi yang tersedia belum berhasil melakukan introspeksi ke project Supabase live. Karena itu, dokumen ini dipastikan mengikuti SQL di branch `main`, tetapi status apakah kedua SQL tersebut sudah diterapkan seluruhnya pada project live tetap perlu dicek melalui Supabase Dashboard.

## 2. Pembagian fitur per anggota

Pembagian 59 frame Figma tetap mengikuti 8 kelompok fitur berikut. Ary menangani dua kelompok fitur yang jumlahnya lebih kecil dan file aplikasi global. Sandhika menjadi penjaga acuan integrasi/schema bersama; setiap pemilik fitur tetap bertanggung jawab atas repository data di fiturnya sendiri.

| Anggota | Fitur | Jumlah screen | Branch kerja yang disarankan |
| --- | --- | ---: | --- |
| Pradhana Tafindya Putra | Authentication | 12 | `feature/authentication-pradhana` |
| Ary Ratna Aida Safa | Beranda & Notifikasi, Kegiatan IKASI | 6 | `feature/home-ikasi-ary` |
| Muhammad Sandhika Setiawan | Kelola Akun | 12 | `feature/account-sandhika` |
| Tazkia Oktaviana Mardhotillah | Portofolio | 5 | `feature/portfolio-tazkia` |
| Ruminureast Channing | Mentoring | 5 | `feature/mentoring-ruminureast` |
| Dziky Fajryan Noersyafitrah | Job Referral | 7 | `feature/job-referral-dziky` |
| Yossi Kurniawan | Direktori Koneksi | 12 | `feature/directory-yossi` |
| **Total** | **8 kelompok fitur** | **59** | |

Catatan koordinasi:

- Branch `progress/yossi-direktori-alumni` dan implementasi awal direktori yang sudah ada perlu dilanjutkan serta ditinjau; jangan ditimpa atau dihapus tanpa memindahkan perubahan yang masih dibutuhkan.
- Ary menjadi pemilik integrasi `main.dart`, router, navigasi utama, theme, dan widget lintas fitur. Anggota lain mengajukan perubahan file global melalui PR.
- Sandhika menjaga pemetaan SQL, kontrak data, dan pola akses Supabase bersama. Pemilik fitur masing-masing menulis dan menguji repository fitur mereka; Sandhika bukan satu-satunya orang yang harus menulis seluruh query aplikasi.
- Pembagian ini adalah pembagian implementasi berdasarkan desain dan struktur repository, bukan klaim bahwa semua pekerjaan Week 12 sudah selesai. Progres aktual tetap perlu dicocokkan dengan spreadsheet/logbook masing-masing.

## 3. Daftar screen Figma dan kontrak data per fitur

Nama file Dart di bawah adalah rekomendasi penamaan agar setiap screen mudah ditelusuri berdasarkan kode Figma. Nama file yang sudah ada di repository tidak perlu diganti secara massal tanpa koordinasi.

### 3.1 Pradhana Tafindya Putra — Authentication

Direktori target: `lib/features/authentication/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| AUTH-01 | Splash Screen | `2481:5635` | `auth_01_splash_screen.dart` |
| AUTH-02 | Landing Page | `2481:5671` | `auth_02_landing_screen.dart` |
| AUTH-03 | Login | `2481:5853` | `auth_03_login_screen.dart` |
| AUTH-04 | Login – Gagal | `2481:5929` | `auth_04_login_failed_screen.dart` |
| AUTH-05 | Lupa Kata Sandi | `2481:6018` | `auth_05_forgot_password_screen.dart` |
| AUTH-06 | Tautan Reset Terkirim | `2481:6067` | `auth_06_reset_sent_screen.dart` |
| AUTH-07 | Pilih Peran | `2481:6101` | `auth_07_select_role_screen.dart` |
| AUTH-08 | Identitas Mahasiswa | `2481:6178` | `auth_08_student_identity_screen.dart` |
| AUTH-09 | Identitas Alumni | `2481:6262` | `auth_09_alumni_identity_screen.dart` |
| AUTH-10 | Amankan Akun (Email & Kata Sandi) | `2481:6346` | `auth_10_secure_account_screen.dart` |
| AUTH-11 | Verifikasi Email (OTP) | `2481:6440` | `auth_11_email_otp_screen.dart` |
| AUTH-12 | Verifikasi Berhasil | `2481:6515` | `auth_12_verification_success_screen.dart` |

**Integrasi yang harus dibuat:**

- Login, registrasi, logout, reset kata sandi, dan verifikasi email dilakukan melalui **Supabase Auth**, bukan tabel buatan sendiri.
- `public.departments` hanya digunakan untuk mengambil pilihan departemen (`code`, `name`). Tabel ini dapat dibaca oleh `anon` dan `authenticated`.
- Saat pendaftaran berhasil, trigger `koneksi_on_auth_user_created` menjalankan `public.koneksi_create_profile()` untuk membuat `public.profiles`. Jangan melakukan `insert` atau `upsert` profil kedua kali dari halaman registrasi.
- Metadata registrasi yang dibaca trigger: `full_name` (fallback `name`), `account_type` (`mahasiswa` atau `alumni`), `nrp`, `department_code`, `entry_year`, dan `graduation_year`. `department_code` yang tidak dikenali akan memakai departemen `SI` sebagai fallback. Tahun diproses sebagai empat digit dalam rentang 1950–2100.
- Trigger `koneksi_profile_defaults` membuat satu baris `public.profile_settings` untuk profil baru. Jangan membuat baris pengaturan secara manual dari UI.
- Jika pengguna menyetujui syarat, gunakan RPC `accept_terms(p_version)` atau alur metadata yang memang sudah ditangani trigger; jangan membuat tabel persetujuan baru.
- OTP/verifikasi email mengikuti konfigurasi Supabase Auth. Tidak ada tabel OTP aplikasi tersendiri di SQL ini.

### 3.2 Ary Ratna Aida Safa — Beranda & Notifikasi

Direktori target: `lib/features/home_notifications/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| HOME-01 | Beranda (Home Dashboard) | `2481:6553` | `home_01_dashboard_screen.dart` |
| HOME-02 | Notifikasi | `2481:6775` | `home_02_notifications_screen.dart` |
| HOME-03 | Detail Notifikasi (Permintaan Mentoring) | `2481:6934` | `home_03_notification_detail_screen.dart` |

**Integrasi yang harus dibuat:**

- Ambil ringkasan akun dengan RPC `get_my_account_summary()`. Responsnya berisi `profile`, `settings`, `email`, `email_verified`, `permissions` (`is_admin`, `can_publish_activities`), dan `profile_completion`. RPC ini tidak mengembalikan daftar lowongan, mentor, kegiatan, atau jumlah notifikasi; data tersebut harus diambil dari sumber masing-masing.
- Beranda dapat mengambil data fitur dari view `member_directory`, `mentor_directory`, `job_directory` dan tabel `activities` (hanya kegiatan yang boleh dibaca sesuai RLS). Jangan menggunakan angka dummy sebagai statistik live.
- Daftar notifikasi dibaca dari `public.notifications` untuk `user_id` yang sedang login. Field penting: `category`, `event_type`, `title`, `body`, `resource_type`, `resource_id`, `read_at`, dan `created_at`.
- Tandai satu notifikasi dibaca dengan update `read_at` pada notifikasi milik pengguna. Tandai semua notifikasi dibaca dengan RPC `mark_all_notifications_read()`.
- Notifikasi dibuat oleh trigger/RPC saat ada aktivitas tertentu. Aplikasi tidak perlu melakukan insert notifikasi sendiri.
- Tombol tindakan pada detail notifikasi harus meneruskan ke pemilik fitur dan memakai RPC yang sesuai: mentoring ke `respond_mentoring`, koneksi ke `respond_connection`, dan referral ke `respond_referral`. Jangan mengubah status tabel request langsung dari layar notifikasi.

### 3.3 Muhammad Sandhika Setiawan — Kelola Akun

Direktori target: `lib/features/account/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| ACC-01 | Pengaturan Akun | `2481:7047` | `account_01_settings_screen.dart` |
| ACC-02 | Informasi Pribadi | `2481:7227` | `account_02_personal_info_screen.dart` |
| ACC-03 | Edit Informasi Pribadi | `2481:7358` | `account_03_edit_personal_info_screen.dart` |
| ACC-04 | Pendidikan & Karier (Alumni) | `2481:7450` | `account_04_alumni_education_career_screen.dart` |
| ACC-05 | Pendidikan & Karier (Mahasiswa) | `2481:7544` | `account_05_student_education_career_screen.dart` |
| ACC-06 | CV & Dokumen (Kosong) | `2481:7635` | `account_06_cv_empty_screen.dart` |
| ACC-07 | CV & Dokumen (Terunggah) | `2481:7739` | `account_07_cv_uploaded_screen.dart` |
| ACC-08 | Pratinjau CV | `2481:7878` | `account_08_cv_preview_screen.dart` |
| ACC-09 | Privasi & Notifikasi | `2481:7985` | `account_09_privacy_screen.dart` |
| ACC-10 | Preferensi Notifikasi | `2481:8068` | `account_10_notification_preferences_screen.dart` |
| ACC-11 | Ubah Kata Sandi | `2481:8146` | `account_11_change_password_screen.dart` |
| ACC-12 | Konfirmasi Keluar (Bottom Sheet) | `2481:8244` | `account_12_logout_confirmation.dart` |

**Integrasi yang harus dibuat:**

- Ringkasan akun: RPC `get_my_account_summary()`.
- Informasi pribadi: `public.profiles`. Pengguna hanya dapat membaca profil sendiri dan mengubah kolom yang diizinkan oleh grant SQL, yaitu `full_name`, `nrp`, `department_code`, `entry_year`, `graduation_year`, `phone`, `city`, `bio`, `company`, `job_title`, `avatar_path`, `linkedin_url`, `portfolio_url`, dan `interests`. Tidak ada operasi delete profil dari aplikasi.
- Pendidikan: CRUD `public.education_history` milik pengguna. Field: `institution`, `degree`, `field_of_study`, `start_year`, `end_year`, `description`. Validasi tahun dan urutan awal–akhir mengikuti constraint SQL.
- Pengalaman/karier: CRUD `public.experience_history` milik pengguna. Field: `position`, `organization`, `location`, `start_date`, `end_date`, `description`. `start_date` wajib dan `end_date` tidak boleh lebih awal.
- Keahlian: baca `public.skills`; hubungkan ke profil melalui `public.profile_skills`. Gunakan RPC `ensure_skill(p_name)` untuk memperoleh/membuat ID skill, lalu insert/delete relasi `profile_skills`. Jangan mengasumsikan tabel skill punya operasi CRUD bebas dari client.
- Pengaturan privasi/notifikasi: baca dan update kolom milik pengguna pada `public.profile_settings`: `show_in_directory`, `show_cv`, `allow_community_messages`, `notify_connections`, `notify_mentoring`, `notify_career`, `notify_activities`, dan `notify_email`. Baris pengaturan dibuat otomatis oleh trigger.
- Persetujuan syarat: RPC `accept_terms(p_version)`, yang mengisi `terms_accepted_at` dan `terms_version`.
- CV: metadata pada `public.cv_documents` dengan satu baris per pengguna (`user_id` adalah primary key). File pada bucket privat `cv`; maksimum 10 MB, tipe `application/pdf` atau DOCX. Upload/ganti/hapus file harus menjaga `storage_path` diawali UUID pengguna. Jangan membuat tabel riwayat CV tambahan.
- Avatar: file pada bucket privat `avatars`, maksimum 5 MB, JPEG/PNG; simpan path-nya pada `profiles.avatar_path`. Path harus diawali UUID pemilik.
- Ubah kata sandi dan logout menggunakan Supabase Auth (`updateUser` dan `signOut`), bukan kolom pada `profiles`.

### 3.4 Yossi Kurniawan — Direktori Koneksi

Direktori target: `lib/features/directory/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| DIR-01 | Talent Pool (Daftar Anggota) | `2481:8445` | `directory_01_talent_pool_screen.dart` |
| DIR-02 | Detail Profil Talent | `2481:8680` | `directory_02_talent_detail_screen.dart` |
| DIR-03 | Direktori Alumni (Daftar) | `2481:8938` | `directory_03_alumni_list_screen.dart` |
| DIR-04 | Pencarian Alumni | `2481:9096` | `directory_04_alumni_search_screen.dart` |
| DIR-05 | Hasil Pencarian – Keahlian | `2481:9246` | `directory_05_skill_search_results_screen.dart` |
| DIR-06 | Hasil Pencarian – Nama & Perusahaan | `2481:9357` | `directory_06_name_company_results_screen.dart` |
| DIR-07 | Filter Alumni | `2481:9507` | `directory_07_alumni_filter_screen.dart` |
| DIR-08 | Filter Alumni – Pilihan Aktif | `2481:9584` | `directory_08_active_filters_screen.dart` |
| DIR-09 | Hasil Filter Alumni | `2481:9663` | `directory_09_filtered_results_screen.dart` |
| DIR-10 | Profil Alumni | `2481:9790` | `directory_10_alumni_profile_screen.dart` |
| DIR-11 | Alumni Tidak Ditemukan | `2481:9996` | `directory_11_no_alumni_found_screen.dart` |
| DIR-12 | Gagal Memuat Direktori | `2481:10088` | `directory_12_load_error_screen.dart` |

**Integrasi yang harus dibuat:**

- Daftar/detail anggota menggunakan view `public.member_directory`, bukan query langsung untuk menampilkan semua kolom `profiles`. View hanya memproyeksikan kolom profil yang aman dan membatasi hasil bagi pengguna login: profil sendiri atau anggota yang mengaktifkan `show_in_directory`.
- Kolom view `member_directory`: `id`, `full_name`, `account_type`, `department_code`, `department_name`, `entry_year`, `graduation_year`, `city`, `bio`, `company`, `job_title`, `avatar_path`, `linkedin_url`, `portfolio_url`, `interests`, `skills`, `skill_ids`, `show_cv`.
- Daftar mentor memakai `public.mentor_directory`, yang menambahkan `mentor_headline`, `mentor_description`, `topics`, dan `is_available`. View ini hanya menampilkan mentor alumni yang tersedia atau profil mentor milik pengguna sendiri.
- Pencarian dan filter menggunakan RPC `search_members(p_query, p_account_type, p_entry_year, p_company, p_job_title, p_skill_ids, p_limit, p_offset)`. Filter nama/perusahaan/posisi/skill/account type/tahun masuk harus diterjemahkan ke parameter fungsi ini. `p_limit` dibatasi maksimum 100 oleh SQL.
- Pilihan skill dibaca dari `public.skills`. Riwayat kata kunci personal dapat disimpan di `public.search_history` milik pengguna.
- Tombol Connect menggunakan RPC `request_connection(p_recipient_id)`. Penerima menerima/menolak melalui `respond_connection(p_request_id, p_action)` dengan action `accept` atau `reject`; pengirim dapat `cancel`. Daftar koneksi yang sudah diterima dibaca dari view `public.my_connections`.
- Detail profil hanya boleh menampilkan data yang tersedia dari view dan tabel terkait berdasarkan RLS. Jangan menampilkan `phone`, email, atau NRP sebagai data publik. CV hanya dapat dibuka jika policy Storage mengizinkan (pemilik, pengaturan `show_cv` dan visibilitas direktori, atau relasi referral yang memenuhi syarat).
- Jika screen menyediakan tombol Message, fungsi backend yang tersedia adalah `send_message(p_recipient_id, p_body)`. Namun, desain 59 frame ini belum memiliki screen daftar percakapan/chat tersendiri; jangan mengklaim modul chat lengkap selesai hanya karena RPC tersedia.

### 3.5 Tazkia Oktaviana Mardhotillah — Portofolio

Direktori target: `lib/features/portfolio/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| PRT-01 | Daftar Portofolio | `2481:10181` | `portfolio_01_list_screen.dart` |
| PRT-02 | Detail Portofolio | `2481:10329` | `portfolio_02_detail_screen.dart` |
| PRT-03 | Tambah Portofolio | `2481:10481` | `portfolio_03_create_screen.dart` |
| PRT-04 | Edit Portofolio | `2481:10600` | `portfolio_04_edit_screen.dart` |
| PRT-05 | Konfirmasi Hapus Portofolio | `2481:10718` | `portfolio_05_delete_confirmation.dart` |

**Integrasi yang harus dibuat:**

- CRUD item menggunakan `public.portfolios`. Field: `title`, `description`, `project_role`, `project_url`, `started_on`, `finished_on`, `technologies`, `is_published`, `is_featured`.
- Data milik sendiri dapat dibaca dan dikelola oleh pemilik. Portofolio pengguna lain hanya dapat dibaca apabila `is_published = true` dan profil pemilik dapat dilihat melalui aturan direktori.
- Metadata file pada `public.portfolio_files`, terhubung ke `portfolios` melalui pasangan `portfolio_id` dan `user_id`. Field: `file_name`, `storage_path`, `mime_type`, `file_size`, `position`.
- File di bucket privat `portfolios`, maksimum 10 MB per file, MIME `application/pdf`, `image/jpeg`, atau `image/png`. Path harus berbentuk `user_uuid/portfolio_uuid/file_name`.
- Ketika menghapus portofolio, periksa file terkait dan hapus objek Storage serta metadata file dengan urutan yang sesuai. Jangan menyimpan file sebagai URL publik.

### 3.6 Ruminureast Channing — Mentoring

Direktori target: `lib/features/mentoring/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| MEN-01 | Mentoring Hub (Daftar Mentor) | `2481:10881` | `mentoring_01_hub_screen.dart` |
| MEN-02 | Formulir Pengajuan Mentoring | `2481:11072` | `mentoring_02_request_form_screen.dart` |
| MEN-03 | Konfirmasi Pengajuan Mentoring | `2481:11190` | `mentoring_03_request_confirmation_screen.dart` |
| MEN-04 | Daftar Pengajuan Mentoring | `2481:11251` | `mentoring_04_my_requests_screen.dart` |
| MEN-05 | Detail / Status Mentoring | `2481:11455` | `mentoring_05_request_detail_screen.dart` |

**Integrasi yang harus dibuat:**

- Daftar mentor dari `public.mentor_directory`.
- Profil dan jadwal mentor: `public.mentor_profiles` serta `public.mentor_slots`. Pembuatan dan pengelolaan profil/jadwal hanya untuk alumni pemilik profil. Slot yang sudah dibooking tidak boleh diubah sehingga jadwal sesi yang diterima tidak berubah diam-diam.
- Mahasiswa mengajukan permintaan melalui RPC `request_mentoring(p_mentor_id, p_goals, p_preparation, p_availability_notes, p_slot_id, p_proposed_start, p_proposed_end)`. Fungsi memeriksa role mahasiswa, ketersediaan mentor, slot, dan bentrok jadwal.
- Daftar/detail permintaan dibaca dari `public.mentoring_requests` untuk pihak yang terlibat (`student_id` atau `mentor_id`). Tidak ada grant insert/update/delete langsung untuk aplikasi; jangan menulis status request secara langsung.
- Respons dan perubahan status melalui RPC `respond_mentoring(p_request_id, p_action, p_note, p_start, p_end, p_meeting_url)`. Action yang dikenal: `accept`, `reject`, `cancel`, `complete`, `set_meeting`.
- `accept` hanya dilakukan mentor untuk permintaan pending dan wajib memiliki waktu konfirmasi valid di masa depan. `reject` hanya mentor; `cancel` dapat dilakukan peserta pada status pending/accepted; `complete` hanya mentor setelah sesi berakhir; `set_meeting` hanya mentor pada sesi accepted.
- SQL secara otomatis membuat notifikasi kepada pihak terkait. UI cukup menampilkan hasil/status RPC dan menangani error yang dikembalikan database.

### 3.7 Dziky Fajryan Noersyafitrah — Job Referral

Direktori target: `lib/features/job_referral/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| JOB-01 | Job Referrals (Daftar Lowongan) | `2481:11641` | `job_01_referral_list_screen.dart` |
| JOB-02 | Detail Lowongan | `2481:11825` | `job_02_job_detail_screen.dart` |
| JOB-03 | Form Pengajuan Referral | `2481:12027` | `job_03_referral_request_form_screen.dart` |
| JOB-04 | Konfirmasi Pengajuan Referral | `2481:12107` | `job_04_referral_confirmation_screen.dart` |
| JOB-05 | Daftar Pengajuan Referral | `2481:12168` | `job_05_my_requests_screen.dart` |
| JOB-06 | Detail / Status Referral | `2481:12321` | `job_06_referral_status_screen.dart` |
| JOB-07 | Tambah Job Referral (Alumni) | `2481:12487` | `job_07_create_job_screen.dart` |

**Integrasi yang harus dibuat:**

- Daftar/detail lowongan menggunakan view `public.job_directory`, yang menambahkan nama dan avatar pemberi referral dari profil. View memperlihatkan lowongan `published`/`closed` dan lowongan milik sendiri. Lowongan `draft` hanya tampak bagi pemiliknya.
- Alumni mengelola lowongan sendiri pada `public.jobs`. Field penting: `title`, `company`, `location`, `employment_type`, `workplace`, `description`, `responsibilities`, `qualifications`, `benefits`, `application_url`, `closes_at`, `allows_referral`, `is_highlighted`, `status`. Pilihan status: `draft`, `published`, `closed`.
- Mahasiswa mengajukan referral melalui RPC `request_referral(p_job_id, p_motivation)`. Fungsi hanya menerima mahasiswa, memastikan lowongan published, referral diizinkan, belum melewati `closes_at`, dan pemilik lowongan merupakan alumni.
- Fungsi `request_referral` otomatis menyalin `file_name` dan `storage_path` dari `cv_documents` milik mahasiswa ke `referral_requests` jika dokumen CV tersedia. Form referral tidak perlu menambah kolom/file CV baru di tabel.
- Daftar/detail pengajuan memakai `public.referral_requests`, yang hanya dapat dibaca mahasiswa pemohon dan alumni tujuan. Tidak ada insert/update/delete langsung dari client.
- Perubahan status melalui RPC `respond_referral(p_request_id, p_status, p_note)`. Alumni tujuan dapat memakai `in_review`, `approved`, atau `rejected`; mahasiswa pemohon dapat memakai `cancelled`.
- Status referral: `pending`, `in_review`, `approved`, `rejected`, `cancelled`. Tombol Ajukan Referral harus dinonaktifkan jika lowongan sudah closed, `allows_referral = false`, atau batas waktu sudah lewat.

### 3.8 Ary Ratna Aida Safa — Kegiatan IKASI

Direktori target: `lib/features/ikasi_activities/screens/`

| Kode | Frame Figma | Node ID | File Dart |
| --- | --- | --- | --- |
| IKS-01 | Daftar Aktivitas IKASI | `2481:12619` | `ikasi_01_activity_list_screen.dart` |
| IKS-02 | Detail Aktivitas IKASI | `2481:12819` | `ikasi_02_activity_detail_screen.dart` |
| IKS-03 | Buat Aktivitas IKASI | `2481:12956` | `ikasi_03_create_activity_screen.dart` |

**Integrasi yang harus dibuat:**

- Daftar kegiatan dan detail menggunakan `public.activities`. Kategori yang diizinkan: `seminar`, `workshop`, `career`; status: `draft`, `published`, `cancelled`.
- Pengguna umum yang login hanya membaca kegiatan published sesuai RLS. Draft dapat dilihat pengelola yang berwenang.
- Hak publikasi ditentukan melalui `koneksi_private.member_permissions` dan helper `is_activity_contributor()`/`is_admin()`. Tabel private ini tidak boleh dibaca langsung dari aplikasi. Status izin ditampilkan dari bagian `permissions` pada `get_my_account_summary()`.
- Buat/edit/hapus kegiatan mengikuti policy RLS. Pembuatan hanya untuk kontributor, perubahan dan penghapusan hanya untuk pengelola kegiatan atau admin.
- Foto kegiatan menggunakan `public.activity_photos` dan bucket privat `activity-photos`: JPEG/PNG, maksimal 5 MB per file, posisi 1–5 per aktivitas, path `user_uuid/activity_uuid/file_name`.
- Tautan eksternal menggunakan `public.activity_links` (`title`, `url`, `position`). URL harus diawali `http://` atau `https://`.
- Jika screen nanti mencakup undangan, gunakan RPC `invite_to_activity(p_activity_id, p_user_ids)`. Fungsi hanya untuk pengelola kegiatan yang sudah published dan membatasi maksimal 200 penerima per pemanggilan. Fitur undangan bukan screen tersendiri dalam 59 frame yang dipetakan saat ini.

## 4. Inventaris schema yang tersedia

### 4.1 Tabel publik

SQL dasar dan migration lanjutan menyediakan tabel publik berikut. Gunakan nama tabel dan kolom sesuai SQL, termasuk huruf kecil dan underscore.

| Kelompok | Tabel | Kegunaan |
| --- | --- | --- |
| Akun | `departments` | Referensi departemen (`code`, `name`). |
| Akun | `profiles` | Data profil, role, identitas kampus, pendidikan ringkas, pekerjaan, avatar, tautan, dan minat. PK `id` merujuk `auth.users.id`. |
| Akun | `profile_settings` | Preferensi privasi, notifikasi, dan persetujuan syarat; satu baris per pengguna. |
| Akun | `cv_documents` | Metadata satu CV aktif per pengguna (`user_id` adalah PK). |
| Pendidikan/skill | `education_history` | Riwayat pendidikan per pengguna. |
| Pendidikan/skill | `experience_history` | Riwayat pengalaman kerja/organisasi per pengguna. |
| Pendidikan/skill | `skills` | Master daftar keahlian. |
| Pendidikan/skill | `profile_skills` | Relasi many-to-many profil dan skill. |
| Direktori | `search_history` | Riwayat kata kunci pencarian per pengguna. |
| Portofolio | `portfolios` | Data item portofolio milik pengguna. |
| Portofolio | `portfolio_files` | Metadata file milik item portofolio. |
| Mentoring | `mentor_profiles` | Profil alumni yang menjadi mentor. |
| Mentoring | `mentor_slots` | Jadwal yang disediakan mentor. |
| Mentoring | `mentoring_requests` | Pengajuan dan status sesi mentoring. |
| Karier | `jobs` | Lowongan yang diposting alumni. |
| Karier | `referral_requests` | Pengajuan referral mahasiswa ke alumni. |
| IKASI | `activities` | Data kegiatan IKASI. |
| IKASI | `activity_photos` | Metadata foto kegiatan. |
| IKASI | `activity_links` | Tautan terkait kegiatan. |
| Koneksi/pesan | `connection_requests` | Permintaan koneksi antaranggota. |
| Koneksi/pesan | `conversations` | Relasi percakapan dua anggota. |
| Koneksi/pesan | `messages` | Pesan dalam percakapan. |
| Notifikasi | `notifications` | Notifikasi personal per pengguna. |

### 4.2 View publik yang disediakan

View berikut sudah dibuat oleh migration. Gunakan view ini untuk kebutuhan baca yang memang disediakan; jangan membuat view pengganti dari query tabel profil yang lebih luas.

| View | Kegunaan dan catatan |
| --- | --- |
| `member_directory` | Proyeksi kolom profil yang aman dan data skill; hanya anggota yang mengaktifkan `show_in_directory` atau profil sendiri. |
| `mentor_directory` | `member_directory` ditambah informasi mentor; hanya mentor alumni yang tersedia atau profil mentor sendiri. |
| `my_connections` | Daftar koneksi accepted milik pengguna yang sedang login. |
| `my_conversations` | Ringkasan percakapan dan anggota lain, pesan terakhir, waktu terakhir, serta jumlah pesan belum dibaca. |
| `job_directory` | Lowongan published/closed dan lowongan milik sendiri, dilengkapi nama serta avatar pemilik lowongan. |

### 4.3 Tabel internal — jangan diakses langsung dari Flutter

- `koneksi_private.member_permissions`: hak admin dan hak memublikasikan aktivitas. Baca hasil izin melalui `get_my_account_summary()`.
- `koneksi_private.schema_migrations`: catatan versi migration yang diterapkan.

Schema `koneksi_private` bukan API aplikasi. Jangan menjalankan select/insert/update dari client Flutter ke tabel internal tersebut.

## 5. Matriks operasi data dan batas akses

Matriks ini merangkum grant dan policy RLS setelah kedua file SQL diterapkan secara berurutan. Hak akses aktual tetap diputuskan oleh database; menyembunyikan tombol di UI bukan pengganti RLS.

| Sumber | Read | Create / Update / Delete dari aplikasi | Ketentuan penting |
| --- | --- | --- | --- |
| `departments` | Ya, termasuk anon | Tidak | Data referensi pilihan departemen. |
| `profiles` | Profil sendiri | Update kolom yang diizinkan saja | Profil dibuat oleh trigger Auth; tidak membuat profil manual. Tidak ada delete profil dari UI. |
| `profile_settings` | Milik sendiri | Update kolom preferensi yang diizinkan | Baris dibuat otomatis setelah profil dibuat. Persetujuan terms lewat RPC. |
| `cv_documents` | Milik sendiri; CV orang lain hanya saat policy mengizinkan | CRUD metadata/file sesuai ownership dan Storage policy | Satu record per pengguna; bucket `cv` privat. |
| `education_history` | Milik sendiri atau data profil yang boleh dilihat | CRUD milik sendiri | RLS menentukan apakah pengguna lain dapat membaca. |
| `experience_history` | Milik sendiri atau data profil yang boleh dilihat | CRUD milik sendiri | RLS menentukan apakah pengguna lain dapat membaca. |
| `skills` | Semua pengguna authenticated | Tidak langsung | Tambah/ambil master skill melalui `ensure_skill(p_name)`. |
| `profile_skills` | Milik sendiri atau profil yang boleh dilihat | Insert/delete milik sendiri | Tidak ada kebutuhan update row; relasi ditambah/dihapus. |
| `search_history` | Milik sendiri | CRUD milik sendiri | Tidak dapat membaca riwayat pengguna lain. |
| `portfolios` | Milik sendiri; milik orang lain jika published dan profil terlihat | CRUD milik sendiri | Portofolio privat tidak tampil di direktori pengguna lain. |
| `portfolio_files` | Jika pemilik atau portfolio boleh dilihat | CRUD metadata milik sendiri | File di bucket privat dan terikat ke `portfolio_id` serta `user_id`. |
| `mentor_profiles` | Milik sendiri atau mentor tersedia yang terlihat | CRUD milik sendiri untuk alumni | Pengelolaan mentor dibatasi role alumni. |
| `mentor_slots` | Milik mentor atau slot terbuka yang memenuhi policy | CRUD jadwal milik mentor alumni | Trigger mencegah perubahan tertentu ketika slot sudah dibooking. |
| `mentoring_requests` | Mahasiswa dan mentor yang terlibat | Tidak langsung | Create/status melalui `request_mentoring` dan `respond_mentoring`. |
| `jobs` | Published/closed atau milik sendiri | CRUD lowongan milik alumni | Role alumni dan status lowongan dicek RLS/RPC. |
| `referral_requests` | Mahasiswa dan alumni yang terlibat | Tidak langsung | Create/status melalui `request_referral` dan `respond_referral`. |
| `activities` | Published atau pengelola/admin yang berwenang | Create/update/delete sesuai permission | Hak kontributor/admin diperiksa database. |
| `activity_photos` | Foto kegiatan published atau pengelola | Insert/update/delete sesuai pengelolaan kegiatan | Foto menggunakan bucket privat `activity-photos`. |
| `activity_links` | Tautan kegiatan published atau pengelola | Kelola sesuai pengelolaan kegiatan | Relasi ke `activities`. |
| `connection_requests` | Pengirim dan penerima | Tidak langsung | Request/respond/cancel melalui RPC koneksi. |
| `conversations` | Kedua anggota percakapan | Dibuat melalui alur `send_message` | Jangan membuat percakapan dari client secara manual. |
| `messages` | Anggota percakapan | Kirim/baca melalui RPC | `send_message` untuk mengirim; `mark_conversation_read` untuk tandai terbaca. |
| `notifications` | Pemilik notifikasi | Update `read_at`, delete milik sendiri; insert bukan dari UI | Notifikasi dihasilkan oleh trigger/RPC. Tandai semua dibaca melalui RPC. |

## 6. Daftar RPC publik yang memang tersedia

Nama dan parameter RPC harus ditulis persis seperti di bawah. Jangan memanggil helper dalam schema `koneksi_private` dari Flutter.

| RPC | Parameter | Kegunaan |
| --- | --- | --- |
| `get_my_account_summary` | tanpa parameter | Ringkasan profil, setting, email/verifikasi, permissions, dan persentase kelengkapan profil. |
| `accept_terms` | `p_version` | Menyimpan versi syarat yang disetujui. |
| `search_members` | `p_query`, `p_account_type`, `p_entry_year`, `p_company`, `p_job_title`, `p_skill_ids`, `p_limit`, `p_offset` | Pencarian dan filter direktori anggota. |
| `ensure_skill` | `p_name` | Mendapatkan atau membuat satu master skill dan mengembalikan UUID. |
| `request_connection` | `p_recipient_id` | Mengirim permintaan koneksi. |
| `respond_connection` | `p_request_id`, `p_action` | Menerima/menolak permintaan (`accept`/`reject`) atau membatalkan (`cancel`) sesuai pihak dan status. |
| `send_message` | `p_recipient_id`, `p_body` | Membuat/menggunakan percakapan dan mengirim pesan, jika kebijakan pesan penerima mengizinkan. |
| `mark_conversation_read` | `p_conversation_id` | Menandai pesan dari pihak lain sebagai terbaca. |
| `mark_all_notifications_read` | tanpa parameter | Menandai seluruh notifikasi milik pengguna sebagai dibaca. |
| `request_mentoring` | `p_mentor_id`, `p_goals`, `p_preparation`, `p_availability_notes`, `p_slot_id`, `p_proposed_start`, `p_proposed_end` | Mengajukan sesi mentoring sebagai mahasiswa. |
| `respond_mentoring` | `p_request_id`, `p_action`, `p_note`, `p_start`, `p_end`, `p_meeting_url` | Mengelola respons dan status sesi mentoring. |
| `request_referral` | `p_job_id`, `p_motivation` | Mengajukan referral sebagai mahasiswa; metadata CV diambil dari `cv_documents` jika tersedia. |
| `respond_referral` | `p_request_id`, `p_status`, `p_note` | Alumni memproses referral atau mahasiswa membatalkan. |
| `invite_to_activity` | `p_activity_id`, `p_user_ids` | Mengundang anggota ke aktivitas published; maksimal 200 penerima per pemanggilan. |

Fungsi `koneksi_create_profile()` adalah trigger function, bukan endpoint yang dipanggil UI secara langsung. Fungsi lain dalam schema `koneksi_private` juga merupakan helper internal.

## 7. Storage dan validasi file

Semua bucket berikut diset privat (`public = false`). Gunakan Supabase Storage dengan sesi pengguna dan signed URL yang masa berlakunya terbatas jika dibutuhkan untuk preview/download.

| Bucket | Jenis file | Batas ukuran | Format path |
| --- | --- | ---: | --- |
| `cv` | PDF, DOCX | 10 MB | `user_uuid/file_name` |
| `avatars` | JPEG, PNG | 5 MB | `user_uuid/file_name` |
| `portfolios` | PDF, JPEG, PNG | 10 MB | `user_uuid/portfolio_uuid/file_name` |
| `activity-photos` | JPEG, PNG | 5 MB | `user_uuid/activity_uuid/file_name` |

Catatan:

- Simpan path Storage ke kolom metadata yang memang disediakan (`profiles.avatar_path`, `cv_documents.storage_path`, `portfolio_files.storage_path`, `activity_photos.storage_path`).
- Jangan mengubah bucket menjadi public hanya agar `Image.network` dapat membaca file.
- File CV orang lain hanya dapat dibaca jika policy `can_view_cv` mengizinkan, termasuk kondisi `show_cv`/visibilitas direktori atau relasi referral yang memenuhi syarat.
- Avatar anggota lain dapat dibaca melalui policy hanya jika path tersebut memang digunakan oleh profil yang dapat dilihat, anggota terhubung, atau berada dalam percakapan bersama.
- Hapus metadata dan objek Storage dengan urutan yang tidak meninggalkan file yatim. Perhatikan foreign key sebelum menghapus parent record.

## 8. Struktur kode Flutter dan tanggung jawab file bersama

Gunakan pola berikut sebagai target yang diselaraskan dengan struktur repository saat ini. Tidak perlu memindahkan semua file existing sekaligus; lakukan migrasi folder secara bertahap agar tidak menimbulkan konflik merge.

```text
lib/
  main.dart
  app/
    koneksi_app.dart
    app_router.dart
    main_navigation_shell.dart
  core/
    theme/
      app_colors.dart
      app_theme.dart
    services/
      supabase_service.dart
    widgets/
      loading_state.dart
      empty_state.dart
      error_state.dart
      primary_button.dart
      labeled_field.dart
  features/
    authentication/
      screens/
      data/auth_repository.dart
      models/
    home_notifications/
      screens/
      data/home_repository.dart
      data/notification_repository.dart
    account/
      screens/
      data/account_repository.dart
      models/
    directory/
      screens/
      data/directory_repository.dart
      models/
    portfolio/
      screens/
      data/portfolio_repository.dart
    mentoring/
      screens/
      data/mentoring_repository.dart
    job_referral/
      screens/
      data/job_referral_repository.dart
    ikasi_activities/
      screens/
      data/activity_repository.dart
```

Pemilik file global:

| File | Penanggung jawab | Aturan |
| --- | --- | --- |
| `lib/main.dart` | Ary Ratna Aida Safa | Inisialisasi Supabase satu kali dan entry point. Pertahankan URL project serta publishable/anon key yang sudah benar. |
| `lib/app/koneksi_app.dart` | Ary Ratna Aida Safa | `MaterialApp`, theme, initial route. |
| `lib/app/app_router.dart` | Ary Ratna Aida Safa | Registrasi screen/route. Pemilik fitur mengirim route dan widget yang siap diintegrasikan. |
| `lib/app/main_navigation_shell.dart` | Ary Ratna Aida Safa | Bottom navigation utama sesuai Figma. |
| `lib/core/theme/` dan `lib/core/widgets/` | Ary Ratna Aida Safa | Komponen visual lintas fitur. Hindari duplikasi widget. |
| `lib/core/services/supabase_service.dart` | Muhammad Sandhika Setiawan | Pola akses client/config bersama; jangan membuat instance client baru per screen. |
| `lib/features/<fitur>/data/` | Pemilik fitur masing-masing | Implementasi query/RPC/Storage sesuai bagian kontrak data pada dokumen ini. |
| Perubahan SQL/migration | Sandhika sebagai koordinator review, disetujui kelompok | Tidak ada anggota yang mengubah schema live tanpa review, backup, dan kesepakatan kelompok. |

Ketentuan kode:

1. `Supabase.initialize(...)` dilakukan satu kali. Akses client melalui `Supabase.instance.client` atau service bersama.
2. Screen hanya mengelola UI dan state; query Supabase diletakkan di repository/data layer milik fitur.
3. Jangan memakai service-role key di aplikasi Flutter. Aplikasi menggunakan publishable/anon key; otorisasi tetap diproteksi RLS/RPC.
4. Gunakan field, view, dan nama RPC dari SQL. Jangan membuat nama kolom/function berdasarkan tebakan.
5. Jangan melakukan insert/update langsung untuk `mentoring_requests`, `referral_requests`, `connection_requests`, `messages`, atau operasi bisnis lain yang sudah disediakan RPC.
6. Setiap operasi async memiliki loading, success, empty, error, dan retry state yang relevan.

## 9. Catatan penting untuk fitur yang belum menjadi screen Figma

- Database sudah memiliki `conversations`, `messages`, view `my_conversations`, serta RPC `send_message` dan `mark_conversation_read`.
- Namun, 59 frame pada page Figma `TEKBER KONEKSI FINAL` tidak mencakup screen daftar percakapan dan detail chat.
- Karena itu, fitur messaging dapat dipakai untuk aksi Message dari Direktori bila memang ada pada desain/alur yang disetujui, tetapi pembuatan modul chat penuh harus menjadi scope tambahan dan membutuhkan desain/screen yang disepakati. Jangan menambahkan screen baru ke hitungan 59 tanpa persetujuan kelompok.
- SQL tidak menyediakan tabel pembayaran, alamat, atau sistem transaksi belanja; jangan menambah fitur tersebut ke implementasi KonekSI Alumni tanpa kebutuhan dan schema baru yang disetujui.

## 10. Alur Git kolaborasi

### 10.1 Setup awal — koordinator saja

```bash
git clone https://github.com/Dhana027/KoneksiAlumniTekBer5.git
cd KoneksiAlumniTekBer5

git switch main
git pull origin main

# Buat develop satu kali jika belum tersedia.
git switch -c develop
git push -u origin develop
```

Jika `develop` sudah ada, jangan membuat branch kedua dengan nama yang sama.

### 10.2 Setiap anggota membuat branch fitur

```bash
git fetch origin
git switch develop
git pull origin develop

git switch -c feature/<fitur>-<nama-anggota>
```

Untuk Yossi, tinjau dulu branch lama `progress/yossi-direktori-alumni` sebelum memulai branch baru agar implementasi yang sudah ada tidak hilang.

### 10.3 Commit dan pull request

```bash
git status
git add lib/features/<fitur>/ assets/images/<fitur>/
git commit -m "feat(<fitur>): implement screens and Supabase data"
git push -u origin feature/<fitur>-<nama-anggota>
```

Buat PR dengan base `develop`. Cantumkan kode screen, tabel/view/RPC yang digunakan, bukti UI, hasil `flutter analyze`, hasil test, serta status uji RLS/Storage. Jangan menyatakan integrasi database selesai bila yang diuji baru UI atau mock data.

### 10.4 Sinkronisasi dengan develop

```bash
git fetch origin
git switch feature/<fitur>-<nama-anggota>
git merge origin/develop

# Selesaikan konflik, lalu:
git status
git add <file-yang-sudah-diperbaiki>
git commit -m "chore: sync develop into feature branch"
git push
```

Jangan menggunakan `git push --force` pada branch bersama. Konflik pada `main.dart`, router, theme, `pubspec.yaml`, service Supabase, dan SQL diselesaikan bersama pemilik file.

## 11. Checklist sebelum PR

- [ ] Frame dan alur screen sudah sesuai kode/node Figma.
- [ ] Data list memakai tabel/view yang benar, bukan mock data.
- [ ] Form menulis ke tabel yang benar atau memanggil RPC yang diwajibkan.
- [ ] Tidak ada direct insert/update ke tabel request/message yang seharusnya lewat RPC.
- [ ] Kolom dan nama parameter RPC sama persis dengan SQL.
- [ ] RLS diuji dengan akun/role yang sesuai, bukan hanya akun admin.
- [ ] Data profil privat (email, telepon, NRP) tidak bocor ke direktori publik.
- [ ] File disimpan ke bucket privat dengan path, tipe, dan batas ukuran yang sesuai.
- [ ] Loading, empty, error, success, retry, dan validasi form tersedia.
- [ ] `flutter analyze` tidak menghasilkan error baru.
- [ ] `flutter test` dan uji alur utama berhasil.
- [ ] PR mencantumkan tabel/view/RPC/Storage yang digunakan dan hasil uji database.

## 12. Revisi logbook Week 13

Gunakan catatan berikut sebagai format aktivitas yang bisa disesuaikan dengan pekerjaan yang benar-benar dikerjakan. Jangan mencatat integrasi/CRUD sebagai selesai sebelum diuji.

| Kode aktivitas | Aktivitas | Bukti |
| --- | --- | --- |
| W13-01 | Meninjau frame Figma dan kontrak data SQL sesuai pembagian fitur. | Kode screen, nama tabel/view/RPC, struktur folder. |
| W13-02 | Mengimplementasikan UI screen dan navigasi fitur. | Screenshot emulator/device dan file Dart. |
| W13-03 | Membuat repository data dan menghubungkan screen ke Supabase. | Daftar query/RPC/Storage yang digunakan. |
| W13-04 | Menguji akses RLS dan validasi berdasarkan role pengguna. | Bukti uji mahasiswa, alumni, pengguna tanpa izin. |
| W13-05 | Menguji CRUD atau alur RPC sesuai hak akses database. | Bukti operasi berhasil/gagal sesuai policy. |
| W13-06 | Menambahkan state loading, empty, error, success, dan retry. | Screenshot state dan hasil uji. |
| W13-07 | Review, `flutter analyze`, test, commit, push, dan PR. | Hash commit, URL PR, hasil analisis/test. |

Format logbook tiap anggota: **tanggal — kode screen — aktivitas yang benar-benar dilakukan — file yang diubah — tabel/view/RPC/Storage yang digunakan — operasi yang diuji — kendala — solusi — bukti/commit**.

## 13. Catatan audit source code dan shared widget

### Commit login yang diperiksa

Commit `749cdd1adcc1fff2ca7be72fe24e37220508ab39`:

https://github.com/Dhana027/KoneksiAlumniTekBer5/commit/749cdd1adcc1fff2ca7be72fe24e37220508ab39

File yang tercatat pada commit tersebut adalah `lib/login_page.dart`, `lib/register_role_page.dart`, dan `lib/register_credentials_page.dart`. Ketiganya menggunakan import `../shared/app_widgets.dart`. Pada tree `main` yang diperiksa, file `app_widgets.dart` tidak ditemukan di lokasi tersebut. Jika implementasi bersama disepakati berada di `lib/shared/app_widgets.dart`, import dari file yang berada langsung di `lib/` harus disesuaikan menjadi `shared/app_widgets.dart` atau package import yang benar.

Widget/token yang dirujuk oleh halaman login/registrasi adalah `BrandMark`, `AppFeedback`, `LabeledField`, `PrimaryButton`, serta warna `teal`, `ink`, dan `muted`. Definisi komponen tersebut perlu disatukan dan tidak diduplikasi di setiap screen.

### Widget reusable yang sudah terlihat di tree main saat audit sebelumnya

| File | Komponen | Penggunaan |
| --- | --- | --- |
| `lib/theme/app_colors.dart` | `AppColors` | Token warna aplikasi. |
| `lib/theme/app_theme.dart` | `AppTheme` | Theme global. |
| `lib/widgets/koneksi_app_bar.dart` | `KoneksiAppBar` | App bar. |
| `lib/widgets/sub_page_header.dart` | `SubPageHeader` | Header subhalaman dan tombol kembali. |
| `lib/widgets/account_menu_tile.dart` | `AccountMenuTile` | Item menu pengaturan akun. |
| `lib/widgets/profile_info_row.dart` | `ProfileInfoRow` | Baris informasi profil. |
| `lib/widgets/info_notice_box.dart` | `InfoNoticeBox` | Catatan/informasi. |

Audit ini adalah catatan dari tree `main` pada pemeriksaan sebelumnya; cek ulang file sebelum membuat komponen baru agar tidak menduplikasi perubahan terbaru.

---

**Ringkasan:** UI dan pembagian fitur mengikuti 59 frame Figma. Kontrak integrasi mengikuti dua file SQL repository di atas. Operasi tabel yang dibatasi RLS harus tetap mengikuti aturan pemilik/role, dan operasi bisnis yang sudah disediakan RPC wajib dipanggil melalui RPC tersebut. Dokumen ini tidak mengubah repository, database, branch, commit, atau Pull Request.
