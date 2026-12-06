import '../support/api_harness.dart';

void main() {
  test(
    'Delete removes Storage objects before deleting parent required by RLS',
    () async {
      final paths = <String>[];
      final api = ApiHarness((req) {
        paths.add(req.url.path);
        if (req.url.path.endsWith('/portfolio_files')) {
          return reply([
            {'storage_path': '$selfId/$resourceId/cover.png'},
          ]);
        }
        if (req.url.path.contains('/storage/v1/object/portfolios')) {
          expect(req.method, 'DELETE');
          expect(body(req)['prefixes'], ['$selfId/$resourceId/cover.png']);
          return reply([]);
        }
        expect(req.method, 'DELETE');
        expect(req.url.path, '/rest/v1/portfolios');
        return reply([
          {'id': resourceId},
        ]);
      });
      addTearDown(api.close);
      await api.login();
      await api.repo.remove('portfolios', resourceId);
      expect(paths, [
        '/rest/v1/portfolio_files',
        '/storage/v1/object/portfolios',
        '/rest/v1/portfolios',
      ]);
    },
  );
  test('Portfolio storage rejects upload without parent ID', () async {
    final api = ApiHarness((_) => throw StateError('Unexpected network'));
    addTearDown(api.close);
    await api.login();
    await expectLater(
      api.repo.upload(
        'portfolio-files',
        'project.pdf',
        Uint8List.fromList([1]),
      ),
      throwsStateError,
    );
    expect(api.requests, isEmpty);
  });
}
