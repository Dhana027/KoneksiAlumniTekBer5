import 'support/figma_fixture.dart';

void main() {
  prepareFigmaTests();
  test('Every screen asset exists and all dimensions are finite', () {
    expect(catalog.screens.length, 59);
    for (final screen in catalog.screens.values) {
      for (final n in screen.walk) {
        expect(
          n.width.isFinite &&
              n.height.isFinite &&
              n.width >= 0 &&
              n.height >= 0,
          true,
          reason: n.id,
        );
        final asset = n.values['asset'];
        if (asset != null) {
          expect(File(asset).existsSync(), true, reason: asset);
          expect(File(asset).lengthSync(), greaterThan(0), reason: asset);
        }
      }
    }
  });
  testWidgets('All 59 designed screens render without layout or asset errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final key in catalog.screens.keys) {
      final repo = fixture();
      final state = AppState(repo, catalog, initial: key);
      await tester.pumpWidget(FigmaApp(key: ValueKey(key), state: state));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: key);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    }
  });
}
