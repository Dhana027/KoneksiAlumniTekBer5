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
    const fields = {
      'title',
      'description',
      'project_role',
      'project_url',
      'started_on',
      'finished_on',
      'technologies',
      'category',
      'team',
      'tools',
      'is_published',
      'is_featured',
    };
    row.removeWhere((k, v) => !fields.contains(k));
    return Map<String, dynamic>.from(
      id == null
          ? await client!.from('portfolios').insert(row).select().single()
          : await client!
                .from('portfolios')
                .update(row)
                .eq('id', id)
                .eq('user_id', uid)
                .select()
                .single(),
    );
  }
}
