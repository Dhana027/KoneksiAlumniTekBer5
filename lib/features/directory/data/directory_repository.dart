import 'package:supabase_flutter/supabase_flutter.dart';

class DirectoryRepository {
  DirectoryRepository(this._client);
  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getVisibleMembers() async {
    final rows = await _client.from('member_directory').select();
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<dynamic> searchMembers({
    String? query,
    String? accountType,
    int? entryYear,
    String? company,
    String? jobTitle,
    List<String>? skillIds,
    int limit = 20,
    int offset = 0,
  }) {
    return _client.rpc('search_members', params: {
      'p_query': query,
      'p_account_type': accountType,
      'p_entry_year': entryYear,
      'p_company': company,
      'p_job_title': jobTitle,
      'p_skill_ids': skillIds,
      'p_limit': limit,
      'p_offset': offset,
    });
  }

  Future<dynamic> requestConnection(String recipientId) {
    return _client.rpc('request_connection', params: {'p_recipient_id': recipientId});
  }

  Future<dynamic> respondConnection({required String requestId, required String action}) {
    return _client.rpc('respond_connection', params: {
      'p_request_id': requestId,
      'p_action': action,
    });
  }
}
