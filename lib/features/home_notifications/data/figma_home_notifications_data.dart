part of '../../../core/services/progress_repository.dart';

extension HomeProgressData on KoneksiRepository {
  Future<List<JsonRow>> notificationLoad() async => rows(
    await client!
        .from('notifications')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(100),
  );
  Future<void> markRead({String? id}) async {
    final now = DateTime.now().toUtc().toIso8601String();
    if (demo) {
      for (final n in local['notifications'] ?? <JsonRow>[]) {
        if (id == null || n['id'] == id) n['read_at'] = now;
      }
      return;
    }
    if (id == null) {
      await client!.rpc('mark_all_notifications_read');
    } else {
      await client!
          .from('notifications')
          .update({'read_at': now})
          .eq('user_id', uid)
          .eq('id', id);
    }
  }
}
