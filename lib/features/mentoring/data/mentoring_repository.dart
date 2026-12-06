import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mentor.dart';
import '../models/mentor_slot.dart';
import '../models/mentoring_request.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class MentoringException implements Exception {
  const MentoringException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Akses data Mentoring ke Supabase.
///
/// Sumber data (sesuai SQL di repo):
/// - view `mentor_directory`        → daftar mentor (baca saja)
/// - tabel `mentor_slots`           → jadwal mentor (baca saja dari sisi mahasiswa)
/// - tabel `mentoring_requests`     → daftar/detail pengajuan (baca saja)
/// - RPC `request_mentoring`        → membuat pengajuan
/// - RPC `respond_mentoring`        → accept/reject/cancel/complete/set_meeting
///
/// Screen tidak boleh memanggil Supabase langsung, cukup lewat class ini.
class MentoringRepository {
  MentoringRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String? get currentUserId => _client.auth.currentUser?.id;

  // ---------------------------------------------------------------------------
  // Mentor
  // ---------------------------------------------------------------------------

  /// MEN-01: daftar mentor yang tersedia.
  Future<List<Mentor>> fetchMentors() async {
    return _guard(() async {
      final rows = await _client
          .from('mentor_directory')
          .select(Mentor.columns)
          .eq('is_available', true)
          .order('full_name');
      return rows.map<Mentor>(Mentor.fromMap).toList();
    }, fallback: 'Daftar mentor belum dapat dimuat.');
  }

  /// MEN-02: jadwal mentor yang masih terbuka dan belum lewat.
  /// RLS hanya mengembalikan slot yang masih bisa dibooking.
  Future<List<MentorSlot>> fetchOpenSlots(String mentorId) async {
    return _guard(() async {
      final rows = await _client
          .from('mentor_slots')
          .select(MentorSlot.columns)
          .eq('mentor_id', mentorId)
          .eq('is_open', true)
          .gt('starts_at', DateTime.now().toUtc().toIso8601String())
          .order('starts_at');
      return rows.map<MentorSlot>(MentorSlot.fromMap).toList();
    }, fallback: 'Jadwal mentor belum dapat dimuat.');
  }

