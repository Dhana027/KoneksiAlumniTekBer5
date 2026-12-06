part of '../../../core/services/progress_repository.dart';

extension ActivityProgressData on KoneksiRepository {
  Future<List<JsonRow>> activityLoad() async => rows(
    await client!
        .from('activities')
        .select('*,activity_photos(*),activity_links(*)')
        .order('starts_at', ascending: false),
  );
  Future<JsonRow> activitySave(String table, JsonRow input) async {
    final row = {...input};
    final id = row.remove('id');
    row.remove('created_by');
    row.remove('uploaded_by');
    if (id == null) {
      return Map<String, dynamic>.from(
        await client!.from(table).insert(row).select().single(),
      );
    }
    return Map<String, dynamic>.from(
      await client!.from(table).update(row).eq('id', id).select().single(),
    );
  }
}
