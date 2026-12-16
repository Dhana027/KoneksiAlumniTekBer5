import '../support/figma_fixture.dart';

void main() {
  prepareFigmaTests();

  Future<AppState> openForm(WidgetTester tester, String screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = fixture();
    repo.demoSignedIn = true;
    final state = AppState(repo, catalog, initial: 'PRT-01');
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    if (screen == 'PRT-04') {
      final row = Map<String, dynamic>.from(state.data['portfolios']!.first)
        ..['category'] = 'Game Development';
      state.selected['portfolio'] = row;
    }
    await state.go(screen);
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('Pilih Lainnya memunculkan input, pilihan lain menyembunyikan', (
    tester,
  ) async {
    final state = await openForm(tester, 'PRT-03');
    expect(find.text('Masukkan pilihan...'), findsNothing);

    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lainnya'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan pilihan...'), findsOneWidget);

    await tester.tap(find.text('Lainnya').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('UI/UX').last);
    await tester.pumpAndSettle();
    expect(find.text('Masukkan pilihan...'), findsNothing);
    expect(state.value('category'), 'UI/UX');
    expect(state.value('category_other'), '');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Kategori buatan sendiri disimpan sebagai nilai kategori', (
    tester,
  ) async {
    final state = await openForm(tester, 'PRT-03');
    state.field('title', 'Proyek Game Yossi');
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lainnya'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.ancestor(
        of: find.text('Masukkan pilihan...'),
        matching: find.byType(TextField),
      ),
      'Game Development',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    final row = state.data['portfolios']!.firstWhere(
      (r) => r['title'] == 'Proyek Game Yossi',
    );
    expect(row['category'], 'Game Development');
    expect(find.text('Game Development'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Edit menampilkan kembali kategori buatan sendiri', (
    tester,
  ) async {
    final state = await openForm(tester, 'PRT-04');
    expect(state.value('category'), 'Lainnya');
    expect(state.value('category_other'), 'Game Development');
    expect(find.text('Game Development'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