  /// Jenis akun user yang login (`mahasiswa` / `alumni`).
  /// Profil sendiri boleh dibaca menurut RLS `profiles`.
  Future<String?> fetchMyAccountType() async {
    final userId = currentUserId;
    if (userId == null) return null;
    try {
      final row = await _client
          .from('profiles')
          .select('account_type')
          .eq('id', userId)
          .maybeSingle();
      return row?['account_type'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Pengajuan
  // ---------------------------------------------------------------------------

  /// MEN-04: semua pengajuan yang melibatkan user (sebagai mahasiswa
  /// atau sebagai mentor), terbaru dulu, lengkap dengan nama pihak lain.
  Future<List<MentoringRequest>> fetchMyRequests() async {
    _requireLogin();
    return _guard(() async {
      final rows = await _client
          .from('mentoring_requests')
          .select(MentoringRequest.columns)
          .order('created_at', ascending: false);
      final requests = rows
          .map<MentoringRequest>(MentoringRequest.fromMap)
          .toList();
      return _attachNames(requests);
    }, fallback: 'Daftar pengajuan belum dapat dimuat.');
  }

  /// MEN-05: detail satu pengajuan. Null jika tidak ditemukan/tidak boleh dilihat.
  Future<MentoringRequest?> fetchRequestDetail(String requestId) async {
    _requireLogin();
    return _guard(() async {
      final row = await _client
          .from('mentoring_requests')
          .select(MentoringRequest.columns)
          .eq('id', requestId)
          .maybeSingle();
      if (row == null) return null;
      final named = await _attachNames([MentoringRequest.fromMap(row)]);
      return named.first;
    }, fallback: 'Detail pengajuan belum dapat dimuat.');
  }

  /// MEN-02: kirim pengajuan lewat RPC `request_mentoring`.
  /// Kirim [slotId] ATAU pasangan [proposedStart]/[proposedEnd], atau
  /// keduanya kosong (jadwal didiskusikan lewat catatan ketersediaan).
  /// Mengembalikan id pengajuan baru.
  Future<String> requestMentoring({
    required String mentorId,
    required String goals,
    String preparation = '',
    String availabilityNotes = '',
    String? slotId,
    DateTime? proposedStart,
    DateTime? proposedEnd,
  }) async {
    _requireLogin();
    return _guard(() async {
      final result = await _client.rpc(
        'request_mentoring',
        params: {
          'p_mentor_id': mentorId,
          'p_goals': goals.trim(),
          'p_preparation': preparation.trim(),
          'p_availability_notes': availabilityNotes.trim(),
          'p_slot_id': slotId,
          'p_proposed_start': slotId == null
              ? proposedStart?.toUtc().toIso8601String()
              : null,
          'p_proposed_end': slotId == null
              ? proposedEnd?.toUtc().toIso8601String()
              : null,
        },
      );
      return result.toString();
    }, fallback: 'Pengajuan belum dapat dikirim.');
  }

  /// MEN-05: ubah status lewat RPC `respond_mentoring`.
  /// [action]: `accept`, `reject`, `cancel`, `complete`, atau `set_meeting`.
  Future<void> respondMentoring({
    required String requestId,
    required String action,
    String? note,
    DateTime? start,
    DateTime? end,
    String? meetingUrl,
  }) async {
    _requireLogin();
    await _guard(() async {
      await _client.rpc(
        'respond_mentoring',
        params: {
          'p_request_id': requestId,
          'p_action': action,
          'p_note': _nullIfBlank(note),
          'p_start': start?.toUtc().toIso8601String(),
          'p_end': end?.toUtc().toIso8601String(),
          'p_meeting_url': _nullIfBlank(meetingUrl),
        },
      );
    }, fallback: 'Aksi belum dapat diproses.');
  }

  // ---------------------------------------------------------------------------
  // Helper
  // ---------------------------------------------------------------------------

  /// `mentoring_requests` tidak menyimpan nama, jadi nama diambil dari
  /// `member_directory` (berisi mentor & mahasiswa yang tampil di direktori).
  Future<List<MentoringRequest>> _attachNames(
    List<MentoringRequest> requests,
  ) async {
    final me = currentUserId;
    final otherIds = requests
        .map((r) => r.isMentor(me) ? r.studentId : r.mentorId)
        .toSet()
        .toList();
    if (otherIds.isEmpty) return requests;

    final names = <String, String>{};
    try {
      final rows = await _client
          .from('member_directory')
          .select('id, full_name')
          .inFilter('id', otherIds);
      for (final row in rows) {
        names[row['id'] as String] = (row['full_name'] as String?) ?? '';
      }
    } catch (_) {
      // Nama hanya pelengkap; kalau gagal, tampilkan label default.
    }

    return requests.map((r) {
      final otherId = r.isMentor(me) ? r.studentId : r.mentorId;
      final fallback = r.isMentor(me) ? 'Mahasiswa' : 'Mentor';
      final name = names[otherId];
      return r.copyWith(
        otherPartyName: (name == null || name.trim().isEmpty) ? fallback : name,
      );
    }).toList();
  }

  void _requireLogin() {
    if (currentUserId == null) {
      throw const MentoringException('Silakan masuk terlebih dahulu.');
    }
  }

  static String? _nullIfBlank(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<T> _guard<T>(
    Future<T> Function() run, {
    required String fallback,
  }) async {
    try {
      return await run();
    } on MentoringException {
      rethrow;
    } on PostgrestException catch (error) {
      throw MentoringException(_friendlyMessage(error, fallback));
    } catch (_) {
      throw MentoringException('$fallback Periksa koneksi internetmu.');
    }
  }

  /// Pesan dari RPC sudah berbahasa Indonesia (raise exception di SQL),
  /// jadi cukup diteruskan. Beberapa kode error diberi pesan khusus.
  static String _friendlyMessage(PostgrestException error, String fallback) {
    switch (error.code) {
      case '23505':
        return 'Kamu masih punya pengajuan yang menunggu ke mentor ini.';
      case '23514':
        return 'Data belum valid. Periksa kembali isian dan jadwal.';
      case 'PGRST116':
        return 'Data tidak ditemukan.';
    }
    final message = error.message.trim();
    return message.isEmpty ? fallback : message;
  }
}
