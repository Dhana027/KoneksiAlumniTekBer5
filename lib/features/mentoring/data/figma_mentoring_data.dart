part of '../../../core/services/progress_repository.dart';

extension MentoringProgressData on KoneksiRepository {
  Future<List<JsonRow>> mentoringLoad(String key) async {
    if (key == 'mentoring_requests') {
      return rows(
        await client!.from(key).select().order('created_at', ascending: false),
      );
    }
    return rows(
          await client!.from('mentor_directory').select().order('full_name'),
        )
        .map(
          (r) => {
            ...r,
            'user_id': r['id'],
            'headline': r['mentor_headline'],
            'description': r['mentor_description'],
          },
        )
        .toList();
  }

  Future<List<JsonRow>> slots(String mentor) async => demo
      ? (local['mentor_slots'] ?? [])
            .where((r) => r['mentor_id'] == mentor)
            .toList()
      : rows(
          await client!
              .from('mentor_slots')
              .select()
              .eq('mentor_id', mentor)
              .eq('is_open', true)
              .gt('starts_at', DateTime.now().toUtc().toIso8601String())
              .order('starts_at'),
        );
  Future<JsonRow> requestMentoringRow(JsonRow r) async {
    final id = await MentoringRepository(client: client).requestMentoring(
      mentorId: r['mentor_id'],
      goals: r['goals'],
      preparation: r['preparation'] ?? '',
      availabilityNotes: r['availability_notes'] ?? '',
      slotId: r['slot_id'],
      proposedStart: DateTime.tryParse(r['proposed_start'] ?? ''),
      proposedEnd: DateTime.tryParse(r['proposed_end'] ?? ''),
    );
    return {'id': id, ...r};
  }

  Future<void> respondMentoringRow(String id, JsonRow r) async =>
      MentoringRepository(client: client).respondMentoring(
        requestId: id,
        action:
            {
              'accepted': 'accept',
              'rejected': 'reject',
              'cancelled': 'cancel',
              'completed': 'complete',
            }[r['status']] ??
            r['action'] ??
            r['status'],
        note: r['response_note'],
        start: DateTime.tryParse(r['confirmed_start'] ?? ''),
        end: DateTime.tryParse(r['confirmed_end'] ?? ''),
        meetingUrl: r['meeting_url'],
      );
  Future<JsonRow> mentoringSave(String table, JsonRow input) async {
    final row = {...input};
    final key = table == 'mentor_profiles' ? 'user_id' : 'id';
    final id = row.remove(key);
    row.remove('user_id');
    row.remove('mentor_id');
    if (id == null) {
      return Map<String, dynamic>.from(
        await client!
            .from(table)
            .insert({
              table == 'mentor_profiles' ? 'user_id' : 'mentor_id': uid,
              ...row,
            })
            .select()
            .single(),
      );
    }
    final exists = await client!
        .from(table)
        .select(key)
        .eq(key, id)
        .maybeSingle();
    return Map<String, dynamic>.from(
      exists == null
          ? await client!
                .from(table)
                .insert({
                  key: id,
                  if (table == 'mentor_slots') 'mentor_id': uid,
                  ...row,
                })
                .select()
                .single()
          : await client!.from(table).update(row).eq(key, id).select().single(),
    );
  }
}
