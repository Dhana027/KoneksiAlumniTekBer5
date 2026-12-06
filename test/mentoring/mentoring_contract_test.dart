import '../support/api_harness.dart';

void main() {
  test(
    'Booking uses request_mentoring and lets SQL derive times from slot',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/rpc/request_mentoring');
        final data = body(req);
        expect(data['p_mentor_id'], otherId);
        expect(data['p_slot_id'], resourceId);
        expect(data['p_goals'], 'Belajar Flutter');
        expect(data['p_proposed_start'], isNull);
        expect(data.containsKey('student_id'), false);
        return reply(resourceId);
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.insert('mentoring_requests', {
        'mentor_id': otherId,
        'slot_id': resourceId,
        'goals': 'Belajar Flutter',
        'student_id': selfId,
        'proposed_start': '2027-01-01T10:00:00Z',
        'proposed_end': '2027-01-01T11:00:00Z',
        'status': 'pending',
      });
      expect(api.requests.length, 1);
    },
  );
  test('Cancellation uses respond_mentoring rather than PATCH', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/rest/v1/rpc/respond_mentoring');
      expect(req.method, 'POST');
      expect(body(req)['p_action'], 'cancel');
      expect(body(req)['p_note'], 'Jadwal berubah');
      return reply(null);
    });
    addTearDown(api.close);
    await api.login();
    await api.repo.update('mentoring_requests', resourceId, {
      'status': 'cancelled',
      'response_note': 'Jadwal berubah',
    });
  });
  test(
    'Mentor directory maps public headline fields for detail screen',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/mentor_directory');
        return reply([
          {
            'id': otherId,
            'mentor_headline': 'Engineer',
            'mentor_description': 'Mentor Flutter',
            'topics': ['Flutter'],
          },
        ]);
      });
      addTearDown(api.close);
      final mentor = (await api.repo.load('mentors')).single;
      expect(mentor['user_id'], otherId);
      expect(mentor['headline'], 'Engineer');
      expect(mentor['description'], 'Mentor Flutter');
    },
  );
}
