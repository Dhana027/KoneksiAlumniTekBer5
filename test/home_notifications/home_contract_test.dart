import '../support/api_harness.dart';

import 'package:fp_tekber_kel5/features/home_notifications/data/home_repository.dart';

void main() {
  test('Mark-all uses RPC and single read updates only read_at', () async {
    final api = ApiHarness((req) {
      if (req.url.path.endsWith('/mark_all_notifications_read')) {
        expect(req.method, 'POST');
        return reply(null);
      }
      expect(req.url.path, '/rest/v1/notifications');
      expect(req.method, 'PATCH');
      expect(body(req).keys, ['read_at']);
      return reply(null);
    });
    addTearDown(api.close);
    await api.login();
    await api.repo.markRead();
    await api.repo.markRead(id: resourceId);
    expect(api.requests.length, 2);
  });
  test(
    'Existing Home adapter queries columns that exist in current SQL',
    () async {
      final api = ApiHarness((req) {
        final select = req.url.queryParameters['select']!;
        expect(select.contains('company_name'), false);
        expect(select.contains('work_mode'), false);
        expect(select.contains('location_name'), false);
        expect(select.contains('cover_image_path'), false);
        return reply([]);
      });
      addTearDown(api.close);
      final home = HomeRepository(api.client);
      await home.fetchPublishedActivities();
      await home.fetchJobDirectory();
      await home.fetchMentorDirectory();
      expect(api.requests.length, 3);
    },
  );
}
