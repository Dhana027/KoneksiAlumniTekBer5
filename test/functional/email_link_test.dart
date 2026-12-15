import 'dart:async';

import '../support/figma_fixture.dart';
import '../support/api_harness.dart' as api;

void main() {
  prepareFigmaTests();
  for (final confirmed in [false, true]) {
    testWidgets(
      'Email link verification requires server confirmation: $confirmed',
      (tester) async {
        final server = (await tester.runAsync(
          () async => api.ApiHarness((req) {
            if (req.url.path.endsWith('/token')) {
              if (!confirmed) {
                return api.reply({
                  'error': 'invalid_grant',
                  'error_description': 'Email not confirmed',
                }, status: 400);
              }
              return api.reply({
                'access_token': 'test-token',
                'refresh_token': 'test-refresh',
                'expires_in': 3600,
                'token_type': 'bearer',
                'user': {
                  'id': api.selfId,
                  'aud': 'authenticated',
                  'email': 'test@example.com',
                  'created_at': '2026-01-01T00:00:00Z',
                  'email_confirmed_at': '2026-12-01T00:00:00Z',
                  'app_metadata': {},
                  'user_metadata': {},
                },
              });
            }
            if (req.url.path.endsWith('/get_my_account_summary')) {
              return api.reply({
                'profile': {'id': api.selfId, 'full_name': 'Pengguna Uji'},
                'settings': {'user_id': api.selfId},
              });
            }
            if (req.url.path.startsWith('/rest/v1/')) return api.reply([]);
            if (req.url.path.endsWith('/accept_terms')) return api.reply(null);
            throw StateError('Unexpected endpoint ${req.url.path}');
          }),
        ))!;
        addTearDown(() => tester.runAsync(server.close));
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final s = AppState(server.repo, catalog, initial: 'AUTH-11');
        s.forms['AUTH-10'] = {
          'email': 'test@example.com',
          'password': 'Uji123456',
        };
        await tester.pumpWidget(FigmaApp(state: s));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saya sudah verifikasi'));
        await tester.runAsync(() async {
          if (s.busy) {
            final done = Completer<void>();
            void listener() {
              if (!s.busy && !done.isCompleted) done.complete();
            }

            s.addListener(listener);
            try {
              await done.future.timeout(const Duration(seconds: 5));
            } finally {
              s.removeListener(listener);
            }
          }
        });
        await tester.pumpAndSettle();
        expect(s.screen, confirmed ? 'HOME-01' : 'AUTH-11');
        expect(server.repo.signedIn, confirmed);
        if (!confirmed) expect(s.error, contains('belum diverifikasi'));
        await tester.pumpWidget(const SizedBox());
        s.dispose();
      },
    );
  }
}
