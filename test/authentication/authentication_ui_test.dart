import '../support/figma_fixture.dart';

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  prepareFigmaTests();
  testWidgets('Login accepts entered credentials and enters home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = fixture();
    final state = AppState(repo, catalog, initial: 'AUTH-03');
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), 'Yossi Kurniawan');
    await tester.enterText(fields.at(1), 'yossi@example.com');
    await tester.enterText(fields.at(2), 'Demo12345');
    await tester.tap(find.text('Masuk').first);
    await tester.pumpAndSettle();
    expect(state.screen, 'HOME-01');
    expect(repo.demoSignedIn, true);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets('Registration requires consent and waits for an email link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = fixture();
    final state = AppState(repo, catalog, initial: 'AUTH-10');
    state.forms['AUTH-08'] = {
      'full_name': 'Yossi Kurniawan',
      'nrp': '5026241000',
      'entry_year': '2024',
      'department_code': 'SI',
    };
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), 'yossi@example.com');
    await tester.enterText(inputs.at(1), 'Demo12345');
    await tester.enterText(inputs.at(2), 'Demo12345');
    await tester.tap(find.text('Buat Akun & Kirim Email'));
    await tester.pumpAndSettle();
    expect(state.screen, 'AUTH-10');
    expect(state.error, isNotNull);
    state.error = null;
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) => w is NodeWidget && w.node.name == 'div.checkrow',
          )
          .first,
    );
    expect(state.terms, true);
    state.update();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Akun & Kirim Email'));
    await tester.pumpAndSettle();
    expect(state.screen, 'AUTH-11');
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('yossi@example.com'), findsOneWidget);
    expect(find.text('Kirim ulang email verifikasi'), findsOneWidget);
    expect(repo.demoSignedIn, false);
    await tester.tap(find.text('Saya sudah verifikasi'));
    await tester.pumpAndSettle();
    expect(state.screen, 'AUTH-11');
    expect(repo.demoSignedIn, false);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets('Splash displays the complete ALUMNI word', (tester) async {
    useMobileViewport(tester);
    final state = AppState(fixture(), catalog, initial: 'AUTH-01');
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pump(const Duration(milliseconds: 1));
    final word = state.view.find('2481:5663')!;
    expect(word.text, 'ALUMNI');
    expect(word.width, greaterThan(100));
    expect(find.text('ALUMNI'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Role circle follows the selected card in both directions', (
    tester,
  ) async {
    useMobileViewport(tester);
    final state = AppState(fixture(), catalog, initial: 'AUTH-07');
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    expect(state.view.find('2481:6151')!.values['selected'], true);
    expect(state.view.find('2481:6163')!.values['selected'], false);

    await tester.tap(find.text('Alumni'));
    await tester.pumpAndSettle();
    expect(state.role, 'alumni');
    expect(state.view.find('2481:6151')!.values['selected'], false);
    expect(state.view.find('2481:6163')!.values['selected'], true);

    await tester.tap(find.text('Mahasiswa'));
    await tester.pumpAndSettle();
    expect(state.role, 'mahasiswa');
    expect(state.view.find('2481:6151')!.values['selected'], true);
    expect(state.view.find('2481:6163')!.values['selected'], false);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Alumni can type an earlier year and select Inovasi Digital', (
    tester,
  ) async {
    useMobileViewport(tester);
    final state = AppState(fixture(), catalog, initial: 'AUTH-09')
      ..role = 'alumni';
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('AUTH-09:graduation_year')), findsNothing);
    final inputs = find.byType(TextField);
    expect(inputs, findsNWidgets(3));
    await tester.enterText(inputs.at(0), 'Nadia Putri');
    await tester.enterText(inputs.at(1), '5026181001');
    await tester.enterText(inputs.at(2), '2018');
    expect(state.value('graduation_year'), '2018');
    expect(state.view.find('2481:6322'), isNull);
    await tester.tap(find.byKey(const ValueKey('AUTH-09:department_code')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inovasi Digital').last);
    await tester.pumpAndSettle();
    expect(state.value('department_code'), 'ID');
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    expect(state.screen, 'AUTH-10');
    expect(state.value('graduation_year', on: 'AUTH-09'), '2018');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('Password rules track edits and the consent mark is centered', (
    tester,
  ) async {
    useMobileViewport(tester);
    final state = AppState(fixture(), catalog, initial: 'AUTH-10');
    await tester.pumpWidget(FigmaApp(state: state));
    await tester.pumpAndSettle();
    Finder node(String id) => find.byWidgetPredicate(
      (widget) => widget is NodeWidget && widget.node.baseId == id,
    );
    void expectRule(String id, bool passed) {
      expect(state.view.find(id)!.values['passed'], passed);
      expect(
        find.descendant(
          of: node(id),
          matching: find.byIcon(passed ? Icons.check : Icons.close),
        ),
        findsOneWidget,
      );
    }

    expectRule('2481:6411', false);
    expectRule('2481:6415', false);
    final password = find.byType(TextField).at(1);
    await tester.enterText(password, 'abcdefgh');
    await tester.pumpAndSettle();
    expectRule('2481:6411', true);
    expectRule('2481:6415', false);
    await tester.enterText(password, 'abc1');
    await tester.pumpAndSettle();
    expectRule('2481:6411', false);
    expectRule('2481:6415', true);
    await tester.enterText(password, 'Abc12345');
    await tester.pumpAndSettle();
    expectRule('2481:6411', true);
    expectRule('2481:6415', true);
    await tester.enterText(password, '');
    await tester.pumpAndSettle();
    expectRule('2481:6411', false);
    expectRule('2481:6415', false);

    final consent = node('2481:6432');
    await tester.tap(consent);
    await tester.pumpAndSettle();
    expect(state.terms, true);
    final mark = find.descendant(
      of: consent,
      matching: find.byIcon(Icons.check),
    );
    expect(mark, findsOneWidget);
    expect(tester.getCenter(mark), tester.getCenter(consent));
    await tester.tap(consent);
    await tester.pumpAndSettle();
    expect(state.terms, false);
    expect(mark, findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets(
    'Invalid credentials offer sign-up without revealing account status',
    (tester) async {
      useMobileViewport(tester);
      final state = AppState(fixture(), catalog, initial: 'AUTH-03');
      await tester.pumpWidget(FigmaApp(state: state));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Yossi Kurniawan');
      await tester.enterText(fields.at(1), 'demo@example.com');
      await tester.enterText(fields.at(2), 'salah');
      await tester.tap(find.text('Masuk').first);
      await tester.pumpAndSettle();
      expect(state.screen, 'AUTH-04');
      expect(state.error, contains('Jika belum punya akun, silakan daftar.'));
      expect(
        state.view.find('2481:5996')!.text,
        'Periksa kembali email dan kata sandi.',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );

  for (final screen in ['AUTH-03', 'AUTH-04', 'AUTH-07', 'AUTH-10']) {
    testWidgets('$screen offers no Google or LinkedIn sign-in', (tester) async {
      final state = AppState(fixture(), catalog, initial: screen);
      await tester.pumpWidget(FigmaApp(state: state));
      await tester.pumpAndSettle();
      expect(find.textContaining('Google'), findsNothing);
      expect(find.textContaining('LinkedIn'), findsNothing);
      expect(find.textContaining('atau masuk dengan'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    });
  }
}
