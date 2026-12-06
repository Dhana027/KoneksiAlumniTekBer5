/// Jadwal yang disediakan mentor, dari tabel `public.mentor_slots`.
class MentorSlot {
  const MentorSlot({
    required this.id,
    required this.mentorId,
    required this.startsAt,
    required this.endsAt,
    required this.meetingMode,
    required this.isOpen,
  });

  static const String columns =
      'id, mentor_id, starts_at, ends_at, meeting_mode, is_open';

  final String id;
  final String mentorId;
  final DateTime startsAt;
  final DateTime endsAt;

  /// `online` atau `offline` (sesuai constraint SQL).
  final String meetingMode;
  final bool isOpen;

  String get meetingModeLabel =>
      meetingMode == 'offline' ? 'Tatap muka' : 'Online';

  factory MentorSlot.fromMap(Map<String, dynamic> map) {
    return MentorSlot(
      id: map['id'] as String,
      mentorId: map['mentor_id'] as String,
      startsAt: DateTime.parse(map['starts_at'] as String).toLocal(),
      endsAt: DateTime.parse(map['ends_at'] as String).toLocal(),
      meetingMode: (map['meeting_mode'] as String?) ?? 'online',
      isOpen: (map['is_open'] as bool?) ?? true,
    );
  }
}
