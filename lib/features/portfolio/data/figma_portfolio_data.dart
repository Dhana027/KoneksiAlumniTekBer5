part of '../../../core/services/progress_repository.dart';

extension PortfolioProgressData on KoneksiRepository {
  Future<List<JsonRow>> portfolioLoad() async => rows(
    await client!
        .from('portfolios')
        .select('*,portfolio_files(*)')
        .eq('user_id', uid)
        .order('created_at', ascending: false),
  );
  Future<JsonRow> portfolioSave(String table, JsonRow input) async {
    final row = {...input};
    final id = row.remove('id');
    row.remove('user_id');
    if (table == 'portfolio_files') {
      return Map<String, dynamic>.from(
        id == null
            ? await client!.from(table).insert(row).select().single()
            : await client!
                  .from(table)
                  .update(row)
                  .eq('id', id)
                  .select()
                  .single(),
      );
    }
    final tech = (row['technologies'] as List? ?? [])
        .map((v) => v.toString())
        .toList();
    final draft = PortfolioDraft(
      title: row['title'] ?? '',
      description: row['description'] ?? '',
      category: tech.firstOrNull ?? 'Lainnya',
      skills: tech.skip(1).toList(),
      startedOn: DateTime.tryParse(row['started_on'] ?? ''),
      finishedOn: DateTime.tryParse(row['finished_on'] ?? ''),
      projectRole: row['project_role'],
      projectUrl: row['project_url'],
    );
    final repository = PortfolioRepository(client: client);
    final String target;
    if (id == null) {
      target = await repository.createPortfolio(draft: draft);
    } else {
      target = id;
      await repository.updatePortfolio(portfolioId: target, draft: draft);
    }
    return Map<String, dynamic>.from(
      await client!.from('portfolios').select().eq('id', target).single(),
    );
  }
}
