import '../support/api_harness.dart';

void main() {
  test(
    'Profile update omits identity, role and trigger-owned columns',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/profile_skills')) {
          expect(req.url.queryParameters['user_id'], 'eq.$selfId');
          return reply([]);
        }
        if (req.url.path.endsWith('/profiles')) {
          expect(req.method, 'PATCH');
          expect(req.url.queryParameters['id'], 'eq.$selfId');
          expect(body(req), {'full_name': 'Yossi', 'city': 'Surabaya'});
          return reply(null);
        }
        expect(req.url.path, '/rest/v1/rpc/get_my_account_summary');
        return reply({
          'profile': {'id': selfId, 'full_name': 'Yossi'},
          'settings': {'user_id': selfId},
          'email': 'test@example.com',
          'permissions': {'can_publish_activities': false},
        });
      });
      addTearDown(api.close);
      await api.login();
      final result = await api.repo.save('profiles', {
        'id': selfId,
        'full_name': 'Yossi',
        'city': 'Surabaya',
        'account_type': 'alumni',
        'updated_at': 'forged',
        'email': 'forged',
      });
      expect(result['full_name'], 'Yossi');
      expect(api.requests.length, 3);
    },
  );
  test(
    'Consent uses RPC; privacy preferences use UPDATE rather than upsert',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/accept_terms')) {
          expect(body(req), {'p_version': '2026-11'});
          return reply(null);
        }
        if (req.url.path.endsWith('/profile_settings')) {
          expect(req.method, 'PATCH');
          expect(body(req), {'show_in_directory': false, 'show_cv': false});
          return reply(null);
        }
        expect(req.url.path, '/rest/v1/rpc/get_my_account_summary');
        return reply({
          'settings': {'user_id': selfId, 'show_cv': false},
        });
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.save('profile_settings', {
        'user_id': selfId,
        'terms_version': '2026-11',
        'terms_accepted_at': 'forged',
        'show_in_directory': false,
        'show_cv': false,
      });
      expect(api.requests.length, 3);
    },
  );
  test(
    'Storage validation rejects invalid CV before making a request',
    () async {
      final api = ApiHarness((_) => throw StateError('Unexpected network'));
      addTearDown(api.close);
      await api.login();
      await expectLater(
        api.repo.upload(
          'cv-documents',
          'photo.png',
          Uint8List.fromList([1, 2, 3]),
        ),
        throwsStateError,
      );
      expect(api.requests, isEmpty);
    },
  );
}
