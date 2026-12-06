import 'mentor.dart';

/// Status pengajuan sesuai constraint `mentoring_requests.status`.
enum MentoringStatus {
  pending('pending', 'Menunggu'),
  accepted('accepted', 'Diterima'),
  rejected('rejected', 'Ditolak'),
  cancelled('cancelled', 'Dibatalkan'),
  completed('completed', 'Selesai');

  const MentoringStatus(this.value, this.label);

  final String value;
  final String label;

  static MentoringStatus fromValue(String? value) {
    return MentoringStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => MentoringStatus.pending,
    );
  }
}

/// Satu baris `public.mentoring_requests`.
/// Tabel ini hanya bisa dibaca mahasiswa dan mentor yang terlibat (RLS),
/// dan tidak boleh di-insert/update langsung: pakai RPC.
class MentoringRequest {
  const MentoringRequest({
    required this.id,
    required this.studentId,
    required this.mentorId,
    required this.goals,
    required this.status,
    required this.createdAt,
    this.slotId,
    this.preparation = '',
    this.availabilityNotes = '',
    this.proposedStart,
    this.proposedEnd,
    this.confirmedStart,
    this.confirmedEnd,
    this.meetingUrl,
    this.meetingNotes,
    this.responseNote,
    this.respondedAt,
    this.updatedAt,
    this.otherPartyName,
  });

  static const String columns =
      'id, student_id, mentor_id, slot_id, goals, preparation, '
      'availability_notes, proposed_start, proposed_end, confirmed_start, '
      'confirmed_end, meeting_url, meeting_notes, status, response_note, '
      'responded_at, created_at, updated_at';

  final String id;
  final String studentId;
  final String mentorId;
  final String? slotId;
  final String goals;
  final String preparation;
  final String availabilityNotes;
  final DateTime? proposedStart;
  final DateTime? proposedEnd;
  final DateTime? confirmedStart;
  final DateTime? confirmedEnd;
  final String? meetingUrl;
  final String? meetingNotes;
  final MentoringStatus status;
  final String? responseNote;
  final DateTime? respondedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Nama pihak lain (mentor bila user mahasiswa, mahasiswa bila user mentor).
  /// Tidak ada di tabel; diisi repository dari view direktori.
  final String? otherPartyName;

  /// Jadwal yang paling relevan: terkonfirmasi kalau ada, kalau belum usulan.
  DateTime? get scheduleStart => confirmedStart ?? proposedStart;
  DateTime? get scheduleEnd => confirmedEnd ?? proposedEnd;
  bool get isScheduleConfirmed => confirmedStart != null;

  bool isMentor(String? userId) => userId != null && userId == mentorId;
  bool isStudent(String? userId) => userId != null && userId == studentId;

  MentoringRequest copyWith({String? otherPartyName}) {
    return MentoringRequest(
      id: id,
      studentId: studentId,
      mentorId: mentorId,
      slotId: slotId,
      goals: goals,
      preparation: preparation,
      availabilityNotes: availabilityNotes,
      proposedStart: proposedStart,
      proposedEnd: proposedEnd,
      confirmedStart: confirmedStart,
      confirmedEnd: confirmedEnd,
      meetingUrl: meetingUrl,
      meetingNotes: meetingNotes,
      status: status,
      responseNote: responseNote,
      respondedAt: respondedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      otherPartyName: otherPartyName ?? this.otherPartyName,
    );
  }

  factory MentoringRequest.fromMap(Map<String, dynamic> map) {
    return MentoringRequest(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      mentorId: map['mentor_id'] as String,
      slotId: map['slot_id'] as String?,
      goals: (map['goals'] as String?) ?? '',
      preparation: (map['preparation'] as String?) ?? '',
      availabilityNotes: (map['availability_notes'] as String?) ?? '',
      proposedStart: _date(map['proposed_start']),
      proposedEnd: _date(map['proposed_end']),
      confirmedStart: _date(map['confirmed_start']),
      confirmedEnd: _date(map['confirmed_end']),
      meetingUrl: map['meeting_url'] as String?,
      meetingNotes: map['meeting_notes'] as String?,
      status: MentoringStatus.fromValue(map['status'] as String?),
      responseNote: map['response_note'] as String?,
      respondedAt: _date(map['responded_at']),
      createdAt: _date(map['created_at']) ?? DateTime.now(),
      updatedAt: _date(map['updated_at']),
    );
  }

  static DateTime? _date(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).toLocal();
    }
    return null;
  }
}

/// Data yang dikirim dari MEN-02 ke MEN-03 setelah pengajuan berhasil.
class MentoringConfirmationArgs {
  const MentoringConfirmationArgs({
    required this.requestId,
    required this.mentor,
    required this.goals,
    this.start,
    this.end,
  });

  final String requestId;
  final Mentor mentor;
  final String goals;
  final DateTime? start;
  final DateTime? end;
}
