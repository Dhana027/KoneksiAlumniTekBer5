import '../support/api_harness.dart';

import 'package:fp_tekber_kel5/features/ikasi_activities/data/ikasi_repository.dart';

void main() {
  test('Activity reads nested photos and links; inserts use actual location column', () async {
    final api = ApiHarness((req) {
      if (req.method == 'GET') {
        expect(req.url.queryParameters['select'], contains('activity_photos'));
        expect(req.url.queryParameters['select'], contains('activity_links'));
        return reply([]);
      }
      expect(req.url.path, '/rest/v1/activities');
      expect(body(req)['location'], 'Kampus ITS');
      expect(body(req).containsKey('location_name'), false);
      expect(body(req).containsKey('registration_url'), false);
      expect(body(req).containsKey('created_by'), false);
      return reply({'id': resourceId, ...body(req)});
    });
    addTearDown(api.close);
    await api.login();
    await api.repo.load('activities');
    await api.repo.insert('activities', {
      'created_by': selfId,
      'title': 'Temu Alumni',
      'category': 'seminar',
      'location': 'Kampus ITS',
      'starts_at': '2027-01-01T03:00:00Z',
      'status': 'published',
    });
  });
  test(
    'Activity deletion removes protected photos while parent still exists',
    () async {
      final calls = <String>[];
      final api = ApiHarness((req) {
        calls.add(req.url.path);
        if (req.url.path.endsWith('/activity_photos')) {
          return reply([
            {'storage_path': '$selfId/$resourceId/1.png'},
          ]);
        }
        return reply([]);
      });
      addTearDown(api.close);
      await api.login();
      await IkasiRepository(api.client).deleteActivity(resourceId);
      expect(calls, [
        '/rest/v1/activity_photos',
        '/storage/v1/object/activity-photos',
        '/rest/v1/activities',
      ]);
    },
  );
}
