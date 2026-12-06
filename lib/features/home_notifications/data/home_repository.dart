import 'package:fp_tekber_kel5/features/home_notifications/models/notification_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeRepository {
  HomeRepository(this._client);
  final SupabaseClient _client;

  Future<Map<String, dynamic>> getMyAccountSummary() async {
    final result = await _client.rpc('get_my_account_summary');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> fetchPublishedActivities({
    int limit = 3,
  }) async {
    final rows = await _client
        .from('activities')
        .select(
          'id, title, category, status, starts_at, location, activity_photos(storage_path)',
        )
        .eq('status', 'published')
        .order('starts_at', ascending: true)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows as List);
  }

  Future<List<Map<String, dynamic>>> fetchJobDirectory({int limit = 3}) async {
    final rows = await _client
        .from('job_directory')
        .select('id, title, company, location, workplace, status, created_at')
        .eq('status', 'published')
        .order('created_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows as List);
  }

  Future<List<Map<String, dynamic>>> fetchMentorDirectory({
    int limit = 3,
  }) async {
    final rows = await _client
        .from('mentor_directory')
        .select('id, full_name, mentor_headline, company, topics, avatar_path')
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows as List);
  }

  Future<int> countMembers() async {
    final rows = await _client.from('member_directory').select('id');
    return (rows as List).length;
  }

  Future<int> countPublishedJobs() async {
    final rows = await _client
        .from('job_directory')
        .select('id')
        .eq('status', 'published');
    return (rows as List).length;
  }

  Future<int> countMentors() async {
    final rows = await _client.from('mentor_directory').select('id');
    return (rows as List).length;
  }

  Future<int> countPublishedActivities() async {
    final rows = await _client
        .from('activities')
        .select('id')
        .eq('status', 'published');
    return (rows as List).length;
  }

  Future<List<NotificationItem>> fetchNotifications() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final rows = await _client
        .from('notifications')
        .select(
          'id, category, event_type, title, body, resource_type, resource_id, read_at, created_at',
        )
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map(
          (e) => NotificationItem.fromMap(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<int> fetchUnreadNotificationCount() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0;
    final rows = await _client
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .isFilter('read_at', null);
    return (rows as List).length;
  }

  Future<void> markNotificationRead(String notificationId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notificationId)
        .eq('user_id', userId)
        .isFilter('read_at', null);
  }

  Future<void> markAllNotificationsRead() async {
    await _client.rpc('mark_all_notifications_read');
  }

  Future<void> respondMentoring({
    required String requestId,
    required String action,
    String? responseNote,
  }) async {
    await _client.rpc(
      'respond_mentoring',
      params: {
        'p_request_id': requestId,
        'p_action': action,
        if (responseNote != null && responseNote.isNotEmpty)
          'p_note': responseNote,
      },
    );
  }

  Future<void> respondConnection({
    required String requestId,
    required String action,
  }) async {
    await _client.rpc(
      'respond_connection',
      params: {'p_request_id': requestId, 'p_action': action},
    );
  }

  Future<void> respondReferral({
    required String requestId,
    required String action,
    String? responseNote,
  }) async {
    await _client.rpc(
      'respond_referral',
      params: {
        'p_request_id': requestId,
        'p_status':
            {
              'accept': 'approved',
              'reject': 'rejected',
              'cancel': 'cancelled',
            }[action] ??
            action,
        if (responseNote != null && responseNote.isNotEmpty)
          'p_note': responseNote,
      },
    );
  }
}
