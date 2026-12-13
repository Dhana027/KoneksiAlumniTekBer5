import '../support/api_harness.dart';

import 'package:fp_tekber_kel5/core/config/app_config.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';

void main() {
  test(
    'Sign-up sends identity metadata; SQL triggers create profile and settings',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/auth/v1/signup');
        expect(req.method, 'POST');
        expect(req.url.queryParameters['redirect_to'], AppConfig.redirect);
        final data = body(req);
        expect(data['email'], 'yossi@example.com');
        expect(data['data']['account_type'], 'mahasiswa');
        expect(data['data']['department_code'], 'SI');
        expect(data['code_challenge'], isNull);
        return reply({
          'id': selfId,
          'email': 'yossi@example.com',
          'created_at': '2026-01-01T00:00:00Z',
          'aud': 'authenticated',
          'app_metadata': {},
          'user_metadata': data['data'],
        });
      }, authFlowType: SupabaseService.authOptions.authFlowType);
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
  test(
    'Sign-up sends the manual alumni year and Inovasi Digital code',
    () async {
      final api = ApiHarness((req) {
        expect(req.url.path, '/auth/v1/signup');
        final data = body(req);
        expect(data['data']['account_type'], 'alumni');
        expect(data['data']['department_code'], 'ID');
        expect(data['data']['graduation_year'], '2018');
        return reply({
          'id': selfId,
          'email': 'nadia@example.com',
          'created_at': '2026-01-01T00:00:00Z',
          'aud': 'authenticated',
          'app_metadata': {},
          'user_metadata': data['data'],
        });
      }, authFlowType: SupabaseService.authOptions.authFlowType);
      addTearDown(api.close);
      expect(
        await api.repo.signUp('nadia@example.com', 'Demo12345', {
          'full_name': 'Nadia Putri',
          'account_type': 'alumni',
          'department_code': 'ID',
          'graduation_year': '2018',
        }),
        false,
      );
      expect(api.requests, hasLength(1));
    },
  );
  test(
    'Resend uses the registered email and the application redirect',
    () async {
      final api = ApiHarness((req) {
        expect(req.method, 'POST');
        expect(req.url.path, '/auth/v1/resend');
        expect(req.url.queryParameters['redirect_to'], AppConfig.redirect);
        expect(body(req)['email'], 'yossi@example.com');
        expect(body(req)['type'], 'signup');
        return reply({});
      }, authFlowType: SupabaseService.authOptions.authFlowType);
      addTearDown(api.close);
      await api.repo.resend('  yossi@example.com  ');
      expect(api.requests, hasLength(1));
      expect(api.repo.signedIn, false);
    },
  );
}
