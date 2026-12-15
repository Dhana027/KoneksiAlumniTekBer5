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

  /// Ambil halaman notifikasi untuk daftar notifikasi dan tombol
  /// "Muat notifikasi lainnya".
  Future<List<JsonRow>> notificationPage({
    int offset = 0,
    int limit = 20,
    bool unread = false,
  }) async {
    if (demo) {
      final items = [...(local['notifications'] ?? <JsonRow>[])];
      items.sort(
        (a, b) => (b['created_at']?.toString() ?? '').compareTo(
          a['created_at']?.toString() ?? '',
        ),
      );
      final filtered = unread
          ? items.where((n) => n['read_at'] == null).toList()
          : items;
      if (offset >= filtered.length) return <JsonRow>[];
      final end = math.min(offset + limit, filtered.length);
      return filtered.sublist(offset, end);
    }
    final result = await client!
        .from('notifications')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    final items = rows(result);
    return unread ? items.where((n) => n['read_at'] == null).toList() : items;
  }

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
