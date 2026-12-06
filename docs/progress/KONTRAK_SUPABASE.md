# Kontrak Supabase untuk paket tujuh anggota

Acuan: commit main `72436f48a086128f60be4072a2a9ca79e435bc58`. Kedua file SQL tetap identik dengan repository:

| File | Git blob SHA |
| --- | --- |
| `supabase/sql/koneksi_alumni_basic.sql` | `73513d8c252635acdaff89ab6c4d88d685c0b3d9` |
| `supabase/sql/20261129_01_koneksi_alumni_lanjutan.sql` | `d6c35b2783f83bfabb6b3fd3763771fdac20b593` |

| Pemilik | Baca | Operasi utama |
| --- | --- | --- |
| Pradhana | departments, Supabase Auth | signUp metadata; trigger membuat profil/pengaturan; OTP, login, reset, logout |
| Sandhika | get_my_account_summary; CV, pendidikan, pengalaman, skill sendiri | PATCH profil/pengaturan hanya kolom yang diberi grant; accept_terms untuk persetujuan |
| Yossi | member_directory, skills, search_history, my_conversations | search_members, request_connection, respond_connection, send_message, mark_conversation_read |
| Tazkia | portfolios dan portfolio_files sesuai RLS | CRUD portofolio; bucket portfolios dengan path pemilik/portofolio/file |
| Ruminureast | mentor_directory, mentor_slots, mentoring_requests sesuai RLS | request_mentoring dan respond_mentoring; profil/slot mentor milik sendiri |
| Dziky | job_directory dan referral_requests sesuai RLS | request_referral(p_job_id,p_motivation); respond_referral(p_request_id,p_status,p_note) |
| Ary | activities, notifications dan view direktori untuk beranda | mark_all_notifications_read; read_at; RPC respons permintaan; CRUD kegiatan/foto/link bagi role yang berhak |

- Tidak ada DDL atau RPC baru pada update. Tidak ada akses client ke schema koneksi_private.
- Jangan melakukan insert/upsert profil atau pengaturan saat registrasi. Trigger SQL menangani baris awal. Persetujuan masuk metadata accepted_terms/terms_version atau RPC accept_terms.
- Pembaruan profil/pengaturan tidak mengirim id, user_id, account_type, created_at, updated_at, atau terms_accepted_at sebagai kolom PATCH. Pendidikan dan pengalaman memakai tabel masing-masing bila ditambahkan di UI berikutnya.
- Tabel mentoring_requests, referral_requests, connection_requests, conversations dan messages tidak ditulis langsung dari alur fitur baru. Gunakan RPC yang ada.
- Query direktori tidak membuka email, phone atau NRP anggota lain. Data kontak pribadi tetap berada di akun sendiri. signed URL CV juga tunduk pada izin Storage server.
- Adapter IKASI memakai location serta activity_photos/activity_links. Adapter Home memakai company, workplace, mentor_headline dan avatar_path; nama kolom lama yang tidak ada di SQL sudah diperbaiki.
- Semua bucket privat: cv (PDF/DOCX, 10 MB), avatars (JPEG/PNG, 5 MB), portfolios (PDF/JPEG/PNG, 10 MB), activity-photos (JPEG/PNG, 5 MB). UI boleh memberi batas lebih kecil. Path cv/avatar: UUID pemilik/file. Portofolio/foto kegiatan: UUID pemilik/UUID induk/file.
- Hapus objek Storage portofolio/foto kegiatan sebelum baris induk karena policy Storage memeriksa keberadaan induk.
- Penerbitan kegiatan mengikuti permissions.can_publish_activities dari get_my_account_summary; pembuatan lowongan/mentor serta pengajuan mahasiswa tetap divalidasi RLS/RPC server.
- Panel Message menyediakan pengiriman dan pembacaan pesan saat dimuat/dikirim. Modul percakapan lengkap dan realtime lintas perangkat belum termasuk 59 frame.

Uji kontrak memakai HTTP mock ketat. Uji live tetap diperlukan untuk membuktikan SQL sudah diterapkan pada Supabase project tim.
