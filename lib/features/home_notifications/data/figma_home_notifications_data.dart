part of '../../../core/services/progress_repository.dart';

extension HomeProgressData on KoneksiRepository {
  Future<List<JsonRow>> notificationLoad() => notificationPage();
  Future<List<JsonRow>> notificationPage({
    int offset = 0,
    bool unread = false,
    int limit = 20,
  }) async {
    List<JsonRow> result;
    if (demo) {
      final items = [...?local['notifications']];
      items.sort(
        (a, b) => (b['created_at']?.toString() ?? '').compareTo(
          a['created_at']?.toString() ?? '',
        ),
      );
      result = items
          .where((r) => !unread || r['read_at'] == null)
          .skip(offset)
          .take(limit)
          .map((r) => Map<String, dynamic>.from(r))
          .toList();
    } else {
      var query = client!.from('notifications').select().eq('user_id', uid);
      if (unread) query = query.isFilter('read_at', null);
      result = rows(
        await query
            .order('created_at', ascending: false)
            .order('id')
            .range(offset, offset + limit - 1),
      );
    }
    for (final type in ['connection', 'mentoring']) {
      final notices = result
          .where((r) => r['resource_type'] == type && r['resource_id'] != null)
          .toList();
      if (notices.isEmpty) continue;
      final ids = notices.map((r) => r['resource_id'] as String).toList();
      final table = type == 'connection'
          ? 'connection_requests'
          : 'mentoring_requests';
      final requests = demo
          ? (local[table] ?? [])
          : rows(await client!.from(table).select().inFilter('id', ids));
      for (final notice in notices) {
        final request = requests
            .where((r) => r['id'] == notice['resource_id'])
            .firstOrNull;
        notice['_requestStatus'] = request?['status'];
        notice['_canRespond'] =
            request?['status'] == 'pending' &&
            request?[type == 'connection' ? 'recipient_id' : 'mentor_id'] ==
                uid;
      }
    }
    return result;
  }

  Future<JsonRow?> resource(String table, String id) async {
    if (demo) {
      return (local[table] ?? []).where((r) => r['id'] == id).firstOrNull;
    }
    if (!{
      'connection_requests',
      'mentoring_requests',
      'referral_requests',
      'jobs',
      'activities',
      'profiles',
    }.contains(table)) {
      throw ArgumentError(table);
    }
    final value = await client!.from(table).select().eq('id', id).maybeSingle();
    return value == null ? null : Map<String, dynamic>.from(value);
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
