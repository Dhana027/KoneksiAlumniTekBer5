import '../support/figma_fixture.dart';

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
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'yossi@example.com');
    await tester.enterText(fields.at(1), 'Demo12345');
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
