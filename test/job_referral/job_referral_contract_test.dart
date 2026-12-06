import '../support/api_harness.dart';

void main() {
  test(
    'Referral request sends only job and motivation; SQL copies CV and owner',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/rpc/request_referral');
        expect(body(req), {
          'p_job_id': resourceId,
          'p_motivation': 'Saya tertarik',
        });
        return reply(otherId);
      });
      addTearDown(api.close);
      final result = await api.repo.insert('referral_requests', {
        'job_id': resourceId,
        'motivation': 'Saya tertarik',
        'alumni_id': selfId,
        'cv_storage_path': 'forged',
        'status': 'approved',
      });
      expect(result['id'], otherId);
    },
  );
  test(
    'Referral response uses p_status and p_note exactly as SQL contract',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/rpc/respond_referral');
        expect(body(req), {
          'p_request_id': resourceId,
          'p_status': 'cancelled',
          'p_note': 'Batal melamar',
        });
        return reply(null);
      });
      addTearDown(api.close);
      await api.repo.update('referral_requests', resourceId, {
        'status': 'cancelled',
        'response_note': 'Batal melamar',
      });
    },
  );
  test('Jobs read public job_directory view', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/rest/v1/job_directory');
      return reply([]);
    });
    addTearDown(api.close);
    await api.repo.load('jobs');
  });
}
