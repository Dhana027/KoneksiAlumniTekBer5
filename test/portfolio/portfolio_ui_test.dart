import '../support/figma_fixture.dart';

void main() {
  prepareFigmaTests();
  testWidgets('Saving a portfolio updates the visible list', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = fixture();
    repo.demoSignedIn = true;
    final state = AppState(repo, catalog, initial: 'PRT-03');
    state.forms['PRT-03'] = {
      'title': 'Proyek Baru Yossi',
      'description': 'Prototipe aplikasi alumni',
      'started_on': '2026-11-01',
      'finished_on': '2026-12-01',
      'project_role': 'Developer',
    };
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(state.screen, 'PRT-01');
    expect(
      state.data['portfolios']!.any((r) => r['title'] == 'Proyek Baru Yossi'),
      true,
    );
    expect(find.text('Proyek Baru Yossi'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets('Tim, Tools, dan Keahlian tersimpan terpisah dari kategori', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = fixture();
    repo.demoSignedIn = true;
    final state = AppState(repo, catalog, initial: 'PRT-03');
    state.forms['PRT-03'] = {
      'title': 'Proyek Tim Yossi',
      'description': 'Prototipe aplikasi alumni',
      'category': 'Web Dev',
      'team': 'Kelompok 5 · 4 orang',
      'tools': 'Figma, Flutter, Figma',
      'technologies': 'User Research, Prototyping',
    };
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    final row = state.data['portfolios']!.firstWhere(
      (r) => r['title'] == 'Proyek Tim Yossi',
    );
    expect(row['category'], 'Web Dev');
    expect(row['team'], 'Kelompok 5 · 4 orang');
    expect(row['tools'], ['Figma', 'Flutter']);
    expect(row['technologies'], ['User Research', 'Prototyping']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
