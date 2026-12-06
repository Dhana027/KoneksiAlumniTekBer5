import '../support/figma_fixture.dart';

void main() {
  prepareFigmaTests();
  test('Directory combines query, company, year, and skill filters', () async {
    final repo = fixture();
    final state = AppState(repo, catalog, initial: 'DIR-03');
    await state.loadScreen();
    expect(state.directoryResults('').length, 3);
    state.filters['company'] = 'Nusa Digital';
    expect(state.directoryResults('').length, 2);
    state.chosenSkills.add('SQL');
    expect(state.directoryResults('').map((r) => r['full_name']), [
      'Raka Pratama',
    ]);
    expect(state.directoryResults('Nadia'), isEmpty);
    state.dispose();
  });
}
