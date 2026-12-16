import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fp_tekber_kel5/core/errors/data_failure.dart';

import '../support/api_harness.dart';
import '../support/figma_fixture.dart';

class RetryDirectoryRepository extends KoneksiRepository {
  bool unavailable = true;
  RetryDirectoryRepository() : super(local: fixture().local);
  @override
  Future<List<JsonRow>> load(String key) {
    if (key == 'directory' && unavailable) {
      throw const PostgrestException(
        code: 'PGRST205',
        message: 'Missing member_directory',
      );
    }
    return super.load(key);
  }
}

void main() {
  prepareFigmaTests();
  test(
    'Schema and permission failures do not claim that internet is disconnected',
    () {
      final schema = DirectoryFailureMessage.from(
        const PostgrestException(
          code: 'PGRST205',
          message: 'Missing table in schema cache',
        ),
      );
      expect(schema.kind, DataFailureKind.schema);
      expect(schema.body.toLowerCase(), isNot(contains('internet')));
      final denied = DirectoryFailureMessage.from(
        const PostgrestException(code: '42501', message: 'Permission denied'),
      );
      expect(denied.kind, DataFailureKind.permission);
      expect(
        DirectoryFailureMessage.from(TimeoutException('Offline')).kind,
        DataFailureKind.network,
      );
    },
  );

  test(
    'An unavailable search RPC falls back only to the privacy-protected view',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/search_members')) {
          return reply({
            'code': 'PGRST202',
            'message': 'Missing RPC',
          }, status: 404);
        }
        expect(req.url.path, '/rest/v1/member_directory');
        return reply([
          {'id': selfId, 'account_type': 'mahasiswa', 'full_name': 'Yossi'},
          {
            'id': otherId,
            'account_type': 'alumni',
            'full_name': 'Yossi Alumni',
            'entry_year': 2024,
            'company': 'ITS',
            'job_title': 'Developer',
            'skill_ids': [resourceId],
          },
          {
            'id': resourceId,
            'account_type': 'alumni',
            'full_name': 'Alumni lain',
          },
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
      expect(api.requests, hasLength(2));
    },
  );

  testWidgets('An unavailable alumni directory can open offline examples', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = RetryDirectoryRepository();
    final state = AppState(repo, catalog, initial: 'DIR-03');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final name = utf8.decode(
        message!.buffer.asUint8List(
          message.offsetInBytes,
          message.lengthInBytes,
        ),
      );
      if (name != 'assets/design/demo-data.json') return null;
      return ByteData.sublistView(File(name).readAsBytesSync());
    });
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    expect(state.screen, 'DIR-12');
    await tester.tap(find.text('Lihat data contoh'));
    await tester.pumpAndSettle();
    expect(state.screen, 'DIR-03');
    expect(state.directoryResults(), hasLength(6));
    await tester.tap(find.text('Data contoh · Coba muat data asli'));
    await tester.pumpAndSettle();
    expect(state.screen, 'DIR-12');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets(
    'Directory retry preserves the selected directory type and clears the failure',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = RetryDirectoryRepository();
      final state = AppState(repo, catalog, initial: 'DIR-01');
      await tester.pumpWidget(FigmaApp(state: state));
      await tester.pumpAndSettle();
      expect(state.screen, 'DIR-12');
      expect(find.text('Direktori belum tersinkron'), findsOneWidget);
      expect(find.textContaining('Periksa koneksi internet'), findsNothing);
      repo.unavailable = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(state.screen, 'DIR-01');
      expect(state.directoryType, 'mahasiswa');
      expect(state.directoryFailure, isNull);
      expect(state.error, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );
}
