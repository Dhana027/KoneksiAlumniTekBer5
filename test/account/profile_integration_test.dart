import '../support/api_harness.dart';
import '../support/figma_fixture.dart';

class PartiallyAvailableRepository extends KoneksiRepository {
  PartiallyAvailableRepository() : super(local: fixture().local);
  @override
  Future<List<JsonRow>> load(String key) async {
    if (key == 'jobs') throw StateError('Lowongan gagal dimuat.');
    if (key == 'profiles') {
      return [
        {
          'id': selfId,
          'full_name': 'Yossi Kurniawan',
          'account_type': 'mahasiswa',
          'entry_year': 2024,
          'department_code': 'SI',
          '_completion': 50,
          '_email_verified': true,
        },
      ];
    }
    return super.load(key);
  }
}

void main() {
  prepareFigmaTests();

  test('Registration identity remains visible when database tables are unavailable', () async {
    final api = ApiHarness(
      (req) => reply({
        'code': req.url.path.contains('/rpc/') ? 'PGRST202' : 'PGRST205',
        'message': 'Relation is missing in the schema cache',
      }, status: 404),
    );
    addTearDown(api.close);
    await api.login(
      metadata: {
        'full_name': 'Yossi Kurniawan',
        'account_type': 'mahasiswa',
        'entry_year': 2024,
        'nrp': '5026241000',
        'department_code': 'SI',
      },
      confirmed: true,
    );
    final state = AppState(api.repo, catalog, initial: 'ACC-01');
    await state.loadScreen();
    expect(state.displayName, 'Yossi Kurniawan');
    expect(state.academicDescription, 'Mahasiswa · Angkatan 2024');
    expect(state.view.find('2481:7081')?.text, 'Yossi Kurniawan');
    expect(state.view.find('2481:7089')?.text, 'Email terverifikasi');
    expect(state.profileCompletion, 38);
    expect(state.view.find('2481:7092')?.text, 'Profil 38% lengkap');
    expect(state.dataErrors.keys, contains('profiles'));
    expect(state.error, isNotNull);
    state.dispose();
  });

  test(
    'A saved profile name takes precedence over older Auth metadata',
    () async {
      final api = ApiHarness((_) => throw StateError('Unexpected request'));
      addTearDown(api.close);
      await api.login(metadata: {'full_name': 'Nama lama'}, confirmed: true);
      final state = AppState(api.repo, catalog, initial: 'ACC-01');
      state.data['profiles'] = [
        {'full_name': 'Nama terbaru'},
      ];
      expect(state.displayName, 'Nama terbaru');
      state.data['profiles'] = [
        {'full_name': ''},
      ];
      expect(state.displayName, 'Nama lama');
      state.dispose();
    },
  );

  testWidgets(
    'A failed job feed does not discard a successfully loaded profile',
    (tester) async {
      final state = AppState(
        PartiallyAvailableRepository(),
        catalog,
        initial: 'HOME-01',
      );
      await tester.pumpWidget(FigmaApp(state: state));
      await tester.pumpAndSettle();
      expect(state.me['full_name'], 'Yossi Kurniawan');
      expect(state.view.find('2481:6589')?.text, contains('Yossi Kurniawan'));
      expect(state.profileCompletion, 50);
      expect(state.dataErrors.keys, contains('jobs'));
      expect(state.error, startsWith('Lowongan:'));
      await state.go('ACC-01');
      await tester.pumpAndSettle();
      expect(state.view.find('2481:7092')?.text, 'Profil 50% lengkap');
      expect(state.view.find('2481:7095')?.width, 162);
      expect(find.text('Yossi Kurniawan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );

  test(
    'Concurrent profile and settings loads share one summary request',
    () async {
      var summaryRequests = 0;
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/profile_skills')) return reply([]);
        expect(req.url.path, '/rest/v1/rpc/get_my_account_summary');
        summaryRequests++;
        return reply({
          'profile': {'id': selfId, 'full_name': 'Yossi Kurniawan'},
          'settings': {'user_id': selfId},
          'profile_completion': 50,
        });
      });
      addTearDown(api.close);
      await api.login();
      final rows = await Future.wait([
        api.repo.load('profiles'),
        api.repo.load('profile_settings'),
      ]);
      expect(summaryRequests, 1);
      expect(rows[0].single['full_name'], 'Yossi Kurniawan');
      expect(rows[1].single['user_id'], selfId);
    },
  );

  test(
    'Missing summary RPC falls back to own tables without granting permissions',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('/get_my_account_summary')) {
          return reply({
            'code': 'PGRST202',
            'message': 'Missing RPC',
          }, status: 404);
        }
        if (req.url.path.endsWith('/profile_skills')) return reply([]);
        if (req.url.path.endsWith('/profiles')) {
          expect(req.url.queryParameters['id'], 'eq.$selfId');
          return reply([
            {'id': selfId, 'full_name': 'Profil tersimpan'},
          ]);
        }
        if (req.url.path.endsWith('/profile_settings')) {
          return reply([
            {'user_id': selfId},
          ]);
        }
        fail('Unexpected request ${req.url.path}');
      });
      addTearDown(api.close);
      await api.login();
      final rows = await api.repo.load('profiles');
      expect(rows.single['full_name'], 'Profil tersimpan');
      expect(rows.single['_permissions']['is_admin'], false);
      expect(rows.single['_permissions']['can_publish_activities'], false);
    },
  );

  for (final screen in ['AUTH-08', 'AUTH-09', 'ACC-04', 'ACC-05']) {
    testWidgets(
      '$screen supports the applicable year input and both study programs',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final previous = WidgetController.hitTestWarningShouldBeFatal;
        WidgetController.hitTestWarningShouldBeFatal = true;
        addTearDown(
          () => WidgetController.hitTestWarningShouldBeFatal = previous,
        );
        final state = AppState(fixture(), catalog, initial: screen);
        await tester.pumpWidget(FigmaApp(state: state));
        await tester.pumpAndSettle();
        final yearField = ['AUTH-09', 'ACC-04'].contains(screen)
            ? 'graduation_year'
            : 'entry_year';
        final yearFinder = find.byKey(ValueKey('$screen:$yearField'));
        if (screen == 'AUTH-09') {
          expect(yearFinder, findsNothing);
          final nativeYear = find.byWidgetPredicate(
            (widget) =>
                widget is NativeDesignInput &&
                widget.field == 'graduation_year',
          );
          await tester.enterText(
            find.descendant(of: nativeYear, matching: find.byType(TextField)),
            '2018',
          );
          expect(state.value(yearField), '2018');
        } else {
          final year = tester.widget<DropdownButton<String>>(yearFinder);
          expect(year.items!.map((item) => item.value).toList(), [
            '2023',
            '2024',
            '2025',
            '2026',
          ]);
          await tester.tap(yearFinder);
          await tester.pumpAndSettle();
          await tester.tap(find.text('2026').last);
          await tester.pumpAndSettle();
          expect(state.value(yearField), '2026');
        }
        final departmentFinder = find.byKey(
          ValueKey('$screen:department_code'),
        );
        final prodi = tester.widget<DropdownButton<String>>(departmentFinder);
        expect(prodi.items!.map((item) => item.value).toList(), ['SI', 'ID']);
        await tester.tap(departmentFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Inovasi Digital').last);
        await tester.pumpAndSettle();
        expect(state.value('department_code'), 'ID');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        state.dispose();
      },
    );
  }
}
