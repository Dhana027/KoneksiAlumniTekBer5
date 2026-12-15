import '../support/api_harness.dart';

void main() {
  test('Search sends combined filters to public RPC', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/rest/v1/rpc/search_members');
      expect(body(req), {
        'p_query': 'Yossi',
        'p_account_type': 'alumni',
        'p_entry_year': 2024,
        'p_company': 'ITS',
        'p_job_title': 'Developer',
        'p_skill_ids': [resourceId],
        'p_limit': 100,
        'p_offset': 0,
      });
      return reply([
        {'id': otherId, 'full_name': 'Yossi'},
      ]);
    });
    addTearDown(api.close);
    final result = await api.repo.searchDirectory(
      query: 'Yossi',
      accountType: 'alumni',
      year: 2024,
      company: 'ITS',
      jobTitle: 'Developer',
      skillIds: [resourceId],
    );
    expect(result.single['id'], otherId);
  });
  test(
    'Directory reads safe view and connection writes go through RPC',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/member_directory')) {
          expect(req.method, 'GET');
          return reply([]);
        }
        if (req.url.path.endsWith('/connection_requests')) {
          expect(req.method, 'GET');
          return reply([]);
        }
        expect(req.url.path, '/rest/v1/rpc/request_connection');
        expect(body(req), {'p_recipient_id': otherId});
        return reply(resourceId);
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.load('directory');
      expect((await api.repo.connect(otherId))['id'], resourceId);
      expect(api.requests.length, 3);
    },
  );
  test(
    'First message uses send_message without creating conversation directly',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/my_conversations')) return reply([]);
        expect(req.url.path, '/rest/v1/rpc/send_message');
        expect(body(req), {'p_recipient_id': otherId, 'p_body': 'Halo'});
        return reply(resourceId);
      });
      addTearDown(api.close);
      await api.login();
      final conversation = await api.repo.conversation(otherId);
      await api.repo.insert('messages', {
        'conversation_id': conversation,
        'sender_id': selfId,
        'body': 'Halo',
      });
      expect(api.requests.length, 2);
    },
  );
}
