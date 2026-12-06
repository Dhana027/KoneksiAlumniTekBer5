import '../support/api_harness.dart';

void main() {
  test(
    'Sign-up sends identity metadata; SQL triggers create profile and settings',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/auth/v1/signup');
        expect(req.method, 'POST');
        final data = body(req);
        expect(data['email'], 'yossi@example.com');
        expect(data['data']['account_type'], 'mahasiswa');
        expect(data['data']['department_code'], 'SI');
        return reply({
          'id': selfId,
          'email': 'yossi@example.com',
          'created_at': '2026-01-01T00:00:00Z',
          'aud': 'authenticated',
          'app_metadata': {},
          'user_metadata': data['data'],
        });
      });
      addTearDown(api.close);
      expect(
        await api.repo.signUp('yossi@example.com', 'Demo12345', {
          'full_name': 'Yossi Kurniawan',
          'account_type': 'mahasiswa',
          'department_code': 'SI',
          'entry_year': 2024,
        }),
        false,
      );
      expect(api.requests.length, 1);
    },
  );
}
