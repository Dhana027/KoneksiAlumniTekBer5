import '../support/api_harness.dart';

void main() {
  test(
    'Portfolio stores team, tools and actual skills as distinct fields',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/portfolios');
        expect(req.method, 'POST');
        expect(body(req)['category'], 'Mobile Dev');
        expect(body(req)['team'], 'Kelompok 5');
        expect(body(req)['tools'], ['VS Code', 'Flutter']);
        expect(body(req)['technologies'], ['Dart', 'SQL']);
        expect(body(req).containsKey('user_id'), false);
        return reply({'id': resourceId, ...body(req)});
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.save('portfolios', {
        'user_id': selfId,
        'title': 'KonekSI',
        'category': 'Mobile Dev',
        'team': 'Kelompok 5',
        'tools': ['VS Code', 'Flutter'],
        'technologies': ['Dart', 'SQL'],
      });
    },
  );
  test('Unread notification pagination is requested from the server', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/rest/v1/notifications');
      expect(req.url.queryParameters['user_id'], 'eq.$selfId');
      expect(req.url.queryParameters['read_at'], 'is.null');
      expect(req.url.queryParameters['offset'], '20');
      expect(req.url.queryParameters['limit'], '20');
      return reply([]);
    });
    addTearDown(api.close);
    await api.login();
    await api.repo.notificationPage(offset: 20, unread: true);
  });
  test(
    'Existing connection is reused without submitting a second request',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/connection_requests');
        expect(req.method, 'GET');
        return reply({'id': resourceId, 'status': 'pending'});
      });
      addTearDown(api.close);
      await api.login();
      expect((await api.repo.connect(otherId))['id'], resourceId);
      expect(api.requests.length, 1);
    },
  );
  test('Skill updates use an authenticated atomic RPC', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/rest/v1/rpc/set_my_profile_skills');
      expect(body(req), {
        'p_names': ['Flutter', 'SQL'],
      });
      return reply(null);
    });
    addTearDown(api.close);
    await api.login();
    await api.repo.saveMySkills(['Flutter', 'SQL']);
  });
  test(
    'Mentoring attachment uses a snapshot validated by the server',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/rest/v1/rpc/request_mentoring_with_cv');
        expect(body(req)['p_cv_storage_path'], '$selfId/cv.pdf');
        expect(body(req).containsKey('p_student_id'), false);
        return reply(resourceId);
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.insert('mentoring_requests', {
        'mentor_id': otherId,
        'goals': 'Review CV',
        'cv_storage_path': '$selfId/cv.pdf',
      });
    },
  );
  test('Media URLs are signed in batches and missing files remain explicit failures', () async {
    final api = ApiHarness((req) {
      expect(req.url.path, '/storage/v1/object/sign/avatars');
      expect(body(req)['paths'], ['$selfId/a.png', '$selfId/missing.png']);
      expect(body(req)['expiresIn'], 3600);
      return reply([
        {
          'path': '$selfId/a.png',
          'signedURL': '/object/sign/avatars/$selfId/a.png?token=test',
        },
        {'path': '$selfId/missing.png', 'error': 'Object not found'},
      ]);
    });
    addTearDown(api.close);
    await api.login();
    final urls = await api.repo.signedUrls('avatars', [
      '$selfId/a.png',
      '$selfId/missing.png',
      '$selfId/a.png',
    ]);
    expect(urls.length, 1);
    expect(urls['$selfId/a.png'], contains('token=test'));
    expect(urls.containsKey('$selfId/missing.png'), false);
  });
}
