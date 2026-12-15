import '../support/api_harness.dart';
import '../support/figma_fixture.dart';

Map<String, dynamic> renamedUser(Map<String, dynamic> metadata) => {
  'id': selfId,
  'aud': 'authenticated',
  'email': 'test@example.com',
  'created_at': '2026-01-01T00:00:00Z',
  'email_confirmed_at': '2026-01-01T00:00:00Z',
  'app_metadata': {},
  'user_metadata': metadata,
};

void main() {
  prepareFigmaTests();
  for (final databaseReady in [true, false]) {
    test(
      'Entered name persists in Auth and synchronizes the own profile (database ready: $databaseReady)',
      () async {
        final api = ApiHarness((req) {
          if (req.url.path == '/auth/v1/user') {
            expect(req.method, 'PUT');
            expect(body(req)['data'], {
              'full_name': 'Yossi Kurniawan',
              'display_name': 'Yossi Kurniawan',
            });
            return reply(
              renamedUser(Map<String, dynamic>.from(body(req)['data'])),
            );
          }
          expect(req.url.path, '/rest/v1/profiles');
          expect(req.method, 'PATCH');
          expect(req.url.queryParameters['id'], 'eq.$selfId');
          expect(body(req), {'full_name': 'Yossi Kurniawan'});
          return databaseReady
              ? reply({'id': selfId})
              : reply({
                  'code': 'PGRST205',
                  'message': 'Missing profiles',
                }, status: 404);
        });
        addTearDown(api.close);
        await api.login(metadata: {'full_name': 'vgft6d5'}, confirmed: true);
        expect(
          await api.repo.updateDisplayName(' Yossi Kurniawan '),
          databaseReady,
        );
        final state = AppState(api.repo, catalog, initial: 'HOME-01');
        state.data['profiles'] = [
          {'full_name': 'vgft6d5'},
        ];
        expect(state.displayName, 'Yossi Kurniawan');
        expect(
          api.client.auth.currentUser?.userMetadata?['full_name'],
          'Yossi Kurniawan',
        );
        expect(api.repo.signedIn, true);
        state.dispose();
      },
    );
  }

  test(
    'Display name cannot be updated before credentials are authenticated',
    () async {
      final api = ApiHarness((_) => throw StateError('Unexpected request'));
      addTearDown(api.close);
      await expectLater(
        api.repo.updateDisplayName('Yossi Kurniawan'),
        throwsStateError,
      );
      expect(api.requests, isEmpty);
    },
  );

  testWidgets(
    'Login requires a name and failed authentication does not overwrite it',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = fixture();
      final original = repo.local['profiles']!.first['full_name'];
      final state = AppState(repo, catalog, initial: 'AUTH-03');
      await tester.pumpWidget(FigmaApp(state: state));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), 'test@example.com');
      await tester.enterText(fields.at(2), 'salah');
      await tester.tap(find.text('Masuk').first);
      await tester.pumpAndSettle();
      expect(state.screen, 'AUTH-03');
      expect(state.error, contains('nama lengkap'));
      await tester.enterText(fields.at(0), 'Yossi Kurniawan');
      await tester.tap(find.text('Masuk').first);
      await tester.pumpAndSettle();
      expect(state.screen, 'AUTH-04');
      expect(find.byType(TextField), findsNWidgets(3));
      expect(repo.demoSignedIn, false);
      expect(repo.local['profiles']!.first['full_name'], original);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );
}
