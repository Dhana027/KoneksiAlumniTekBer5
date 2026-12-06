import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationRepository {
  NotificationRepository(this._client);
  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getMyNotifications(String userId) async {
    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<void> markAllRead() async {
    await _client.rpc('mark_all_notifications_read');
  }

  // Tandai satu notifikasi dengan update read_at, hanya untuk milik user aktif.
}


