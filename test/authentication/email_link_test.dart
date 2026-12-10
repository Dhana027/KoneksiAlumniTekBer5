import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';

import '../support/api_harness.dart';
import '../support/figma_fixture.dart';

const verifiedEmail = 'yossi@example.com';

Map<String, dynamic> verifiedUser() => {
  'id': selfId,
  'aud': 'authenticated',
  'email': verifiedEmail,
  'email_confirmed_at': '2026-01-01T00:00:00Z',
  'created_at': '2026-01-01T00:00:00Z',
  'app_metadata': {},
  'user_metadata': {},
};

ApiHarness linkApi({bool allowPasswordLogin = false}) => ApiHarness((req) {
  if (req.url.path == '/auth/v1/user') return reply(verifiedUser());
  if (req.url.path == '/auth/v1/token') {
    expect(req.url.queryParameters['grant_type'], 'password');
    expect(body(req)['email'], verifiedEmail);
    if (!allowPasswordLogin) {
      return reply({
        'msg': 'Email not confirmed',
        'code': 'email_not_confirmed',
      }, status: 400);
    }
    return reply({
      'access_token': 'verified-token',
      'refresh_token': 'verified-refresh',
      'expires_in': 3600,
      'token_type': 'bearer',
      'user': verifiedUser(),
    });
  }
  if (req.url.path.endsWith('/get_my_account_summary')) {
    return reply({
      'profile': {'id': selfId, 'full_name': 'Yossi Kurniawan'},
      'settings': {'user_id': selfId},
      'email': verifiedEmail,
    });
  }
  if (req.url.path.startsWith('/rest/v1/')) return reply([]);
  if (req.url.path == '/auth/v1/resend') return reply({});
  fail('Unexpected request ${req.method} ${req.url.path}');
}, authFlowType: SupabaseService.authOptions.authFlowType);

Future<void> followConfirmation(
  ApiHarness api, {
  String type = 'signup',
}) async {
  await api.client.auth.getSessionFromUrl(
    Uri.parse(
      'https://koneksi.example/#access_token=verified-token'
      '&refresh_token=verified-refresh&expires_in=3600'
      '&token_type=bearer&type=$type',
    ),
  );
}

Future<void> settleNetwork(WidgetTester tester, AppState state) async {
  await tester.pump();
  await tester.runAsync(() async {
    if (!state.busy) return;
    final done = Completer<void>();
    void listener() {
      if (!state.busy && !done.isCompleted) done.complete();
    }

    state.addListener(listener);
    try {
      await done.future.timeout(const Duration(seconds: 5));
    } finally {
      state.removeListener(listener);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  prepareFigmaTests();

  for (final coldStart in [false, true]) {
    testWidgets('Valid email link opens home (cold start: $coldStart)', (
      tester,
    ) async {
      final api = (await tester.runAsync(() async => linkApi()))!;
      addTearDown(() => tester.runAsync(api.close));
      if (coldStart) await tester.runAsync(() => followConfirmation(api));
      final state = AppState(
        api.repo,
        catalog,
        initial: coldStart ? 'AUTH-01' : 'AUTH-11',
      );
      state.forms['AUTH-10'] = {'password': 'Demo12345'};
      await tester.pumpWidget(FigmaApp(state: state));
      await settleNetwork(tester, state);
      if (!coldStart) {
        expect(state.screen, 'AUTH-11');
        await tester.runAsync(() => followConfirmation(api));
        await settleNetwork(tester, state);
      }
      expect(api.repo.signedIn, true);
      expect(api.client.auth.currentUser?.email, verifiedEmail);
      expect(state.screen, 'HOME-01');
      expect(state.history, isEmpty);
      expect(state.error, isNull);
      expect(state.value('password', on: 'AUTH-10'), isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    });
  }

  testWidgets(
    'A callback arriving while busy is handled when the task finishes',
    (tester) async {
      final api = (await tester.runAsync(() async => linkApi()))!;
      addTearDown(() => tester.runAsync(api.close));
      final state = AppState(api.repo, catalog, initial: 'AUTH-11');
      await tester.pumpWidget(FigmaApp(state: state));
      await settleNetwork(tester, state);
      state.busy = true;
      state.update();
      await tester.runAsync(() => followConfirmation(api));
      await tester.pump();
      expect(state.screen, 'AUTH-11');
      state.busy = false;
      state.update();
      await settleNetwork(tester, state);
      expect(state.screen, 'HOME-01');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );

  for (final confirmed in [false, true]) {
    testWidgets(
      'Manual verification check requires an authenticated session (confirmed: $confirmed)',
      (tester) async {
        final api = (await tester.runAsync(
          () async => linkApi(allowPasswordLogin: confirmed),
        ))!;
        addTearDown(() => tester.runAsync(api.close));
        final state = AppState(api.repo, catalog, initial: 'AUTH-11');
        state.forms['AUTH-10'] = {
          'email': verifiedEmail,
          'password': 'Demo12345',
        };
        await tester.pumpWidget(FigmaApp(state: state));
        await settleNetwork(tester, state);
        await tester.tap(find.text('Saya sudah verifikasi'));
        await settleNetwork(tester, state);
        expect(state.screen, confirmed ? 'HOME-01' : 'AUTH-11');
        expect(api.repo.signedIn, confirmed);
        if (!confirmed) expect(state.error, contains('belum diverifikasi'));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        state.dispose();
      },
    );
  }

  testWidgets('An expired link offers resend and never enters home', (
    tester,
  ) async {
    final api = (await tester.runAsync(() async => linkApi()))!;
    addTearDown(() => tester.runAsync(api.close));
    final state = AppState(api.repo, catalog, initial: 'AUTH-01');
    // The Flutter SDK forwards invalid callback URLs to the auth error stream.
    // ignore: invalid_use_of_internal_member
    api.client.auth.notifyException(
      const AuthException(
        'Email link is invalid or has expired',
        code: 'otp_expired',
      ),
    );
    await tester.pumpWidget(FigmaApp(state: state));
    await settleNetwork(tester, state);
    expect(state.screen, 'AUTH-11');
    expect(state.error, contains('Tautan verifikasi sudah tidak berlaku'));
    expect(api.repo.signedIn, false);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Kirim ulang email verifikasi'));
    await settleNetwork(tester, state);
    await tester.enterText(find.byType(TextField), verifiedEmail);
    await tester.tap(find.text('Kirim'));
    await settleNetwork(tester, state);
    expect(state.verificationEmail, verifiedEmail);
    final req = api.requests.singleWhere(
      (r) => r.url.path == '/auth/v1/resend',
    );
    expect(body(req)['email'], verifiedEmail);
    expect(api.repo.signedIn, false);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Password recovery opens the password form on cold start', (
    tester,
  ) async {
    final api = (await tester.runAsync(() async => linkApi()))!;
    addTearDown(() => tester.runAsync(api.close));
    await tester.runAsync(() => followConfirmation(api, type: 'recovery'));
    final state = AppState(api.repo, catalog, initial: 'AUTH-01');
    await tester.pumpWidget(FigmaApp(state: state));
    await settleNetwork(tester, state);
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Atur kata sandi baru'), findsOneWidget);
    expect(state.recovery, true);
    expect(state.screen, isNot('HOME-01'));
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
